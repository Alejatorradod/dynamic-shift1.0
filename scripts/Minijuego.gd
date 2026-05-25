extends Node

signal completado(exitoso: bool)

const TIEMPO_LIMITE = 15.0
const FONT_PATH = "res://assets/fonts/PressStart2P-Regular.ttf"

var font: FontFile
var palabras_correctas = []
var palabras_mezcladas = []
var palabras_seleccionadas = []
var idioma = "ES"
var tiempo_restante = TIEMPO_LIMITE
var activo = false
var success_active = false
var success_timer = 0.0
var shake_active = false
var shake_timer = 0.0
var pulse_timer = 0.0
var nombre_jugador = ""

# Pantalla previa
var mostrando_intro = true
var intro_timer = 3.0

var canvas: Node2D
var botones = []

const COLOR_PANEL = Color("#1a1a2e")
const COLOR_BORDE = Color("#e94560")
const COLOR_BOTON = Color("#16213e")
const COLOR_TEXTO = Color("#e0e0e0")
const COLOR_TIMER_OK = Color("#00d4aa")
const COLOR_TIMER_MAL = Color("#e94560")
const COLOR_EXITO = Color("#f5a623")

func _ready():
    font = load(FONT_PATH)
    canvas = Node2D.new()
    add_child(canvas)
    canvas.draw.connect(_on_canvas_draw)

func iniciar(datos: Dictionary):
    palabras_correctas = datos["palabras"].duplicate()
    idioma = datos["idioma"]
    palabras_mezcladas = datos["palabras"].duplicate()
    palabras_mezcladas.shuffle()
    palabras_seleccionadas = []
    tiempo_restante = TIEMPO_LIMITE
    activo = false
    success_active = false
    shake_active = false
    pulse_timer = 0.0
    mostrando_intro = true
    intro_timer = 3.0

    # Obtener nombre del jugador actual
    nombre_jugador = Puntajes.nickname1 if Puntajes.turno_actual == 1 else Puntajes.nickname2

    canvas.queue_redraw()

func _process(delta):
    pulse_timer += delta

    # Pantalla de intro
    if mostrando_intro:
        intro_timer -= delta
        canvas.queue_redraw()
        if intro_timer <= 0:
            mostrando_intro = false
            activo = true
            _crear_botones()
            canvas.queue_redraw()
        return

    if not activo and not success_active:
        return

    if success_active:
        success_timer -= delta
        canvas.queue_redraw()
        if success_timer <= 0:
            success_active = false
            emit_signal("completado", true)
        return

    tiempo_restante -= delta
    if shake_active:
        shake_timer -= delta
        if shake_timer <= 0:
            shake_active = false
    canvas.queue_redraw()

    if tiempo_restante <= 0:
        activo = false
        for b in botones:
            b.queue_free()
        botones = []
        await get_tree().create_timer(1.0).timeout
        emit_signal("completado", false)

func _crear_botones():
    for b in botones:
        b.queue_free()
    botones = []

    var vp = canvas.get_viewport().get_visible_rect().size
    var total_w = palabras_mezcladas.size() * 100
    var start_x = (vp.x - total_w) / 2.0
    var y_pos = vp.y * 0.62

    for i in range(palabras_mezcladas.size()):
        var btn = Button.new()
        btn.text = palabras_mezcladas[i]
        btn.position = Vector2(start_x + i * 100, y_pos)
        btn.size = Vector2(92, 44)
        btn.add_theme_font_override("font", font)
        btn.add_theme_font_size_override("font_size", 9)
        btn.add_theme_color_override("font_color", COLOR_TEXTO)
        btn.add_theme_color_override("font_hover_color", Color("#ffe066"))
        var sb = StyleBoxFlat.new()
        sb.bg_color = COLOR_BOTON
        sb.border_color = COLOR_BORDE
        sb.border_width_left = 2
        sb.border_width_right = 2
        sb.border_width_top = 2
        sb.border_width_bottom = 2
        sb.corner_radius_top_left = 4
        sb.corner_radius_top_right = 4
        sb.corner_radius_bottom_left = 4
        sb.corner_radius_bottom_right = 4
        btn.add_theme_stylebox_override("normal", sb)
        var idx = i
        btn.pressed.connect(func(): _seleccionar(idx))
        canvas.add_child(btn)
        botones.append(btn)

func _seleccionar(idx: int):
    if not activo:
        return
    var btn = botones[idx]
    if not btn.visible:
        return
    btn.visible = false
    palabras_seleccionadas.append(palabras_mezcladas[idx])
    for i in range(palabras_seleccionadas.size()):
        if palabras_seleccionadas[i] != palabras_correctas[i]:
            shake_active = true
            shake_timer = 0.4
            palabras_seleccionadas.clear()
            for b in botones:
                b.visible = true
            canvas.queue_redraw()
            return
    if palabras_seleccionadas.size() == palabras_correctas.size():
        activo = false
        success_active = true
        success_timer = 1.5
        for b in botones:
            b.visible = false
    canvas.queue_redraw()

