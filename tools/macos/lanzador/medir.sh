#!/bin/zsh -i
# Unattended efficiency bench: for each set of switches it starts the title, waits WARMUP seconds, samples the
# process for DUR seconds (CPU, memory, thermal level, swap) and reads the frame rate from the log, then closes it.
# Run with no arguments for the built-in list, or:  medir.sh <name> [SWITCH=value ...]
# Uses probar and parar from the user's shell set-up. Nothing needs a password.
export LC_ALL=C
source ~/winmac-funciones.zsh
cd ~/winmac || exit 1

# Meant for a Mac without extra cooling: a long warm-up so every run is measured in the hot, settled state.
: ${WARMUP:=420} ${DUR:=300} ${PASO:=10} ${REPOSO:=30}
CSV=${CSV:-$HOME/medidas-winmac.csv}

GRAF=global_illumination_quality=0,lighting_quality=0,mirror_quality=0,volumetrics_quality=0,water_quality=0,alpha_transmission=0,deepsurface_quality=0,ssro_sample_count=1,water_reflection_res_x=256,water_reflection_res_y=128,water_reflection_ssr=0,water_lighting_quality=0,water_simulation_quality=0,water_surface_wave_sim_quality=0,pom_quality=0,particle_quality=0,grass_lod=0.5,lod_scale=0.75,shadow_soft_shadows=1,shadow_particle_shadows=0,texture_quality=0
BASE=(WINMAC_METAL_GOVERNOR=1 WINMAC_STREAM_BUDGET=3000 WINMAC_METAL4_CMD=0 WINMAC_PROMPTS=playstation
  WINMAC_METAL_DISPLAY_SYNC=1 WINMAC_CROWD_DENSITY=0.1 WINMAC_TRAFFIC_DENSITY=0.1
  WINMAC_AMBIENT_FLOOR=0.10 WINMAC_TITLE_SET=$GRAF)

# Every run starts from the same copy of the saves: the title autosaves, so without this each run would begin later
# in the game's day. The user's own saves folder is only read.
ORIGINAL=$(tools/macos/saves-folder.sh path)
[[ -d $ORIGINAL ]] || { echo "No encuentro la carpeta de partidas"; exit 1; }
FOTO=$HOME/winmac-banco-foto
COPIA=$HOME/winmac-banco-partidas
rm -rf $FOTO && cp -Rp "$ORIGINAL" $FOTO || { echo "No pude copiar las partidas"; exit 1; }
COPIA_WINE="Z:${COPIA//\//\\}"

pid_juego() {
  ps -Ao pid=,pcpu=,command= | grep -i 'winmac\.exe' | grep -v grep | sort -k2 -rn | head -1 | awk '{print $1}'
}

resumenes() { perl -pe 's/\e\[[0-9;]*m//g' "$1" 2>/dev/null | grep -a "metal frame summary"; }

medir() {
  local nombre=$1; shift
  local log=$HOME/winmac-medir-$nombre.log
  echo "== $nombre: arrancando, calentando ${WARMUP}s y midiendo ${DUR}s. No toques nada."
  rm -rf $COPIA && cp -Rp $FOTO $COPIA || { echo "   no pude preparar la partida"; return 1; }
  probar medir-$nombre $BASE "WINMAC_DATA_DIR=$COPIA_WINE" "WINMAC_CONTROLS_FILE=$COPIA_WINE\\controls.ini" "$@" </dev/null >/dev/null 2>&1 &
  sleep $WARMUP
  local p=$(pid_juego)
  if [[ -z $p ]]; then echo "   el juego no esta abierto, se salta"; parar >/dev/null 2>&1; return 1; fi
  local antes=$(resumenes $log | wc -l | tr -d ' ')
  local muestras=$(mktemp)
  local fin=$((SECONDS + DUR))
  while (( SECONDS < fin )); do
    local t=$(top -l 2 -s 1 -pid $p -stats cpu,mem 2>/dev/null | tail -1)
    local calor=$(notifyutil -g com.apple.system.thermalpressurelevel 2>/dev/null | awk '{print $2}')
    local swap=$(sysctl -n vm.swapusage 2>/dev/null | sed 's/.*used = \([0-9.]*\)M.*/\1/')
    echo "$t ${calor:-0} ${swap:-0}" >> $muestras
    sleep $PASO
  done
  resumenes $log | tail -n +$((antes + 1)) > $muestras.log
  parar >/dev/null 2>&1
  wait 2>/dev/null
  local proc=$(awk '{ m=$2; u=substr(m,length(m)); if (m ~ /[GMK][+-]?$/) { sub(/[+-]$/,"",m); u=substr(m,length(m)) }
      v=m+0; if (u=="M") v/=1024; if (u=="K") v/=1048576
      c+=$1; g+=v; h+=$3; s+=$4; n++ } END { if (n) printf "%.0f,%.2f,%.1f,%.0f", c/n, g/n, h/n, s/n; else printf ",,," }' $muestras)
  local fps=$(grep -o ' fps=[0-9.]*' $muestras.log | cut -d= -f2 | sort -n | awk '{a[NR]=$1} END { if (NR) printf "%.1f,%.1f", a[int((NR+1)/2)], a[int(NR/10)+1]; else printf "," }')
  local errores=$(grep -c -v 'gpu_errors=0' $muestras.log)
  rm -f $muestras $muestras.log
  [[ -f $CSV ]] || echo "nombre,cpu_pct,memoria_gb,calor,swap_mb,fps_mediana,fps_bajos,ventanas_con_error,ajustes" > $CSV
  echo "$nombre,$proc,$fps,$errores,\"$*\"" >> $CSV
  tabla
}

