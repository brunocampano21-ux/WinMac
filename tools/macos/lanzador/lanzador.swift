// Personal launcher window for running a title with WinMac on a 16 GB Apple Silicon Mac.
// It only writes a zsh script that calls the functions in ~/winmac-funciones.zsh; it holds no game files or paths.
// Build: swiftc tools/macos/lanzador/lanzador.swift -o <app>/Contents/MacOS/lanzador
// SPDX-License-Identifier: GPL-3.0-or-later
import AppKit
import GameController

struct Opcion {
    let nombre: String
    let campos: String
    let env: String
    var ini: String = ""   // cambio en settings.ini (menu F10)
}
struct Ajuste {
    let nombre: String
    let opciones: [Opcion]
    let porPerfil: [Int]   // Rendimiento, Equilibrado, Fabrica
}

func campo(_ n: String, _ c: String) -> Opcion { Opcion(nombre: n, campos: c, env: "") }
func vari(_ n: String, _ e: String) -> Opcion { Opcion(nombre: n, campos: "", env: e) }
let fab = Opcion(nombre: "Fabrica", campos: "", env: "")
func ini(_ n: String, _ clave: String, _ valor: String) -> Opcion {
    Opcion(nombre: n, campos: "", env: "", ini: "s/^\(clave) = .*/\(clave) = \(valor)/")
}

func dos(_ nombre: String, _ bajo: String, _ perfil: [Int]) -> Ajuste {
    Ajuste(nombre: nombre, opciones: [campo("Bajo", bajo), fab], porPerfil: perfil)
}
func tres(_ nombre: String, _ bajo: String, _ medio: String, _ perfil: [Int] = [0, 1, 2]) -> Ajuste {
    Ajuste(nombre: nombre, opciones: [campo("Bajo", bajo), campo("Medio", medio), fab], porPerfil: perfil)
}

let video: [Ajuste] = [
    Ajuste(nombre: "Resolucion", opciones: [
        vari("1280 x 720", "WINMAC_OUTPUT=1280x720"), vari("1664 x 936", "WINMAC_OUTPUT=1664x936"),
        vari("1920 x 1080", "WINMAC_OUTPUT=1920x1080")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Resolucion interna", opciones: [
        vari("Rendimiento", "WINMAC_UPSCALER_MODE=50%"), vari("Equilibrado", ""),
        vari("Calidad", "WINMAC_UPSCALER_MODE=quality"), vari("Minima (borroso)", "WINMAC_RENDER_SCALE=0.4")], porPerfil: [1, 1, 2]),
    Ajuste(nombre: "Nitidez", opciones: [
        vari("0.2", "WINMAC_METALFX_SHARPNESS=0.2"), vari("0.4", "WINMAC_METALFX_SHARPNESS=0.4"),
        vari("0.6", "WINMAC_METALFX_SHARPNESS=0.6"), vari("0.8", "WINMAC_METALFX_SHARPNESS=0.8")], porPerfil: [1, 1, 1]),
    Ajuste(nombre: "Limite de FPS", opciones: [
        ini("30", "frame_rate", "30"), ini("40", "frame_rate", "40"), ini("60", "frame_rate", "60")], porPerfil: [2, 2, 2]),
    Ajuste(nombre: "Frame generation", opciones: [
        ini("Si", "frame_generation", "on"), ini("No", "frame_generation", "off")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Gente y trafico", opciones: [
        vari("Muy poca", "WINMAC_CROWD_DENSITY=0.1 WINMAC_TRAFFIC_DENSITY=0.1"),
        vari("Media", "WINMAC_CROWD_DENSITY=0.5 WINMAC_TRAFFIC_DENSITY=0.5"),
        vari("Toda", "WINMAC_CROWD_DENSITY=1 WINMAC_TRAFFIC_DENSITY=1")], porPerfil: [0, 0, 1]),
    Ajuste(nombre: "Distancia de dibujado", opciones: [
        vari("Corta", "WINMAC_DRAW_SCALE=0.5"), vari("Normal", "WINMAC_DRAW_SCALE=0.7"),
        vari("Completa", "WINMAC_DRAW_SCALE=1")], porPerfil: [0, 1, 2]),
    Ajuste(nombre: "Colchon de sonido", opciones: [
        vari("Normal", ""), vari("Grande (prueba)", "WINMAC_AUDIO_CUSHION_MS=60")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Preparar shaders al arrancar", opciones: [
        vari("Si (menos cortes)", ""), vari("No (arranca antes)", "WINMAC_PREWARM=0")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Prioridad de hilos (v0.1.18)", opciones: [
        vari("No", ""), vari("Si (prueba)", "WINMAC_METAL_THREAD_PRIORITY=1")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Lectura del mando", opciones: [
        vari("Normal", ""), vari("PS4/PS5 nativa (prueba)", "WINMAC_DUALSENSE=1 WINMAC_DUALSENSE_FEEDBACK=0 WINMAC_NATIVE_ANY_PAD=1"),
        vari("Directa (prueba)", "WINMAC_XINPUT_ASYNC=0")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Cola Metal 4", opciones: [
        vari("No (como hasta ahora)", "WINMAC_METAL4_CMD=0"), vari("Si (prueba)", "WINMAC_METAL4_CMD=1")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Imagenes intermedias", opciones: [
        vari("Normal", ""), vari("Bordes anchos (prueba)", "WINMAC_METALFX_FG_PRESERVE=0"),
        vari("Metodo de antes", "WINMAC_METALFX_FG_PROJECT=0")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Brillo de personajes", opciones: [
        vari("Como hasta ahora", "WINMAC_AMBIENT_FLOOR=0.10 WINMAC_AMBIENT_MIX=0.2,1.2,0.2,1.5"),
        vari("Menos", "WINMAC_AMBIENT_FLOOR=0.05 WINMAC_AMBIENT_MIX=0.2,1.2,0.2,1.0"),
        vari("Minimo", "WINMAC_AMBIENT_FLOOR=0 WINMAC_AMBIENT_MIX=0.2,1.2,0.1,0.7"),
        vari("A la mitad (prueba)", "WINMAC_AMBIENT=estimate:0.5 WINMAC_AMBIENT_FLOOR=0.05"),
        vari("Sin luz estimada (prueba)", "WINMAC_AMBIENT=0")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Caras (v0.1.21)", opciones: [
        vari("Como el juego", ""), vari("Mas claras", "WINMAC_HAIR_BLUR=0.5"),
        vari("Sin desenfoque (prueba)", "WINMAC_HAIR_BLUR=0")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Fisica del rio", opciones: [
        vari("Como ahora", ""), vari("La del juego", "WINMAC_TIME_STEP_MAX=")], porPerfil: [0, 0, 0]),
]

