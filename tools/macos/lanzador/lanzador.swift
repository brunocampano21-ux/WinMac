// Personal launcher window for running a title with WinMac on a 16 GB Apple Silicon Mac.
// It only writes a zsh script that calls the functions in ~/winmac-funciones.zsh; it holds no game files or paths.
// Build: swiftc tools/macos/lanzador/lanzador.swift -o <app>/Contents/MacOS/lanzador
// SPDX-License-Identifier: GPL-3.0-or-later
import AppKit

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
        vari("Calidad", "WINMAC_UPSCALER_MODE=quality"), vari("Minima (borroso)", "WINMAC_RENDER_SCALE=0.4")], porPerfil: [1, 1, 1]),
    Ajuste(nombre: "Nitidez", opciones: [
        vari("0.2", "WINMAC_METALFX_SHARPNESS=0.2"), vari("0.4", "WINMAC_METALFX_SHARPNESS=0.4"),
        vari("0.6", "WINMAC_METALFX_SHARPNESS=0.6"), vari("0.8", "WINMAC_METALFX_SHARPNESS=0.8")], porPerfil: [1, 1, 1]),
    Ajuste(nombre: "V-Sync", opciones: [vari("Si", "WINMAC_METAL_DISPLAY_SYNC=1"), vari("No", "WINMAC_METAL_DISPLAY_SYNC=0")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Gente y trafico", opciones: [
        vari("Muy poca", "WINMAC_CROWD_DENSITY=0.1 WINMAC_TRAFFIC_DENSITY=0.1"),
        vari("Media", "WINMAC_CROWD_DENSITY=0.5 WINMAC_TRAFFIC_DENSITY=0.5"),
        vari("Toda", "WINMAC_CROWD_DENSITY=1 WINMAC_TRAFFIC_DENSITY=1")], porPerfil: [0, 0, 1]),
    Ajuste(nombre: "Distancia de dibujado", opciones: [
        vari("Corta", "WINMAC_DRAW_SCALE=0.5"), vari("Normal", "WINMAC_DRAW_SCALE=0.7"),
        vari("Completa", "WINMAC_DRAW_SCALE=1")], porPerfil: [0, 1, 2]),
    Ajuste(nombre: "Luz de relleno", opciones: [
        vari("Sin brillos", "WINMAC_AMBIENT_FLOOR=0.10 WINMAC_AMBIENT_MIX=0.2,1.2,0.2,1.5"),
        vari("La de WinMac", "")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Limite de FPS", opciones: [
        vari("No tocar", ""), ini("30", "frame_rate", "30"), ini("40", "frame_rate", "40"),
        ini("60", "frame_rate", "60")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Frame generation", opciones: [
        vari("No tocar", ""), ini("Si", "frame_generation", "on"), ini("No", "frame_generation", "off")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Modo accion (prueba)", opciones: [
        vari("No", ""), vari("Si", "WINMAC_DEPTH_TWIN_POOL=1 WINMAC_METAL_EVICT_IDLE_WRAPS=1 WINMAC_UPLOAD_ASSIST=1 WINMAC_METALFX_FG_HITCH_SKIP=1")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Lectura del mando", opciones: [
        vari("Normal", ""), vari("Directa (prueba)", "WINMAC_XINPUT_ASYNC=0")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Audio sin girar (prueba)", opciones: [
        vari("No", ""), vari("Si", "WINMAC_AUDIO_SLEEP0_NAP=1 WINMAC_AUDIO_DIAG=1")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Ahorro de memoria", opciones: [
        vari("No", ""), vari("Si", "WINMAC_STREAM_BUDGET=3000")], porPerfil: [1, 1, 1]),
    Ajuste(nombre: "Anti-congelones", opciones: [
        vari("No", ""), vari("Si", "WINMAC_METAL4_CMD=0")], porPerfil: [1, 1, 1]),
    Ajuste(nombre: "Fisica (rio)", opciones: [
        vari("Como ahora", ""), vari("La del juego", "WINMAC_TIME_STEP_MAX=")], porPerfil: [0, 0, 0]),
    Ajuste(nombre: "Estabilidad M4", opciones: [
        vari("No", ""), vari("Si", "WINMAC_NATIVE_ATOMICS=0 WINMAC_MTL4_ALIAS_VISIBILITY=0")], porPerfil: [1, 1, 1]),
    Ajuste(nombre: "Antiparpadeo lejano", opciones: [
        vari("Si", ""), vari("No (mas fps)", "WINMAC_WAIT_FOR_CULL=0")], porPerfil: [0, 0, 0]),
]

