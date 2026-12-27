#!/bin/zsh
# Downloads the newest launcher from this fork, builds it and opens it. No sign-in needed: the fork is public.
# By commit, not by branch name: GitHub serves a branch's raw file from a cache for some minutes.
sha=$(curl -fsSL -H "Accept: application/vnd.github.sha" https://api.github.com/repos/brunocampano21-ux/WinMac/commits/claude/lanzador) || { echo "No se pudo consultar GitHub."; exit 1; }
# El propio boton se pone al dia, para no tener que volver a pegar ordenes.
boton="$HOME/Desktop/actualizar-lanzador.command"
if [[ ${0:A} == ${boton:A} && -z ${SIN_RELEVO:-} ]]; then
    otro=$(mktemp)
    if curl -fsSL "https://raw.githubusercontent.com/brunocampano21-ux/WinMac/$sha/tools/macos/lanzador/actualizar.sh" -o "$otro" && ! cmp -s "$otro" "$boton"; then
        chmod +x "$otro" && mv "$otro" "$boton" && SIN_RELEVO=1 exec "$boton"
    fi
fi
url="https://raw.githubusercontent.com/brunocampano21-ux/WinMac/$sha/tools/macos/lanzador/lanzador.swift"
app="$HOME/Desktop/Quickly.app"
nuevo=$(mktemp -d)
echo "Descargando..."
curl -fsSL "$url" -o "$nuevo/lanzador.swift" || { echo "No se pudo descargar."; exit 1; }
echo "Version ${sha:0:7}. Compilando (uno o dos minutos)..."
sed -i '' "s/ventana.title = \"Quickly\"/ventana.title = \"Quickly ${sha:0:7}\"/" "$nuevo/lanzador.swift"
swiftc "$nuevo/lanzador.swift" -o "$nuevo/lanzador" || { echo "No compila. La app anterior sigue igual."; exit 1; }
"$nuevo/lanzador" --icono "$nuevo/Quickly.iconset" && iconutil -c icns "$nuevo/Quickly.iconset" -o "$nuevo/Quickly.icns" ||
    echo "Aviso: no se pudo hacer el icono; la app funciona igual."
pkill -x lanzador
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
[[ -f $nuevo/Quickly.icns ]] && cp "$nuevo/Quickly.icns" "$app/Contents/Resources/Quickly.icns"
# El mismo CFBundleIdentifier de la app de antes: asi sigue leyendo los ajustes y perfiles ya guardados.
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Quickly</string>
<key>CFBundleExecutable</key><string>lanzador</string>
<key>CFBundleIdentifier</key><string>local.milanzador</string>
<key>CFBundleIconFile</key><string>Quickly</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
cp "$nuevo/lanzador" "$app/Contents/MacOS/lanzador" && cp "$nuevo/lanzador.swift" "$HOME/lanzador.swift" || { echo "No se pudo instalar."; exit 1; }
codesign -f -s - "$app" > /dev/null 2>&1
touch "$app"
# La app de antes, con el nombre antiguo, ya sobra.
open "$app" && rm -rf "$HOME/Desktop/Mi Lanzador.app" && echo LISTO
