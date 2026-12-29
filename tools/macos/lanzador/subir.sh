#!/bin/zsh
# Moves this Mac's WinMac to a release tag and builds both Wines, the bridges and WinMac.
#   zsh subir.sh v0.1.21
# Removes the two local changes of ps4.sh and estela.sh (v0.1.21 has both in it). Anything else changed by hand stops it.
# The Wine build folders are removed at the end; they are only needed to build.
cd "${WINMAC_DIR:-$HOME/winmac}" || { echo "No encuentro la carpeta winmac"; exit 1; }
version=${1:?falta la version, por ejemplo v0.1.21}
paso() { echo "\n== $1"; }
parar() { echo "\nSE HA PARADO: $1"; exit 1; }

libre=$(df -g /System/Volumes/Data | awk 'NR==2 {print $4}')
[[ $libre -ge 15 ]] || parar "solo hay $libre GB libres y hacen falta 15. No he tocado nada."
otros=$(git status --porcelain --untracked-files=no | awk '{print $2}' |
    grep -v -x -e tools/metal/bridge/dualsense.m -e tools/macos/metal-bridge.sh)
[[ -z $otros ]] || parar "hay otros cambios ($otros). No he tocado nada."

paso "Descargando $version"
git fetch -q origin --tags || parar "no se pudo descargar. No he tocado nada."
git rev-parse -q --verify "refs/tags/$version" > /dev/null || parar "no existe $version. No he tocado nada."
git checkout -q -- tools/metal/bridge/dualsense.m tools/macos/metal-bridge.sh && git checkout -q "$version" ||
    parar "no se pudo cambiar de version"
rm -rf target/ps4-copia target/estela-copia

paso "Wine de Rosetta y WinMac (puede tardar mucho)"
./setup.sh || parar "fallo setup.sh"
sh tools/macos/metal-bridge.sh target/metal "$(brew --prefix)/bin/x86_64-w64-mingw32-gcc" || parar "fallo la pieza grafica"
paso "Wine de ARM64 (puede tardar mucho)"
tools/macos/setup-arm64.sh || parar "fallo setup-arm64.sh"

paso "Limpiando carpetas de obra"
if [[ -z $(find target/wine-arm64 target/wine-cx -type l -exec readlink {} \; | grep -E 'wine-arm64-build|target/crossover') ]]; then
    rm -rf target/wine-arm64-build target/crossover
fi
df -h /System/Volumes/Data | tail -1
echo "LISTO: WinMac $(git describe --tags)"