func reesc(_ n: String, _ valor: String, _ extra: String = "") -> Opcion {
    Opcion(nombre: n, campos: "", env: extra, ini: "s/^upscaler = .*/upscaler = \(valor)/")
}

let experto: [Ajuste] = [
    Ajuste(nombre: "Suavizado / reescalado", opciones: [
        reesc("MetalFX temporal", "temporal"), reesc("MetalFX espacial", "spatial"),
        reesc("Bilineal (sin suavizar)", "bilinear"), reesc("El del juego", "default", "WINMAC_UPSCALER=own")],
        porPerfil: [0, 0, 0]),
    tres("Afilado del juego", "sharpen_intensity=0", "sharpen_intensity=0.5", [2, 2, 2]),
    tres("Texturas de personas", "ped_max_texture_quality=0", "ped_max_texture_quality=1", [2, 2, 2]),
    dos("Texturas de accesorios", "ped_prop_max_texture_quality=1", [1, 1, 1]),
    dos("Texturas de vehiculos", "vehicle_max_texture_quality=0", [1, 1, 1]),
    tres("Ocultar objetos pequenos", "small_cull_threshold=4", "small_cull_threshold=2", [2, 2, 2]),
    dos("Carga de texturas suave", "max_tex_upgrades_per_frame=2", [1, 1, 1]),
    dos("Destellos de luz", "lens_flares_screen_res_div_exponent=3", [1, 1, 1]),
    dos("Danos visibles", "damage_models_enabled=0", [1, 1, 1]),
    dos("Calculo en paralelo GPU", "async_compute_enabled=0", [1, 1, 1]),
]