// Lo que ya sabemos que va bien en este Mac: siempre activado y sin boton.
let fijos = [
    "WINMAC_STREAM_BUDGET=3500", "WINMAC_METAL_GOVERNOR=1", "WINMAC_PROMPTS=playstation",
    "WINMAC_METAL_DISPLAY_SYNC=1",
    "WINMAC_NATIVE_ATOMICS=0", "WINMAC_MTL4_ALIAS_VISIBILITY=0",
]

let graficos: [Ajuste] = [
    dos("Calidad de texturas", "texture_quality=0", [0, 1, 1]),
    dos("Calidad de iluminacion", "lighting_quality=0", [0, 1, 1]),
    dos("Iluminacion global", "global_illumination_quality=0", [0, 1, 1]),
    dos("Calidad de sombras", "directional_shadow_quality=0", [1, 1, 1]),
    tres("Sombras suaves", "shadow_soft_shadows=0", "shadow_soft_shadows=1", [1, 1, 2]),
    tres("Calidad de espejos", "mirror_quality=0", "mirror_quality=1"),
    tres("Calidad del agua",
         "water_quality=0,water_lighting_quality=0,water_simulation_quality=0,water_surface_wave_sim_quality=0,water_reflection_ssr=0,water_reflection_res_x=256,water_reflection_res_y=128",
         "water_quality=2,water_lighting_quality=1"),
    tres("Volumetricos (niebla, humo)", "volumetrics_quality=0", "volumetrics_quality=2"),
    dos("Particulas", "particle_quality=0", [0, 1, 1]),
]

let avanzado: [Ajuste] = [
    dos("Oclusion de reflejos", "ssro_sample_count=1", [0, 1, 1]),
    dos("Relieve (parallax)", "pom_quality=0", [0, 1, 1]),
    tres("Transparencias", "alpha_transmission=0", "alpha_transmission=1"),
    tres("Profundidad de materiales", "deepsurface_quality=0", "deepsurface_quality=1"),
    tres("Calidad de decals", "decal_quality=0", "decal_quality=1", [2, 2, 2]),
    dos("Dispersion en la piel", "subsurface_scatter_quality=0", [1, 1, 1]),
    dos("Calidad de pelaje", "fur_display_quality=0", [1, 1, 1]),
    dos("Sombras de particulas", "shadow_particle_shadows=0", [0, 1, 1]),
    tres("Detalle de hierba", "grass_lod=0.5", "grass_lod=0.65"),
    dos("Detalle geometrico", "lod_scale=0.75", [0, 1, 1]),
    tres("Nitidez de texturas", "manual_mip_bias=0", "manual_mip_bias=-1", [2, 2, 2]),
]

// Tras cerrar el juego: cifras de la partida, que se ha hecho, y una linea en ~/mi-historial.csv.
let registro = #"""
resumen=$(perl -pe 's/\e\[[0-9;]*m//g' ~/winmac-app.log 2>/dev/null | grep -a "metal frame summary")
if [[ -n $resumen ]]; then
  n=$(print -r -- "$resumen" | wc -l | tr -d ' ')
  resumen=$(print -r -- "$resumen" | LC_ALL=C awk '{ f=$0; sub(/.* fps=/,"",f); g=$0; sub(/.* gpu_ms=/,"",g); if (!(f+0 > 25 && g+0 < 20 && /gpu_ms=/)) print }')
  n=$(print -r -- "$resumen" | wc -l | tr -d ' ')
  fps=$(print -r -- "$resumen" | grep -o ' fps=[0-9.]*' | cut -d= -f2 | LC_ALL=C sort -n | LC_ALL=C awk '{a[NR]=$1} END { if (NR) printf "%.1f,%.1f", a[int((NR+1)/2)], a[int(NR/10)+1]; else printf "," }')
  errores=$(print -r -- "$resumen" | grep -c -v 'gpu_errors=0')
  calor=$(LC_ALL=C awk '{s+=$1; k++} END { if (k) printf "%.1f", s/k }' $TERMICO)
  hizo=$(osascript -e 'choose from list {"Paseo", "Coche o avion", "Tiroteos", "Un poco de todo"} with title "Quickly" with prompt "Que has hecho en esta partida? Para marcar varias, usa Command." with multiple selections allowed' 2>/dev/null)
  [[ -z $hizo || $hizo == false ]] && hizo="sin decir"
  [[ -f ~/mi-historial.csv ]] || echo "fecha,minutos,fps,fps_bajos,errores,calor,hizo,ajustes" > ~/mi-historial.csv
  echo "$(date '+%d/%m %H:%M'),$((n * 5 / 60)),$fps,$errores,$calor,${hizo//, /+},$ETIQUETA" >> ~/mi-historial.csv
  echo "Partida apuntada en el historial."
