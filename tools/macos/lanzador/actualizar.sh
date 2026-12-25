#!/bin/zsh
# Downloads the newest launcher from this fork, builds it and opens it. No sign-in needed: the fork is public.
url="https://raw.githubusercontent.com/brunocampano21-ux/WinMac/claude/lanzador/tools/macos/lanzador/lanzador.swift"
app="$HOME/Desktop/Mi Lanzador.app"
nuevo=$(mktemp -d)
echo "Descargando..."
curl -fsSL "$url" -o "$nuevo/lanzador.swift" || { echo "No se pudo descargar."; exit 1; }
echo "Compilando (uno o dos minutos)..."
swiftc "$nuevo/lanzador.swift" -o "$nuevo/lanzador" || { echo "No compila. La app anterior sigue igual."; exit 1; }
pkill -x lanzador
mkdir -p "$app/Contents/MacOS"
cp "$nuevo/lanzador" "$app/Contents/MacOS/lanzador" && cp "$nuevo/lanzador.swift" "$HOME/lanzador.swift" && open "$app" && echo LISTO
