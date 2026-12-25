#!/bin/zsh
# Downloads the newest launcher from this fork, builds it and opens it. No sign-in needed: the fork is public.
# By commit, not by branch name: GitHub serves a branch's raw file from a cache for some minutes.
sha=$(curl -fsSL -H "Accept: application/vnd.github.sha" https://api.github.com/repos/brunocampano21-ux/WinMac/commits/claude/lanzador) || { echo "No se pudo consultar GitHub."; exit 1; }
url="https://raw.githubusercontent.com/brunocampano21-ux/WinMac/$sha/tools/macos/lanzador/lanzador.swift"
app="$HOME/Desktop/Mi Lanzador.app"
nuevo=$(mktemp -d)
echo "Descargando..."
curl -fsSL "$url" -o "$nuevo/lanzador.swift" || { echo "No se pudo descargar."; exit 1; }
echo "Version ${sha:0:7}. Compilando (uno o dos minutos)..."
sed -i '' "s/ventana.title = \"Mi Lanzador\"/ventana.title = \"Mi Lanzador ${sha:0:7}\"/" "$nuevo/lanzador.swift"
swiftc "$nuevo/lanzador.swift" -o "$nuevo/lanzador" || { echo "No compila. La app anterior sigue igual."; exit 1; }
pkill -x lanzador
mkdir -p "$app/Contents/MacOS"
cp "$nuevo/lanzador" "$app/Contents/MacOS/lanzador" && cp "$nuevo/lanzador.swift" "$HOME/lanzador.swift" && open "$app" && echo LISTO