func _on_canvas_draw():
    var vp = canvas.get_viewport().get_visible_rect().size

    # Fondo oscuro
    canvas.draw_rect(Rect2(0, 0, vp.x, vp.y), Color(0, 0, 0, 0.88))

    # Pantalla de introducción
    if mostrando_intro:
        _draw_intro(vp)
        return

    # Panel del minijuego
    var panel_w = min(vp.x * 0.85, 640.0)
    var panel_h = vp.y * 0.60
    var panel_x = (vp.x - panel_w) / 2.0
    var panel_y = (vp.y - panel_h) / 2.0

    if shake_active:
        panel_x += sin(shake_timer * 80) * 8

    canvas.draw_rect(Rect2(panel_x + 5, panel_y + 5, panel_w, panel_h), Color(0, 0, 0, 0.5))
    canvas.draw_rect(Rect2(panel_x, panel_y, panel_w, panel_h), COLOR_PANEL)
    canvas.draw_rect(Rect2(panel_x, panel_y, panel_w, panel_h), COLOR_BORDE, false, 3.0)
    canvas.draw_rect(Rect2(panel_x - 4, panel_y - 4, panel_w + 8, panel_h + 8),
        Color(COLOR_BORDE, 0.3), false, 1.5)

    if font:
        # Nombre del jugador arriba
        var color_j = Color("#e94560") if Puntajes.turno_actual == 1 else Color("#f5a623")
        canvas.draw_string(font, Vector2(panel_x + 20, panel_y + 30),
            nombre_jugador.to_upper() + " - TU TURNO",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 8, color_j)

        # Badge idioma
        var badge_color = Color("#3b82f6") if idioma == "EN" else Color("#10b981")
        canvas.draw_rect(Rect2(panel_x + panel_w - 50, panel_y + 12, 36, 20), badge_color)
        canvas.draw_string(font, Vector2(panel_x + panel_w - 46, panel_y + 26),
            idioma, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)

        # Título
        var titulo = "CHALLENGE!" if idioma == "EN" else "DESAFIO!"
        canvas.draw_string(font, Vector2(vp.x / 2 - 70, panel_y + 70),
            titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, COLOR_EXITO)

        # Instrucción
        var instruc = "Order the sentence:" if idioma == "EN" else "Ordena la oracion:"
        canvas.draw_string(font, Vector2(vp.x / 2 - 100, panel_y + 105),
            instruc, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(COLOR_TEXTO, 0.7))

        # Área de respuesta
        var resp_y = panel_y + 150
        canvas.draw_rect(Rect2(panel_x + 20, resp_y - 10, panel_w - 40, 50), Color("#0a0a1a"))
        canvas.draw_rect(Rect2(panel_x + 20, resp_y - 10, panel_w - 40, 50),
            Color(COLOR_BORDE, 0.4), false, 1.5)

        if palabras_seleccionadas.is_empty():
            var hint = "Tap words below..." if idioma == "EN" else "Toca las palabras..."
            canvas.draw_string(font, Vector2(vp.x / 2 - 90, resp_y + 22),
                hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(COLOR_TEXTO, 0.3))
        else:
            canvas.draw_string(font, Vector2(panel_x + 30, resp_y + 22),
                " ".join(palabras_seleccionadas),
                HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#ffe066"))

        # Timer
        var timer_pct = clamp(tiempo_restante / TIEMPO_LIMITE, 0.0, 1.0)
        var timer_color = COLOR_TIMER_OK if timer_pct > 0.4 else COLOR_TIMER_MAL
        var bar_w = panel_w - 40
        canvas.draw_rect(Rect2(panel_x + 20, panel_y + panel_h - 40, bar_w, 14), Color("#0a0a1a"))
        canvas.draw_rect(Rect2(panel_x + 20, panel_y + panel_h - 40, bar_w * timer_pct, 14), timer_color)
        canvas.draw_rect(Rect2(panel_x + 20, panel_y + panel_h - 40, bar_w, 14),
            Color(timer_color, 0.4), false, 1.5)
        canvas.draw_string(font, Vector2(panel_x + 20, panel_y + panel_h - 52),
            str(ceil(tiempo_restante)) + "s",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 8, timer_color)

    # Éxito
    if success_active:
        var pulse = abs(sin(pulse_timer * 6.0))
        canvas.draw_rect(Rect2(0, 0, vp.x, vp.y), Color(0, 0, 0, 0.5))
        if font:
            var win_txt = "CORRECT! +POWER" if idioma == "EN" else "CORRECTO! +PODER"
            canvas.draw_string(font, Vector2(vp.x / 2 - 130, vp.y / 2),
                win_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
                Color(COLOR_EXITO, 0.7 + pulse * 0.3))

func _draw_intro(vp: Vector2):
    var pulse = abs(sin(pulse_timer * 3.0))
    var color_j = Color("#e94560") if Puntajes.turno_actual == 1 else Color("#f5a623")

    # Panel intro
    var pw = 500.0
    var ph = 260.0
    var px = (vp.x - pw) / 2.0
    var py = (vp.y - ph) / 2.0

    canvas.draw_rect(Rect2(px + 5, py + 5, pw, ph), Color(0, 0, 0, 0.5))
    canvas.draw_rect(Rect2(px, py, pw, ph), Color("#0d1a3a", 0.97))
    canvas.draw_rect(Rect2(px, py, pw, ph), color_j, false, 3.0)
    canvas.draw_rect(Rect2(px - 4, py - 4, pw + 8, ph + 8),
        Color(color_j, 0.3), false, 1.5)

    if font:
        # Nombre jugador
        canvas.draw_string(font, Vector2(px + 30, py + 55),
            "!" + nombre_jugador.to_upper() + "!",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 20,
            Color(color_j, 0.8 + pulse * 0.2))

        # Mensaje
        canvas.draw_string(font, Vector2(px + 30, py + 110),
            "ORDENA LA FRASE PARA",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e0e0e0"))
        canvas.draw_string(font, Vector2(px + 30, py + 140),
            "GANAR EL PODER ESPECIAL",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e0e0e0"))

        # Countdown
        var segundos = ceil(intro_timer)
        canvas.draw_string(font, Vector2(vp.x / 2 - 10, py + 200),
            str(int(segundos)),
            HORIZONTAL_ALIGNMENT_LEFT, -1, 24,
            Color(COLOR_EXITO, 0.6 + pulse * 0.4))