fi
rm -f $TERMICO
"""#

// Todo lo medido en la ultima partida, sin rutas del usuario, al portapapeles.
let informe = #"""
#!/bin/zsh
python3 - <<'PY'
import collections, glob, os, re, subprocess
home = os.path.expanduser("~")
logs = [f for f in glob.glob(home + "/winmac-*.log") if "calentar" not in f]
if not logs:
    raise SystemExit("No hay ningun registro de partidas.")
path = max(logs, key=os.path.getmtime)
ansi = re.compile(r"\x1b\[[0-9;]*m")
num = lambda line, key: float(m.group(1)) if (m := re.search(r"\b" + key + r"=([0-9.]+)", line)) else 0.0
frames, thermal, errors, warns, kinds = [], collections.Counter(), collections.Counter(), collections.Counter(), collections.Counter()
mem, mem_max, pool, budget, lines = 0.0, 0.0, 0.0, 0.0, 0
crudos, heats, notas, switches = [], [], collections.Counter(), collections.Counter()

# Nada de rutas ni nombres de discos en lo que se pega.
def limpio(t):
    t = t.replace(home, "~")
    t = re.sub(r"(/Volumes|/Users|[A-Za-z]:\\)[^\s\"',)]*( [^\s\"',)]*[\\/][^\s\"',)]*)*", "<ruta>", t)
    return t

def corre(*orden):
    try:
        return subprocess.run(orden, capture_output=True, text=True, timeout=20).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return ""

