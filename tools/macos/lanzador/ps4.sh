#!/bin/zsh
# Native PlayStation input for a DualShock 4 (input only; no vibration or light), on WinMac v0.1.18.
#   zsh ps4.sh poner    keeps a copy of the built Metal bridges, patches dualsense.m and rebuilds them
#   zsh ps4.sh quitar   puts the copy and the original source back
set -u
cd "${WINMAC_DIR:-$HOME/winmac}" || { echo "No encuentro la carpeta winmac"; exit 1; }
src=tools/metal/bridge/dualsense.m
copia=target/ps4-copia
dirs=(metal metal-arm64)

restaurar() {
    for d in $dirs; do
        [[ -d $copia/$d ]] || continue
        rm -rf "target/$d" && cp -Rp "$copia/$d" "target/$d" || return 1
    done
    git checkout -q -- "$src"
}

case "${1:-}" in
poner)
    grep -q is_ds4 "$src" && { echo "Ya estaba puesto"; exit 0; }
    git diff --quiet -- "$src" || { echo "dualsense.m ya tiene otros cambios; no toco nada"; exit 1; }
    mingw="$PWD/target/llvm-mingw/bin/arm64ec-w64-mingw32-clang"
    gcc64="$(brew --prefix)/bin/x86_64-w64-mingw32-gcc"
    [[ -x $mingw && -x $gcc64 && -d target/metal && -d target/metal-arm64 ]] ||
        { echo "Falta un compilador o una pieza ya construida; no toco nada"; exit 1; }
    parche=$(mktemp) || exit 1
    cat > "$parche" <<'PARCHE'
--- a/tools/metal/bridge/dualsense.m
+++ b/tools/metal/bridge/dualsense.m
@@ -118,6 +118,16 @@
 
 // GameInput bit order, matching gameinput.rs. Create and touchpad click both
 // mean View. The OS keeps the PS button. Up on the thumbsticks is positive.
+static bool is_ds4(GCController *c)
+{
+    return [c.extendedGamepad isKindOfClass:GCDualShockGamepad.class];
+}
+
+static bool is_playstation(GCController *c)
+{
+    return is_ds4(c) || [c.extendedGamepad isKindOfClass:GCDualSenseGamepad.class];
+}
+
 static Sample read_pad(GCDualSenseGamepad *p)
 {
     GCControllerButtonInput *buttons[] = {
@@ -698,12 +708,14 @@
 {
     post_usb((UsbRequest){0});
     report_feedback(CACurrentMediaTime(), true);
-    GCDualSenseGamepad *p = (id)controller.extendedGamepad;
+    GCDualSenseGamepad *p = is_ds4(controller) ? nil : (id)controller.extendedGamepad;
     if (applied[0].kind) [p.leftTrigger setModeOff];
     if (applied[1].kind) [p.rightTrigger setModeOff];
     memset(applied, 0, sizeof(applied));
-    left_trigger(p.leftTrigger, 0, 0);
-    right_trigger(p.rightTrigger, 0, 0);
+    if (p) {
+        left_trigger(p.leftTrigger, 0, 0);
+        right_trigger(p.rightTrigger, 0, 0);
+    }
     trigger_dirty = false;
     stop_handles();
     if (colored && old_color) controller.light.color = old_color;
@@ -719,8 +731,8 @@
 {
     native_count = 0;
     for (GCController *c in pads)
-        if ([c.extendedGamepad isKindOfClass:GCDualSenseGamepad.class]) native_count++;
-    if ([controller.extendedGamepad isKindOfClass:GCDualSenseGamepad.class] &&
+        if (is_playstation(c)) native_count++;
+    if (is_playstation(controller) &&
         [pads containsObject:controller]) return;
     if (controller) {
         release_pad();
@@ -728,11 +740,12 @@
         fprintf(stderr, "winmac_metal: DualSense disconnected\n");
     }
     for (GCController *c in pads) {
-        if (![c.extendedGamepad isKindOfClass:GCDualSenseGamepad.class]) continue;
+        if (!is_playstation(c)) continue;
         controller = c;
         generation++;
         split = separate_grips(c.haptics.supportedLocalities);
-        fprintf(stderr, "winmac_metal: native DualSense connected (grips %s, light %s)\n",
+        if (is_ds4(c)) fprintf(stderr, "winmac_metal: native DualShock 4 connected (input only)\n");
+        else fprintf(stderr, "winmac_metal: native DualSense connected (grips %s, light %s)\n",
                 !c.haptics.supportedLocalities.count ? "unavailable" : split ? "separate" : "combined",
                 c.light ? "yes" : "no");
         break;
@@ -950,7 +963,7 @@
 #endif
     s.packet = ++packet;
     Sample out = exchange(s, now, focused);
-    if (!focused) return;
+    if (!focused || is_ds4(controller)) return;
     light();
     // The experimental actuator stream owns the grips while playing.
     // Keep GameController vibration available when the endpoint is absent.
PARCHE
    git apply --check "$parche" 2> /dev/null || { echo "El cambio no encaja con esta version (hace falta v0.1.18); no toco nada"; exit 1; }
    rm -rf "$copia" && mkdir -p "$copia" || exit 1
    for d in $dirs; do cp -Rp "target/$d" "$copia/$d" || { echo "No pude copiar; no toco nada"; exit 1; }; done
    git apply "$parche"
    if WINMAC_BRIDGE_ARCH=arm64 sh tools/macos/metal-bridge.sh "$PWD/target/metal-arm64" "$mingw" &&
        sh tools/macos/metal-bridge.sh target/metal "$gcc64"; then
        echo "PUESTO"
    else
        echo "Fallo al compilar: dejo todo como estaba"
        restaurar && echo "RESTAURADO"
        exit 1
    fi
    ;;
quitar)
    [[ -d $copia ]] || { echo "No hay copia: no habia nada puesto"; exit 1; }
    restaurar && rm -rf "$copia" && echo "QUITADO"
    ;;
*)
    echo "Uso: zsh ps4.sh poner | quitar"
    exit 2
    ;;
esac
