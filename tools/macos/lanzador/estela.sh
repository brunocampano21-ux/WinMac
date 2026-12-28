#!/bin/zsh
# WinMac's newer step for generated frames (FG settle) on Apple family 9 (M3, M4) too, on WinMac v0.1.19: its bridge
# turns it on for family 10 only. Not tried by its authors on family 9. Needs the Metal 4 queue and frame generation.
#   zsh estela.sh poner    keeps a copy of the built Metal bridges, changes that one line and rebuilds them
#   zsh estela.sh quitar   puts the copy and the original line back
set -u
cd "${WINMAC_DIR:-$HOME/winmac}" || { echo "No encuentro la carpeta winmac"; exit 1; }
src=tools/macos/metal-bridge.sh
copia=target/estela-copia
dirs=(metal metal-arm64)
antes='fg_project_enabled = opt && !strcmp(opt, "1") && gpu_family == 1010;'
despues='fg_project_enabled = opt && !strcmp(opt, "1") && (gpu_family == 1009 || gpu_family == 1010);'

restaurar() {
    for d in $dirs; do
        [[ -d $copia/$d ]] || continue
        rm -rf "target/$d" && cp -Rp "$copia/$d" "target/$d" || return 1
    done
    git checkout -q -- "$src"
}

case "${1:-}" in
poner)
    grep -qF "$despues" "$src" && { echo "Ya estaba puesto"; exit 0; }
    grep -qF "$antes" "$src" || { echo "Esta version no es la esperada (hace falta v0.1.19); no toco nada"; exit 1; }
    git diff --quiet -- "$src" || { echo "metal-bridge.sh ya tiene otros cambios; no toco nada"; exit 1; }
    mingw="$PWD/target/llvm-mingw/bin/arm64ec-w64-mingw32-clang"
    gcc64="$(brew --prefix)/bin/x86_64-w64-mingw32-gcc"
    [[ -x $mingw && -x $gcc64 && -d target/metal && -d target/metal-arm64 ]] ||
        { echo "Falta un compilador o una pieza ya construida; no toco nada"; exit 1; }
    rm -rf "$copia" && mkdir -p "$copia" || exit 1
    for d in $dirs; do cp -Rp "target/$d" "$copia/$d" || { echo "No pude copiar; no toco nada"; exit 1; }; done
    ANTES="$antes" DESPUES="$despues" perl -pi -e 's/\Q$ENV{ANTES}\E/$ENV{DESPUES}/' "$src"
    if grep -qF "$despues" "$src" &&
        WINMAC_BRIDGE_ARCH=arm64 sh "$src" "$PWD/target/metal-arm64" "$mingw" &&
        sh "$src" target/metal "$gcc64"; then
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
    echo "Uso: zsh estela.sh poner | quitar"
    exit 2
    ;;
esac