with open(path, errors="replace") as log:
    for line in log:
        lines += 1
        line = ansi.sub("", line.rstrip("\n"))
        if "metal frame summary" in line:
            crudos.append({k: float(v) for k, v in re.findall(r"\b([a-z_0-9]+)=([0-9]+(?:\.[0-9]+)?)", line)})
            frames.append({k: num(line, k) for k in ("fps", "frame_ms", "gpu_ms", "upload_ms", "gpu_errors", "hitches", "skipped", "worst_ms", "unmap_wait_ms")})
            continue
        if m := re.search(r"thermal pressure level (\d)", line):
            thermal[m.group(1)] += 1
            heats.append((len(frames) * 5 // 60, m.group(1)))
        if "WINMAC_" in line and " ERROR " not in line and " WARN " not in line:
            switches[re.sub(r"(?<![=\w.])[0-9]+(\.[0-9]+)?", "N", limpio(re.sub(r"^\S+Z\s+INFO\s+", "", line)))[:110]] += 1
        if re.search(r"DualShock|DualSense|Metal ?4|metal4|pipelines? (prepared|ready)|winmac: v0|memory pressure|device lost|no frame for", line, re.I):
            notas[limpio(re.sub(r"0x[0-9a-f]+|\d{4,}", "N", re.sub(r"^\S+Z\s+\w+\s+", "", line)))[:160]] += 1
        if m := re.search(r"memory at .*device ([0-9.]+) GiB allocated of ([0-9.]+) GiB", line):
            mem_max, mem = float(m.group(2)), max(mem, float(m.group(1)))
        if m := re.search(r"by the title's \(g_mem_stream_pool_used, budget ([0-9.]+) MB", line):
            budget = float(m.group(1))
        if m := re.search(r"([0-9.]+) MB by the title's", line):
            pool = max(pool, float(m.group(1)))
        for k in re.findall(r"kIOGPUCommandBufferCallbackError(\w+)", line):
            kinds[k] += 1
        bad = " ERROR " in line or re.search(r"winmac_metal:.*(failed|error)|panicked|out of memory", line, re.I)
        warn = " WARN " in line
        if bad or warn:
            text = limpio(re.sub(r"^\S+Z\s+(ERROR|WARN)\s+", "", line))
            text = re.sub(r"0x[0-9a-f]+|\d+", "N", text)[:150]
            (errors if bad else warns)[text] += 1
quietas = [r for r in frames if r["gpu_ms"] < 20 and r["fps"] > 25]
frames = [r for r in frames if r not in quietas]
med = lambda v: sorted(v)[len(v) // 2] if v else 0
low = lambda v: sorted(v)[len(v) // 10] if v else 0
col = lambda rows, k: [r[k] for r in rows]
out = ["== INFORME %s (%d lineas de registro)" % (os.path.basename(path), lines)]
if quietas:
    out.append("no cuento %d min de menu o pausa" % (len(quietas) * 5 // 60))
if frames:
    out.append("duracion %d min | fps mediana %.1f, flojos %.1f" % (len(frames) * 5 // 60, med(col(frames, "fps")), low(col(frames, "fps"))))
    out.append("fotograma %.0f ms | grafica %.0f ms | subida de datos %.0f ms | esperas %.0f ms" % (
        med(col(frames, "frame_ms")), med(col(frames, "gpu_ms")), med(col(frames, "upload_ms")), med(col(frames, "unmap_wait_ms"))))
    out.append("errores de grafica %d | tirones %d | dibujos saltados %d | peor fotograma %.0f ms | parones de mas de 1 s: %d" % (
        max(col(frames, "gpu_errors")), sum(col(frames, "hitches")), sum(col(frames, "skipped")), max(col(frames, "worst_ms")), sum(f > 1000 for f in col(frames, "frame_ms"))))
    out.append("por tramos (minuto: fps / fotograma ms / grafica ms)")
    step = max(1, -(-len(frames) // 8))
    for i in range(0, len(frames), step):
        part = frames[i:i + step]
        out.append("  %3d: %5.1f / %4.0f / %3.0f" % (i * 5 // 60, med(col(part, "fps")), med(col(part, "frame_ms")), med(col(part, "gpu_ms"))))
else:
    out.append("sin medidas de fotogramas")
out.append("calor (cambios a nivel 0/1/2/3): %d/%d/%d/%d" % tuple(thermal[str(i)] for i in range(4)))
out.append("memoria de grafica maxima %.1f de %.1f GB | texturas en carga %.0f de %.0f MB" % (mem, mem_max, pool, budget))
if kinds:
    out.append("tipos de fallo de grafica: " + ", ".join("%s %d" % kv for kv in kinds.most_common()))
for title, found, n in (("errores", errors, 15), ("avisos", warns, 15)):
    if found:
        out.append("%s mas repetidos:" % title)
        out += ["  %dx %s" % (c, t) for t, c in found.most_common(n)]
out.append("== EQUIPO")
out.append("WinMac %s | macOS %s" % (corre("git", "-C", home + "/winmac", "describe", "--tags") or "?", corre("sw_vers", "-productVersion") or "?"))
libre = corre("df", "-h", "/System/Volumes/Data").splitlines()
if libre:
    out.append("disco libre: " + libre[-1].split()[3])
out.append("intercambio a disco: " + (corre("sysctl", "-n", "vm.swapusage") or "?"))
try:
    with open(home + "/mi-historial.csv", errors="replace") as h:
        rows = h.read().splitlines()
    out.append("== ULTIMAS PARTIDAS APUNTADAS")
    out += rows[:1] + rows[1:][-3:]
except OSError:
    pass
if crudos:
    out.append("== TODAS LAS MEDIDAS (tipico / 10% bajo / 10% alto / maximo), sin menus")
    utiles = [r for r in crudos if not (r.get("gpu_ms", 99) < 20 and r.get("fps", 0) > 25)] or crudos
    claves = []
    for r in utiles:
        claves += [k for k in r if k not in claves]
    for k in claves:
        v = sorted(r[k] for r in utiles if k in r)
        if v[-1]:
            out.append("  %s: %g / %g / %g / %g" % (k, v[len(v) // 2], v[len(v) // 10], v[len(v) * 9 // 10], v[-1]))
    out.append("== CADA 5 MINUTOS (minuto: fps / fotograma ms / grafica ms / subida ms / saltados)")
    for i in range(0, len(utiles), 60):
        part = utiles[i:i + 60]
        media = lambda k: med([r.get(k, 0) for r in part])
        out.append("  %3d: %5.1f / %4.0f / %3.0f / %3.0f / %d" % (i * 5 // 60, media("fps"), media("frame_ms"),
                   media("gpu_ms"), media("upload_ms"), sum(r.get("skipped", 0) for r in part)))
if heats:
    out.append("== CALOR (minuto:nivel) " + " ".join("%d:%s" % h for h in heats[:1] + heats[1:][-24:]))
for titulo, hallado, n in (("== SUCESOS", notas, 15), ("== AJUSTES QUE CITA EL REGISTRO", switches, 12)):
    if hallado:
        out.append(titulo)
        out += ["  %dx %s" % (c, t) for t, c in hallado.most_common(n)]
text = "\n".join(out)
print(text)
try:
    subprocess.run(["pbcopy"], input=text.encode(), check=True)
    print("\nYa esta copiado: pegalo en el chat.")
except OSError:
    pass
PY
"""#

// Con el juego congelado y sin cerrarlo: guarda donde esta cada hilo, para saber que se ha atascado.
let colgado = #"""
#!/bin/zsh
P=$(LC_ALL=C ps -Ao pid=,pcpu=,command= | grep -i 'winmac\.exe' | grep -v grep | LC_ALL=C sort -k2 -rn | head -1 | awk '{print $1}')
[[ -n $P ]] || { echo "El juego no esta abierto."; exit 1; }
cp ~/winmac-app.log ~/colgado-registro.log
echo "Escribe tu contrasena (no se ve al escribirla) y espera. NO cierres el juego todavia."
sudo sample $P 5 -file ~/colgado.txt || { echo "No se pudo hacer la foto."; exit 1; }
sudo chown $(whoami) ~/colgado.txt
ls -lh ~/colgado.txt
echo "Hecho. Ya puedes cerrar el juego y avisar en el chat."
"""#

// Las partidas de ~/mi-historial.csv en barras. Se dibuja al abrirla y nada mas.
struct Partida {
    let fecha: String
    let minutos: Int
    let fps: Double
    let flojos: Double
    let arm: Bool
}

// Sin las de menos de 10 minutos ni las que solo midieron un menu (fps altisimos).
func leerPartidas() -> [Partida] {
    let ruta = NSHomeDirectory() + "/mi-historial.csv"
    guard let texto = try? String(contentsOfFile: ruta, encoding: .utf8) else { return [] }
    let todas: [Partida] = texto.split(separator: "\n").compactMap { linea -> Partida? in
        let c = linea.split(separator: ",", omittingEmptySubsequences: false).map(String.init)
        guard c.count >= 8, let min = Int(c[1]), let fps = Double(c[2]), let flojos = Double(c[3]),
              min >= 10, fps > 0, fps < 45 else { return nil }
        return Partida(fecha: String(c[0].prefix(5)), minutos: min, fps: fps, flojos: flojos,
                       arm: c[7].hasSuffix("arm64"))
    }
    return Array(todas.suffix(16))
}

final class Grafica: NSView {
    var partidas: [Partida] = []

    override func draw(_ r: NSRect) {
        func escribir(_ t: String, _ x: CGFloat, _ y: CGFloat, _ tam: CGFloat, _ color: NSColor) {
            let atr: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: tam), .foregroundColor: color]
            let ancho = (t as NSString).size(withAttributes: atr).width
            (t as NSString).draw(at: NSPoint(x: x - ancho / 2, y: y), withAttributes: atr)
        }
        escribir("Azul: ARM64   Naranja: Rosetta   Color fuerte: tramos flojos   Debajo: minutos jugados",
                 bounds.midX, bounds.maxY - 22, 11, .secondaryLabelColor)
        if partidas.isEmpty {
            escribir("Todavia no hay partidas de 10 minutos o mas.", bounds.midX, bounds.midY, 13, .labelColor)
            return
        }
        let base: CGFloat = 40
        let alto = bounds.height - base - 48
        let maximo = max(20, partidas.map { $0.fps }.max() ?? 20)
        let paso = (bounds.width - 20) / CGFloat(partidas.count)
        for (i, p) in partidas.enumerated() {
            let x = 10 + CGFloat(i) * paso
            let centro = x + paso / 2
            let color: NSColor = p.arm ? .systemBlue : .systemOrange
            let h = alto * CGFloat(p.fps / maximo)
            color.withAlphaComponent(0.45).setFill()
            NSRect(x: x + 4, y: base, width: paso - 8, height: h).fill()
            color.setFill()
            NSRect(x: x + 4, y: base, width: paso - 8, height: alto * CGFloat(p.flojos / maximo)).fill()
            escribir(String(format: "%.1f", p.fps), centro, base + h + 3, 11, .labelColor)
            escribir(p.fecha, centro, 22, 10, .labelColor)
            escribir("\(p.minutos)", centro, 8, 10, .secondaryLabelColor)
        }
    }
}

final class Lanzador: NSObject, NSApplicationDelegate {
    var ventana: NSWindow!
    var perfil: NSSegmentedControl!
    var avanzados: NSStackView!
    var todo: NSStackView!
    var menus: [NSPopUpButton] = []
    let todos: [Ajuste] = video + graficos + avanzado
    let arm = NSButton(checkboxWithTitle: "ARM64: mas fps, mejor en sesiones cortas", target: nil, action: nil)
    let memoria = UserDefaults.standard
    let nombres = ["Rendimiento", "Equilibrado", "Bonito"]
    let misPerfiles = NSPopUpButton()
    let bateria = NSTextField(labelWithString: "Mando: sin dato de bateria")
    var ventanaGrafica: NSWindow?
    var reloj: Timer?
    var avisado = false
    let sinPerfil = "Mis perfiles"

    func applicationDidFinishLaunching(_ n: Notification) {
        perfil = NSSegmentedControl(labels: nombres, trackingMode: .selectOne, target: self, action: #selector(aplicarPerfil))
        for a in todos {
            let m = NSPopUpButton()
            m.addItems(withTitles: a.opciones.map { $0.nombre })
            let guardado = memoria.object(forKey: "v3." + a.nombre) as? Int ?? a.porPerfil[0]
            m.selectItem(at: max(0, min(guardado, a.opciones.count - 1)))
            m.target = self
            m.action = #selector(cambioManual)
            menus.append(m)
        }
        perfil.selectedSegment = memoria.object(forKey: "v3.perfil") as? Int ?? 0
        arm.state = memoria.bool(forKey: "arm") ? .on : .off

        let a = video.count
        let b = a + graficos.count
        avanzados = NSStackView(views: [
            columna("VIDEO", 0, a), columna("GRAFICOS", a, b), columna("DETALLE", b, todos.count),
        ])
        avanzados.alignment = .top
        avanzados.spacing = 20
        avanzados.edgeInsets = NSEdgeInsets(top: 0, left: 24, bottom: 8, right: 24)
        avanzados.isHidden = true

        llenarPerfiles(memoria.string(forKey: "miPerfil"))
        misPerfiles.target = self
        misPerfiles.action = #selector(cargarPerfil)
        arm.target = self
        arm.action = #selector(cambioManual)
        let guardar = NSButton(title: "Guardar perfil", target: self, action: #selector(guardarPerfil))
        let borrar = NSButton(title: "Borrar perfil", target: self, action: #selector(borrarPerfil))
        let filaPerfiles = NSStackView(views: [misPerfiles, guardar, borrar])
        filaPerfiles.spacing = 10
        bateria.isHidden = true   // solo se ve si macOS da el dato
        bateria.textColor = .secondaryLabelColor
        bateria.font = NSFont.systemFont(ofSize: 11)

        let jugar = NSButton(title: "JUGAR", target: self, action: #selector(empezar))
        jugar.keyEquivalent = "\r"
        jugar.controlSize = .large
        jugar.widthAnchor.constraint(equalToConstant: 280).isActive = true
        let cerrar = NSButton(title: "Cerrar juego", target: self, action: #selector(parar))
        let resumen = NSButton(title: "Informe a fondo", target: self, action: #selector(verInforme))
        let historial = NSButton(title: "Historial", target: self, action: #selector(verHistorial))
        let grafica = NSButton(title: "Grafica", target: self, action: #selector(verGrafica))
        let atascado = NSButton(title: "Se ha colgado", target: self, action: #selector(verColgado))
        let ajustes = NSButton(title: "Ajustes avanzados", target: self, action: #selector(verAvanzados))
        let otros = NSStackView(views: [cerrar, atascado, resumen, historial, grafica, ajustes])
        otros.spacing = 10

        todo = NSStackView(views: [perfil, filaPerfiles, arm, jugar, bateria, otros, avanzados])
        todo.orientation = .vertical
        todo.alignment = .centerX
        todo.spacing = 16
        todo.edgeInsets = NSEdgeInsets(top: 24, left: 24, bottom: 24, right: 24)
        // La ventana, 48 puntos mas ancha que la fila de botones, para que no toquen los bordes.
        todo.widthAnchor.constraint(greaterThanOrEqualTo: otros.widthAnchor, constant: 48).isActive = true

        ventana = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 420, height: 220),
                           styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        ventana.title = "Quickly"
        ventana.contentView = todo
        ventana.setContentSize(todo.fittingSize)
        ventana.center()
        ventana.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        // La bateria del mando: al conectarlo y cada 5 minutos, nada mas.
        NotificationCenter.default.addObserver(self, selector: #selector(mirarBateria),
                                               name: .GCControllerDidConnect, object: nil)
        reloj = Timer.scheduledTimer(timeInterval: 300, target: self, selector: #selector(mirarBateria),
                                     userInfo: nil, repeats: true)
        reloj?.tolerance = 60
        mirarBateria()
    }

    // Tanto por ciento, o nil si no hay mando o macOS no lo sabe.
    func cargaDelMando() -> (carga: Int, cargando: Bool)? {
        for c in GCController.controllers() {
            guard let b = c.battery, !(b.batteryState == .unknown && b.batteryLevel <= 0) else { continue }
            return (Int((b.batteryLevel * 100).rounded()), b.batteryState == .charging)
        }
        return nil
    }

    @objc func mirarBateria() {
        let m = cargaDelMando()
        if bateria.isHidden != (m == nil) {
            bateria.isHidden = m == nil
            ajustarVentana()
        }
        guard let m = m else { return }
        let carga = m.carga, cargando = m.cargando
        bateria.stringValue = "Mando: \(carga) %" + (cargando ? " (cargando)" : "")
        if cargando || carga > 30 { avisado = false }
        if !cargando && carga <= 15 && !avisado {
            avisado = true
            NSSound(named: "Funk")?.play()
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            p.arguments = ["-e", "display notification \"Queda un \(carga) % de bateria\" with title \"Mando\""]
            try? p.run()
        }
    }

    func perfilesGuardados() -> [String: [String: String]] {
        memoria.dictionary(forKey: "perfiles") as? [String: [String: String]] ?? [:]
    }

    func llenarPerfiles(_ elegido: String?) {
        let guardados = perfilesGuardados().keys.sorted()
        misPerfiles.removeAllItems()
        misPerfiles.addItems(withTitles: [sinPerfil] + guardados)
        if let e = elegido, guardados.contains(e) { misPerfiles.selectItem(withTitle: e) }
    }

    @objc func cargarPerfil() {
        let nombre = misPerfiles.titleOfSelectedItem ?? sinPerfil
        guard let valores = perfilesGuardados()[nombre] else { return }
        for (i, a) in todos.enumerated() {
            if let v = valores[a.nombre], menus[i].item(withTitle: v) != nil { menus[i].selectItem(withTitle: v) }
        }
        arm.state = valores["arm"] == "1" ? .on : .off
        perfil.selectedSegment = -1
        memoria.set(nombre, forKey: "miPerfil")
        memoria.set(nombre, forKey: "editando")
    }

    @objc func guardarPerfil() {
        let campo = NSTextField(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        let anterior = memoria.string(forKey: "editando") ?? memoria.string(forKey: "miPerfil") ?? ""
        campo.stringValue = perfilesGuardados()[anterior] != nil ? anterior : ""
        let pregunta = NSAlert()
        pregunta.messageText = "Nombre del perfil"
        pregunta.informativeText = "Guarda los ajustes de ahora. Con el mismo nombre editas ese perfil; con otro creas uno nuevo."
        pregunta.accessoryView = campo
        pregunta.addButton(withTitle: "Guardar")
        pregunta.addButton(withTitle: "Cancelar")
        pregunta.window.initialFirstResponder = campo
        guard pregunta.runModal() == .alertFirstButtonReturn else { return }
        // Sin comas ni comillas: el nombre va al historial.
        let nombre = campo.stringValue.filter { !",'\"\\".contains($0) }.trimmingCharacters(in: .whitespaces)
        if nombre.isEmpty || nombre == sinPerfil { return }
        var valores = ["arm": arm.state == .on ? "1" : "0"]
        for (i, a) in todos.enumerated() { valores[a.nombre] = menus[i].titleOfSelectedItem ?? "" }
        var guardados = perfilesGuardados()
        guardados[nombre] = valores
        memoria.set(guardados, forKey: "perfiles")
        memoria.set(nombre, forKey: "miPerfil")
        memoria.set(nombre, forKey: "editando")
        llenarPerfiles(nombre)
    }

    @objc func borrarPerfil() {
        let nombre = misPerfiles.titleOfSelectedItem ?? sinPerfil
        var guardados = perfilesGuardados()
        guard guardados[nombre] != nil else { return }
        let pregunta = NSAlert()
        pregunta.messageText = "Borrar el perfil \(nombre)?"
        pregunta.addButton(withTitle: "Borrar")
        pregunta.addButton(withTitle: "Cancelar")
        guard pregunta.runModal() == .alertFirstButtonReturn else { return }
        guardados[nombre] = nil
        memoria.set(guardados, forKey: "perfiles")
        memoria.removeObject(forKey: "miPerfil")
        llenarPerfiles(nil)
    }

    @objc func verGrafica() {
        let vista = Grafica(frame: NSRect(x: 0, y: 0, width: 820, height: 340))
        vista.partidas = leerPartidas()
        let v = ventanaGrafica ?? NSWindow(contentRect: vista.frame, styleMask: [.titled, .closable],
                                           backing: .buffered, defer: false)
        v.isReleasedWhenClosed = false
        v.title = "Mis partidas (fps)"
        v.contentView = vista
        if ventanaGrafica == nil { v.center() }
        ventanaGrafica = v
        v.makeKeyAndOrderFront(nil)
    }

    @objc func verAvanzados() {
        avanzados.isHidden.toggle()
        ajustarVentana()
    }

    func ajustarVentana() {
        let arriba = NSPoint(x: ventana.frame.minX, y: ventana.frame.maxY)
        todo.layoutSubtreeIfNeeded()
        ventana.setContentSize(todo.fittingSize)
        ventana.setFrameTopLeftPoint(arriba)
    }

    func columna(_ titulo: String, _ desde: Int, _ hasta: Int) -> NSStackView {
        var filas: [[NSView]] = []
        for i in desde..<hasta {
            let etiqueta = NSTextField(labelWithString: todos[i].nombre)
            filas.append([etiqueta, menus[i]])
        }
        let rejilla = NSGridView(views: filas)
        // Cada fila con la misma altura, mayor que la de un menu, para que no se monten.
        rejilla.rowSpacing = 6
        for i in 0..<rejilla.numberOfRows {
            rejilla.row(at: i).height = 26
            rejilla.row(at: i).yPlacement = .center
        }
        rejilla.setContentHuggingPriority(.required, for: .vertical)
        rejilla.setContentCompressionResistancePriority(.required, for: .vertical)
        let cabecera = NSTextField(labelWithString: titulo)
        cabecera.font = NSFont.boldSystemFont(ofSize: 13)
        let pila = NSStackView(views: [cabecera, rejilla])
        pila.orientation = .vertical
        pila.alignment = .leading
        return pila
    }

    @objc func aplicarPerfil() {
        let p = perfil.selectedSegment
        if p < 0 { return }
        misPerfiles.selectItem(at: 0)
        memoria.removeObject(forKey: "miPerfil")
        memoria.removeObject(forKey: "editando")
        for (i, a) in todos.enumerated() { menus[i].selectItem(at: a.porPerfil[p]) }
    }

    // Al tocar un ajuste ya no es ninguno de los tres perfiles.
    @objc func cambioManual() {
        perfil.selectedSegment = -1
        misPerfiles.selectItem(at: 0)
        memoria.removeObject(forKey: "miPerfil")
    }

    @objc func empezar() {
        if let m = cargaDelMando(), !m.cargando, m.carga <= 25 {
            let aviso = NSAlert()
            aviso.messageText = "El mando tiene un \(m.carga) % de bateria"
            aviso.informativeText = "Puede apagarse a mitad de la partida."
            aviso.addButton(withTitle: "Jugar igualmente")
            aviso.addButton(withTitle: "Cancelar")
            if aviso.runModal() != .alertFirstButtonReturn { return }
        }
        var campos: [String] = []
        var cambios: [String] = []
        var env: [String] = fijos
        for (i, a) in todos.enumerated() {
            let o = a.opciones[menus[i].indexOfSelectedItem]
            if !o.campos.isEmpty { campos.append(o.campos) }
            if !o.env.isEmpty { env.append(o.env) }
            if !o.ini.isEmpty { cambios.append("-e '" + o.ini + ";'") }
            memoria.set(menus[i].indexOfSelectedItem, forKey: "v3." + a.nombre)
        }
        memoria.set(perfil.selectedSegment, forKey: "v3.perfil")
        memoria.set(arm.state == .on, forKey: "arm")
        if !campos.isEmpty { env.append("WINMAC_TITLE_SET=" + campos.joined(separator: ",")) }
        let modo = arm.state == .on ? "WINMAC_WINE_ARM64=1" : ""
        let ajustes = env.joined(separator: " ")
        var menuF10 = ""
        if !cambios.isEmpty {
            menuF10 = "find ~/Library/Application\\ Support/WinMac/Saves -name settings.ini -exec perl -pi "
                + cambios.joined(separator: " ") + " {} +"
        }
        let p = perfil.selectedSegment
        let propio = misPerfiles.indexOfSelectedItem > 0 ? misPerfiles.titleOfSelectedItem : nil
        var etiqueta = "perfil=" + (propio ?? (p < 0 ? "Personalizado" : nombres[p]))
        let anotados = ["Resolucion interna": "res", "Gente y trafico": "gente",
                        "Colchon de sonido": "colchon", "Limite de FPS": "limite",
                        "Prioridad de hilos (v0.1.18)": "prioridad",
                        "Lectura del mando": "mando", "Cola Metal 4": "metal4",
                        "Imagenes intermedias": "intermedias",
                        "Brillo de personajes": "brillo",
                        "Caras (v0.1.21)": "caras"]
        for (i, a) in todos.enumerated() {
            if let corto = anotados[a.nombre] { etiqueta += " \(corto)=\(a.opciones[menus[i].indexOfSelectedItem].nombre)" }
        }
        if arm.state == .on { etiqueta += " arm64" }
        let inicio = """
        #!/bin/zsh -i
        source ~/winmac-funciones.zsh
        cd ~/winmac || exit 1
        \(menuF10)
        ETIQUETA='\(etiqueta)'
        TERMICO=$(mktemp)
        ( while true; do notifyutil -g com.apple.system.thermalpressurelevel | awk '{print $2}' >> $TERMICO; sleep 10; done ) &
        BUCLE=$!
        probar app \(ajustes) \(modo)
        kill $BUCLE 2>/dev/null
        parar
        """
        let fin = """
        plow calentar \(ajustes) WINMAC_PREWARM=recent \(modo)
        evaluar app 2>&1 | head -1
        """
        abrirEnTerminal(inicio + "\n" + registro + "\n" + fin, "partida.command")
    }

    func abrirEnTerminal(_ guion: String, _ nombre: String) {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(nombre)
        try? guion.write(to: url, atomically: true, encoding: .utf8)
        try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: url.path)
        NSWorkspace.shared.open(url)
    }

    @objc func verColgado() { abrirEnTerminal(colgado, "colgado.command") }

    @objc func verInforme() { abrirEnTerminal(informe, "informe.command") }

    @objc func verHistorial() {
        let guion = """
        #!/bin/zsh
        f=~/mi-historial.csv
        [[ -f $f ]] || { echo "Todavia no hay partidas apuntadas."; exit; }
        ( head -1 $f; tail -n +2 $f | tail -20 ) | column -t -s,
        """
        abrirEnTerminal(guion, "historial.command")
    }

    @objc func parar() {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/zsh")
        p.arguments = ["-ic", "parar"]
        try? p.run()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ a: NSApplication) -> Bool { true }
}

// El icono de Quickly: una Q y una Y negras de letra universitaria con doble borde.
func dibujarIcono(_ lado: Int) -> Data? {
    guard let mapa = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: lado, pixelsHigh: lado, bitsPerSample: 8,
                                      samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                      colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
          let contexto = NSGraphicsContext(bitmapImageRep: mapa) else { return nil }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = contexto
    let escala = NSAffineTransform()
    escala.scale(by: CGFloat(lado) / 1024)
    escala.concat()

    NSColor.white.setFill()
    let fondo = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
    fondo.fill()
    NSColor(white: 0.82, alpha: 1).setStroke()
    fondo.lineWidth = 3
    fondo.stroke()

    // Coordenadas del diseno (y hacia abajo), en orden de pintado: n la Q, r la Y (las dos negras), b fondo.
    let capas: [(Character, [(CGFloat, CGFloat)])] = [
        ("n", [(803, 566), (946, 566), (998, 618), (998, 798), (1032, 833), (983, 883), (969, 869), (946, 892), (802, 892), (750, 840), (750, 618)]),
        ("b", [(807, 575), (942, 575), (989, 622), (989, 802), (1020, 833), (983, 870), (969, 856), (942, 883), (806, 883), (759, 836), (759, 622)]),
        ("n", [(811, 584), (938, 584), (981, 627), (981, 810), (1005, 833), (983, 856), (969, 842), (938, 874), (810, 874), (768, 832), (768, 627)]),
        ("b", [(843, 621), (906, 621), (927, 642), (927, 752), (905, 730), (880, 755), (927, 802), (927, 816), (906, 837), (843, 837), (822, 816), (822, 642)]),
        ("n", [(847, 630), (902, 630), (918, 646), (918, 730), (905, 718), (868, 755), (918, 805), (918, 812), (902, 828), (847, 828), (831, 812), (831, 646)]),
        ("b", [(850, 639), (899, 639), (909, 649), (909, 709), (905, 705), (855, 755), (909, 809), (899, 819), (850, 819), (840, 809), (840, 649)]),
        ("r", [(922, 496), (1029, 496), (1029, 541), (1048, 560), (1067, 541), (1067, 496), (1171, 496), (1171, 546), (1137, 546), (1078, 605), (1078, 672), (1092, 672), (1092, 723), (1004, 723), (1004, 672), (1017, 672), (1017, 608), (955, 546), (922, 546)]),
        ("b", [(928, 502), (1023, 502), (1023, 544), (1048, 569), (1073, 544), (1073, 502), (1165, 502), (1165, 540), (1134, 540), (1072, 603), (1072, 678), (1086, 678), (1086, 717), (1010, 717), (1010, 678), (1023, 678), (1023, 606), (958, 540), (928, 540)]),
        ("r", [(934, 508), (1016, 508), (1016, 533), (999, 533), (1048, 582), (1097, 533), (1079, 533), (1079, 508), (1159, 508), (1159, 534), (1131, 534), (1066, 600), (1066, 685), (1080, 685), (1080, 713), (1016, 713), (1016, 685), (1029, 685), (1029, 608), (962, 534), (934, 534)]),
    ]
    for (color, puntos) in capas {
        let forma = NSBezierPath()
        for (i, p) in puntos.enumerated() {
            let q = NSPoint(x: 512 + (p.0 - 960.5) * 1.5, y: 512 - (p.1 - 694) * 1.5)
            if i == 0 { forma.move(to: q) } else { forma.line(to: q) }
        }
        forma.close()
        (color == "b" ? NSColor.white : NSColor.black).setFill()
        forma.fill()
    }

    NSGraphicsContext.restoreGraphicsState()
    return mapa.representation(using: .png, properties: [:])
}

// "--icono carpeta.iconset": escribe los tamanos que pide iconutil y sale. Lo usa actualizar.sh.
if CommandLine.arguments.count == 3 && CommandLine.arguments[1] == "--icono" {
    let carpeta = URL(fileURLWithPath: CommandLine.arguments[2])
    try? FileManager.default.createDirectory(at: carpeta, withIntermediateDirectories: true)
    for base in [16, 32, 128, 256, 512] {
        for veces in [1, 2] {
            let nombre = "icon_\(base)x\(base)" + (veces == 2 ? "@2x" : "") + ".png"
            try? dibujarIcono(base * veces)?.write(to: carpeta.appendingPathComponent(nombre))
        }
    }
    exit(0)
}

let app = NSApplication.shared
let delegado = Lanzador()
app.delegate = delegado
app.setActivationPolicy(.regular)
app.run()