let graficos: [Ajuste] = [
    dos("Calidad de texturas", "texture_quality=0", [1, 1, 1]),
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
  resumen=$(print -r -- "$resumen" | LC_ALL=C awk '{ f=$0; sub(/.* fps=/,"",f); g=$0; sub(/.* gpu_ms=/,"",g); if (!(f+0 > 40 && g+0 < 20 && /gpu_ms=/)) print }')
  n=$(print -r -- "$resumen" | wc -l | tr -d ' ')
  fps=$(print -r -- "$resumen" | grep -o ' fps=[0-9.]*' | cut -d= -f2 | LC_ALL=C sort -n | LC_ALL=C awk '{a[NR]=$1} END { if (NR) printf "%.1f,%.1f", a[int((NR+1)/2)], a[int(NR/10)+1]; else printf "," }')
  errores=$(print -r -- "$resumen" | grep -c -v 'gpu_errors=0')
  calor=$(LC_ALL=C awk '{s+=$1; k++} END { if (k) printf "%.1f", s/k }' $TERMICO)
  hizo=$(osascript -e 'choose from list {"Paseo", "Coche o avion", "Tiroteos", "Un poco de todo"} with title "Mi Lanzador" with prompt "Que has hecho en esta partida? Para marcar varias, usa Command." with multiple selections allowed' 2>/dev/null)
  [[ -z $hizo || $hizo == false ]] && hizo="sin decir"
  [[ -f ~/mi-historial.csv ]] || echo "fecha,minutos,fps,fps_bajos,errores,calor,hizo,ajustes" > ~/mi-historial.csv
  echo "$(date '+%d/%m %H:%M'),$((n * 5 / 60)),$fps,$errores,$calor,${hizo//, /+},$ETIQUETA" >> ~/mi-historial.csv
  echo "Partida apuntada en el historial."
fi
rm -f $TERMICO
"""#

// Resume el registro de la ultima partida en unas lineas y las copia al portapapeles.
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
with open(path, errors="replace") as log:
    for line in log:
        lines += 1
        line = ansi.sub("", line.rstrip("\n"))
        if "metal frame summary" in line:
            frames.append({k: num(line, k) for k in ("fps", "frame_ms", "gpu_ms", "upload_ms", "gpu_errors", "hitches", "skipped", "worst_ms", "unmap_wait_ms")})
            continue
        if m := re.search(r"thermal pressure level (\d)", line):
            thermal[m.group(1)] += 1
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
            text = re.sub(r"^\S+Z\s+(ERROR|WARN)\s+", "", line).replace(home, "~")
            text = re.sub(r"0x[0-9a-f]+|\d+", "N", text)[:150]
            (errors if bad else warns)[text] += 1
quietas = [r for r in frames if r["gpu_ms"] < 20 and r["fps"] > 40]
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
for title, found, n in (("errores", errors, 5), ("avisos", warns, 5)):
    if found:
        out.append("%s mas repetidos:" % title)
        out += ["  %dx %s" % (c, t) for t, c in found.most_common(n)]
text = "\n".join(out)
print(text)
try:
    subprocess.run(["pbcopy"], input=text.encode(), check=True)
    print("\nYa esta copiado: pegalo en el chat.")
except OSError:
    pass
PY
"""#

final class Lanzador: NSObject, NSApplicationDelegate {
    var ventana: NSWindow!
    let perfil = NSPopUpButton()
    var menus: [NSPopUpButton] = []
    let todos: [Ajuste] = video + graficos + avanzado + experto
    let arm = NSButton(checkboxWithTitle: "Modo ARM64 (experimental)", target: nil, action: nil)
    let jugo = NSButton(checkboxWithTitle: "Exprimir mi M4 (prueba)", target: nil, action: nil)
    let memoria = UserDefaults.standard

    func applicationDidFinishLaunching(_ n: Notification) {
        perfil.addItems(withTitles: ["Rendimiento", "Equilibrado", "Fabrica", "Personalizado", "Maximo rendimiento"])
        perfil.target = self
        perfil.action = #selector(aplicarPerfil)
        for a in todos {
            let m = NSPopUpButton()
            m.addItems(withTitles: a.opciones.map { $0.nombre })
            let guardado = memoria.object(forKey: "v2." + a.nombre) as? Int ?? a.porPerfil[0]
            m.selectItem(at: max(0, min(guardado, a.opciones.count - 1)))
            m.target = self
            m.action = #selector(cambioManual)
            menus.append(m)
        }
        perfil.selectItem(at: memoria.object(forKey: "v2.perfil") as? Int ?? 0)
        arm.state = memoria.bool(forKey: "arm") ? .on : .off
        jugo.state = memoria.bool(forKey: "jugo") ? .on : .off

        let a = video.count
        let b = a + graficos.count
        let cuerpo = NSStackView(views: [
            columna("VIDEO", 0, a), columna("GRAFICOS", a, b), columna("AVANZADO", b, b + avanzado.count), columna("EXPERTO (sin probar)", b + avanzado.count, todos.count),
        ])
        cuerpo.alignment = .top
        cuerpo.spacing = 20
        let jugar = NSButton(title: "Jugar", target: self, action: #selector(empezar))
        jugar.keyEquivalent = "\r"
        let cerrar = NSButton(title: "Cerrar juego", target: self, action: #selector(parar))
        let historial = NSButton(title: "Historial", target: self, action: #selector(verHistorial))
        let resumen = NSButton(title: "Informe", target: self, action: #selector(verInforme))
        let botones = NSStackView(views: [jugo, arm, historial, resumen, cerrar, jugar])
        botones.spacing = 16
        let arriba = NSStackView(views: [NSTextField(labelWithString: "Perfil"), perfil])
        let nota = NSTextField(labelWithString: "Desenfoques: fn + F10 en el juego. Los cambios se aplican al pulsar Jugar.")
        nota.textColor = .secondaryLabelColor
        let todo = NSStackView(views: [arriba, cuerpo, botones, nota])
        todo.orientation = .vertical
        todo.alignment = .leading
        todo.spacing = 16
        todo.edgeInsets = NSEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)

        ventana = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 500),
                           styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        ventana.title = "Mi Lanzador"
        ventana.contentView = todo
        ventana.setContentSize(todo.fittingSize)
        ventana.center()
        ventana.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func columna(_ titulo: String, _ desde: Int, _ hasta: Int) -> NSStackView {
        var filas: [[NSView]] = []
        for i in desde..<hasta {
            let etiqueta = NSTextField(labelWithString: todos[i].nombre)
            filas.append([etiqueta, menus[i]])
        }
        let rejilla = NSGridView(views: filas)
        rejilla.rowSpacing = 4
        rejilla.setContentHuggingPriority(.required, for: .vertical)
        let cabecera = NSTextField(labelWithString: titulo)
        cabecera.font = NSFont.boldSystemFont(ofSize: 13)
        let pila = NSStackView(views: [cabecera, rejilla])
        pila.orientation = .vertical
        pila.alignment = .leading
        return pila
    }

    @objc func aplicarPerfil() {
        let p = perfil.indexOfSelectedItem
        if p == 3 { return }
        let maximo = p == 4
        for (i, a) in todos.enumerated() {
            var indice = a.porPerfil[maximo ? 0 : p]
            if maximo {
                switch a.nombre {
                case "Resolucion interna": indice = 3       // Minima
                case "Nitidez": indice = 2                  // 0.6, para compensar el borroso
                case "Calidad de texturas", "Calidad de sombras", "Sombras suaves", "Calidad de decals",
                     "Dispersion en la piel", "Calidad de pelaje", "Nitidez de texturas": indice = 0
                case "Frame generation": indice = 1         // Si
                case "Antiparpadeo lejano": indice = 1      // No
                default: break
                }
            }
            menus[i].selectItem(at: indice)
        }
        jugo.state = maximo ? .on : .off
    }

    @objc func cambioManual() { perfil.selectItem(at: 3) }

    @objc func empezar() {
        var campos: [String] = []
        var cambios: [String] = []
        var env: [String] = ["WINMAC_STREAM_BUDGET=3500", "WINMAC_METAL_GOVERNOR=1", "WINMAC_PROMPTS=playstation", "WINMAC_FRAME_RATE=30"]
        for (i, a) in todos.enumerated() {
            let o = a.opciones[menus[i].indexOfSelectedItem]
            if !o.campos.isEmpty { campos.append(o.campos) }
            if !o.env.isEmpty { env.append(o.env) }
            if !o.ini.isEmpty { cambios.append("-e '" + o.ini + ";'") }
            memoria.set(menus[i].indexOfSelectedItem, forKey: "v2." + a.nombre)
        }
        memoria.set(perfil.indexOfSelectedItem, forKey: "v2.perfil")
        memoria.set(arm.state == .on, forKey: "arm")
        if !campos.isEmpty { env.append("WINMAC_TITLE_SET=" + campos.joined(separator: ",")) }
        memoria.set(jugo.state == .on, forKey: "jugo")
        // Van al final para ganar a los demas ajustes, y tambien a la precarga.
        var modo = arm.state == .on ? "WINMAC_WINE_ARM64=1" : ""
        if jugo.state == .on {
            modo += " WINMAC_SUBRENDER_WORKERS=5 WINMAC_NATIVE_F16=1 WINMAC_WAIT_FOR_CULL=0"
        }
        let ajustes = env.joined(separator: " ")
        var menuF10 = ""
        if !cambios.isEmpty {
            menuF10 = "find ~/Library/Application\\ Support/WinMac/Saves -name settings.ini -exec perl -pi "
                + cambios.joined(separator: " ") + " {} +"
        }
        var etiqueta = "perfil=\(perfil.titleOfSelectedItem ?? "?")"
        let anotados = ["Resolucion interna": "res", "Modo accion (prueba)": "accion", "Anti-congelones": "anticongelones",
                        "Ahorro de memoria": "ahorro", "Gente y trafico": "gente"]
        for (i, a) in todos.enumerated() {
            if let corto = anotados[a.nombre] { etiqueta += " \(corto)=\(a.opciones[menus[i].indexOfSelectedItem].nombre)" }
        }
        if arm.state == .on { etiqueta += " arm64" }
        if jugo.state == .on { etiqueta += " exprimir" }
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
        plow calentar WINMAC_PREWARM=recent \(modo)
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

let app = NSApplication.shared
let delegado = Lanzador()
app.delegate = delegado
app.setActivationPolicy(.regular)
app.run()