tabla() {
  echo
  cut -d, -f1-8 $CSV | column -t -s,
}

# "confirmar": is the smallest render size really better? After a discarded warm-up run, base and smallest
# alternate as A B B A, so a slow drift favours neither. It wins if its low frame rate averages 1 fps more,
# and then the launcher app is set to it.
if [[ $1 == confirmar ]]; then
  CSV=$HOME/medidas-confirmar.csv
  [[ -f $CSV ]] && mv $CSV $CSV.anterior
  echo "Primero una vuelta para calentar el Mac (no cuenta)."
  CSV=$(mktemp) medir calentamiento >/dev/null
  medir base-1; medir minima-1 WINMAC_RENDER_SCALE=0.4; medir minima-2 WINMAC_RENDER_SCALE=0.4; medir base-2
  # A run with GPU errors draws little and reports a false frame rate: it makes the whole comparison invalid.
  veredicto=$(awk -F, '/^(base|minima)-/ && $8+0 > 0 { mal=1 } /^base-/ { a+=$7; na++ } /^minima-/ { b+=$7; nb++ }
    END { if (mal) print "errores"; else if (na!=2 || nb!=2) print "incompleto"; else printf "%s %.1f %.1f", (b/nb - a/na >= 1 ? "minima" : "base"), a/na, b/nb }' $CSV)
  echo
  case $veredicto in
    minima*)
      pkill -x lanzador
      defaults write local.milanzador "v2.Resolucion interna" -int 3
      defaults write local.milanzador "v2.perfil" -int 3
      echo "Gana la resolucion minima (fps bajos, base y minima: ${veredicto#* }). Ya esta puesta en Mi Lanzador." ;;
    base*) echo "No hay diferencia clara (fps bajos, base y minima: ${veredicto#* }). La app se queda como estaba." ;;
    errores) echo "Hubo errores de la grafica en alguna vuelta: la comparacion no vale y no cambio nada." ;;
    *) echo "Faltan medidas; no cambio nada." ;;
  esac
  exit
fi
if [[ $# -gt 0 ]]; then medir "$@"; exit; fi

# One change each against "base"; "base2" repeats it at the end to show how much chance and heat move the numbers.
PRUEBAS=(
  "base"
  "resolucion-minima WINMAC_RENDER_SCALE=0.4"
  "cache-disco WINMAC_DSTORAGE_MEMCACHE_MB=256"
  "lectura WINMAC_DSTORAGE_WORKERS=4"
  "memoria-hilos WINMAC_HEAP_SYNC_THREADS=2"
  "graficos-hilos WINMAC_SUBRENDER_WORKERS=5"
  "base2"
)
i=0
for prueba in $PRUEBAS; do
  (( i++ )) && { echo "Reposo de ${REPOSO}s para que se enfrie."; sleep $REPOSO; }
  medir ${=prueba}
done
echo "Terminado. Resultados en $CSV"
