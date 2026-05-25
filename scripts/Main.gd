extends Control

var font: FontFile
var estrellas = []
var planetas = []
var pulse_timer = 0.0
var dificultad = "facil"
var num_jugadores = 2
var mostrar_reglas = false
var mostrar_creditos = false
var sonido_activo = true
var btn_facil_ref: Button
var btn_dificil_ref: Button
var btn_1j_ref: Button
var btn_2j_ref: Button
var nickname1 = ""
var nickname2 = ""
var todos_los_botones = []

const COLORES_ESTRELLAS = [Color.WHITE, Color("#00d4ff"), Color("#ffe066"), Color("#ff00aa")]

func _ready():
    font = load("res://assets/fonts/PressStart2P-Regular.ttf")
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var vp = get_viewport().get_visible_rect().size

    for i in range(80):
        estrellas.append({
            "x": randf_range(0, vp.x),
            "y": randf_range(0, vp.y),
            "size": randf_range(1, 3),
            "speed": randf_range(0.2, 1.0),
            "color": COLORES_ESTRELLAS[randi() % COLORES_ESTRELLAS.size()],
            "pulse": randf_range(0, TAU)
        })

    planetas.append({"x": 80, "y": 120, "r": 45, "color": Color("#3a6bc8"), "anillo": true})
    planetas.append({"x": vp.x - 90, "y": 180, "r": 30, "color": Color("#a855f7"), "anillo": false})
    planetas.append({"x": vp.x - 60, "y": vp.y - 100, "r": 20, "color": Color("#ff6b35"), "anillo": false})
    planetas.append({"x": 60, "y": vp.y - 80, "r": 25, "color": Color("#00d4aa"), "anillo": false})

    _crear_ui()
    Sonido.play_musica_menu()
    queue_redraw()

func _crear_ui():
    var vp = get_viewport().get_visible_rect().size
    var cx = vp.x / 2.0
    var panel_x = cx - 240.0
    var panel_y = 260.0

    # ── Fila 1: Número de jugadores ──
    # Los botones van en y=310 (panel_y + 50)
    btn_1j_ref = Button.new()
    btn_1j_ref.text = "1 JUGADOR"
    btn_1j_ref.position = Vector2(panel_x + 10, panel_y + 50)
    btn_1j_ref.size = Vector2(210, 40)
    btn_1j_ref.add_theme_font_override("font", font)
    btn_1j_ref.add_theme_font_size_override("font_size", 8)
    btn_1j_ref.add_theme_color_override("font_color", Color("#e0e0e0"))
    btn_1j_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#00d4ff")))
    btn_1j_ref.add_theme_stylebox_override("hover", _make_stylebox(Color("#00d4ff", 0.2), Color("#00d4ff")))
    btn_1j_ref.pressed.connect(func(): _seleccionar_jugadores(1))
    add_child(btn_1j_ref)
    todos_los_botones.append(btn_1j_ref)

    btn_2j_ref = Button.new()
    btn_2j_ref.text = "2 JUGADORES"
    btn_2j_ref.position = Vector2(panel_x + 240, panel_y + 50)
    btn_2j_ref.size = Vector2(210, 40)
    btn_2j_ref.add_theme_font_override("font", font)
    btn_2j_ref.add_theme_font_size_override("font_size", 8)
    btn_2j_ref.add_theme_color_override("font_color", Color("#e0e0e0"))
    btn_2j_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#00d4ff", 0.3), Color("#00d4ff")))
    btn_2j_ref.add_theme_stylebox_override("hover", _make_stylebox(Color("#00d4ff", 0.4), Color("#00d4ff")))
    btn_2j_ref.pressed.connect(func(): _seleccionar_jugadores(2))
    add_child(btn_2j_ref)
    todos_los_botones.append(btn_2j_ref)

    # ── Fila 2: Nicknames ──
    var lbl1 = Label.new()
    lbl1.text = "J1:"
    lbl1.add_theme_font_override("font", font)
    lbl1.add_theme_font_size_override("font_size", 8)
    lbl1.add_theme_color_override("font_color", Color("#e94560"))
    lbl1.position = Vector2(panel_x + 10, panel_y + 118)
    add_child(lbl1)
    todos_los_botones.append(lbl1)

    var input1 = LineEdit.new()
    input1.placeholder_text = "Nombre J1..."
    input1.position = Vector2(panel_x + 42, panel_y + 113)
    input1.size = Vector2(178, 36)
    input1.add_theme_font_override("font", font)
    input1.add_theme_font_size_override("font_size", 8)
    input1.max_length = 10
    input1.text_changed.connect(func(t): nickname1 = t)
    add_child(input1)
    todos_los_botones.append(input1)

    var lbl2 = Label.new()
    lbl2.text = "J2:"
    lbl2.add_theme_font_override("font", font)
    lbl2.add_theme_font_size_override("font_size", 8)
    lbl2.add_theme_color_override("font_color", Color("#f5a623"))
    lbl2.position = Vector2(panel_x + 240, panel_y + 118)
    add_child(lbl2)
    todos_los_botones.append(lbl2)

    var input2 = LineEdit.new()
    input2.placeholder_text = "Nombre J2..."
    input2.position = Vector2(panel_x + 272, panel_y + 113)
    input2.size = Vector2(178, 36)
    input2.add_theme_font_override("font", font)
    input2.add_theme_font_size_override("font_size", 8)
    input2.max_length = 10
    input2.text_changed.connect(func(t): nickname2 = t)
    add_child(input2)
    todos_los_botones.append(input2)

    # ── Fila 3: Dificultad ──
    btn_facil_ref = Button.new()
    btn_facil_ref.text = "FACIL"
    btn_facil_ref.position = Vector2(panel_x + 10, panel_y + 178)
    btn_facil_ref.size = Vector2(210, 40)
    btn_facil_ref.add_theme_font_override("font", font)
    btn_facil_ref.add_theme_font_size_override("font_size", 8)
    btn_facil_ref.add_theme_color_override("font_color", Color("#e0e0e0"))
    btn_facil_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#00d4aa", 0.3), Color("#00d4aa")))
    btn_facil_ref.add_theme_stylebox_override("hover", _make_stylebox(Color("#00d4aa", 0.5), Color("#00d4aa")))
    btn_facil_ref.pressed.connect(func(): _seleccionar_dificultad("facil"))
    add_child(btn_facil_ref)
    todos_los_botones.append(btn_facil_ref)

    btn_dificil_ref = Button.new()
    btn_dificil_ref.text = "DIFICIL"
    btn_dificil_ref.position = Vector2(panel_x + 240, panel_y + 178)
    btn_dificil_ref.size = Vector2(210, 40)
    btn_dificil_ref.add_theme_font_override("font", font)
    btn_dificil_ref.add_theme_font_size_override("font_size", 8)
    btn_dificil_ref.add_theme_color_override("font_color", Color("#e0e0e0"))
    btn_dificil_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#e94560")))
    btn_dificil_ref.add_theme_stylebox_override("hover", _make_stylebox(Color("#e94560", 0.2), Color("#e94560")))
    btn_dificil_ref.pressed.connect(func(): _seleccionar_dificultad("dificil"))
    add_child(btn_dificil_ref)
    todos_los_botones.append(btn_dificil_ref)

    # ── Botón JUGAR ──
    var btn_jugar = Button.new()
    btn_jugar.text = ">> JUGAR <<"
    btn_jugar.position = Vector2(cx - 150, panel_y + 245)
    btn_jugar.size = Vector2(300, 55)
    btn_jugar.add_theme_font_override("font", font)
    btn_jugar.add_theme_font_size_override("font_size", 12)
    btn_jugar.add_theme_color_override("font_color", Color("#0d0d0d"))
    btn_jugar.add_theme_stylebox_override("normal", _make_stylebox(Color("#e94560"), Color("#e94560")))
    btn_jugar.add_theme_stylebox_override("hover", _make_stylebox(Color("#ff6b8a"), Color("#ff6b8a")))
    btn_jugar.pressed.connect(_iniciar_juego)
    add_child(btn_jugar)
    todos_los_botones.append(btn_jugar)

    # ── Botones secundarios ──
    var btn_reglas = Button.new()
    btn_reglas.text = "REGLAS"
    btn_reglas.position = Vector2(cx - 220, panel_y + 325)
    btn_reglas.size = Vector2(130, 40)
    btn_reglas.add_theme_font_override("font", font)
    btn_reglas.add_theme_font_size_override("font_size", 8)
    btn_reglas.add_theme_color_override("font_color", Color("#ffe066"))
    btn_reglas.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#ffe066")))
    btn_reglas.add_theme_stylebox_override("hover", _make_stylebox(Color("#ffe066", 0.2), Color("#ffe066")))
    btn_reglas.pressed.connect(func():
        mostrar_reglas = true
        mostrar_creditos = false
        for c in todos_los_botones:
            c.visible = false
        queue_redraw())
    add_child(btn_reglas)
    todos_los_botones.append(btn_reglas)

    var btn_top = Button.new()
    btn_top.text = "TOP 10"
    btn_top.position = Vector2(cx - 65, panel_y + 325)
    btn_top.size = Vector2(130, 40)
    btn_top.add_theme_font_override("font", font)
    btn_top.add_theme_font_size_override("font_size", 8)
    btn_top.add_theme_color_override("font_color", Color("#f5a623"))
    btn_top.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#f5a623")))
    btn_top.add_theme_stylebox_override("hover", _make_stylebox(Color("#f5a623", 0.2), Color("#f5a623")))
    btn_top.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/Scores.tscn"))
    add_child(btn_top)
    todos_los_botones.append(btn_top)

    var btn_creditos = Button.new()
    btn_creditos.text = "CREDITOS"
    btn_creditos.position = Vector2(cx + 90, panel_y + 325)
    btn_creditos.size = Vector2(130, 40)
    btn_creditos.add_theme_font_override("font", font)
    btn_creditos.add_theme_font_size_override("font_size", 8)
    btn_creditos.add_theme_color_override("font_color", Color("#a855f7"))
    btn_creditos.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#a855f7")))
    btn_creditos.add_theme_stylebox_override("hover", _make_stylebox(Color("#a855f7", 0.2), Color("#a855f7")))
    btn_creditos.pressed.connect(func():
        mostrar_creditos = true
        mostrar_reglas = false
        for c in todos_los_botones:
            c.visible = false
        queue_redraw())
    add_child(btn_creditos)
    todos_los_botones.append(btn_creditos)

    # ── Botón sonido ──
    var btn_sonido = Button.new()
    btn_sonido.text = "SFX ON"
    btn_sonido.position = Vector2(vp.x - 110, vp.y - 50)
    btn_sonido.size = Vector2(100, 34)
    btn_sonido.add_theme_font_override("font", font)
    btn_sonido.add_theme_font_size_override("font_size", 7)
    btn_sonido.add_theme_color_override("font_color", Color("#00d4aa"))
    btn_sonido.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#00d4aa")))
    btn_sonido.pressed.connect(func(): _toggle_sonido(btn_sonido))
    add_child(btn_sonido)
    todos_los_botones.append(btn_sonido)

func _seleccionar_jugadores(n: int):
    num_jugadores = n
    if n == 1:
        btn_1j_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#00d4ff", 0.4), Color("#00d4ff")))
        btn_2j_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#00d4ff")))
    else:
        btn_2j_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#00d4ff", 0.4), Color("#00d4ff")))
        btn_1j_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#00d4ff")))

func _seleccionar_dificultad(d: String):
    dificultad = d
    if d == "facil":
        btn_facil_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#00d4aa", 0.5), Color("#00d4aa")))
        btn_dificil_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#e94560")))
    else:
        btn_dificil_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#e94560", 0.4), Color("#e94560")))
        btn_facil_ref.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#00d4aa")))

func _toggle_sonido(btn: Button):
    sonido_activo = !sonido_activo
    Sonido.toggle_sonido(sonido_activo)
    btn.text = "SFX ON" if sonido_activo else "SFX OFF"
    var c = Color("#00d4aa") if sonido_activo else Color("#e94560")
    btn.add_theme_color_override("font_color", c)
    btn.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), c))

func _make_stylebox(bg: Color, border: Color) -> StyleBoxFlat:
    var sb = StyleBoxFlat.new()
    sb.bg_color = bg
    sb.border_color = border
    sb.border_width_left = 2
    sb.border_width_right = 2
    sb.border_width_top = 2
    sb.border_width_bottom = 2
    sb.corner_radius_top_left = 6
    sb.corner_radius_top_right = 6
    sb.corner_radius_bottom_left = 6
    sb.corner_radius_bottom_right = 6
    return sb

func _iniciar_juego():
    if nickname1.strip_edges() == "":
        nickname1 = "Jugador 1"
    if nickname2.strip_edges() == "":
        nickname2 = "Jugador 2"
    Puntajes.nickname1 = nickname1
    Puntajes.nickname2 = nickname2 if num_jugadores == 2 else "CPU"
    Puntajes.dificultad = dificultad
    Puntajes.num_jugadores = num_jugadores
    get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _process(delta):
    pulse_timer += delta
    for e in estrellas:
        e["pulse"] += e["speed"] * delta
    queue_redraw()

func _input(event):
    if event is InputEventMouseButton and event.pressed:
        if mostrar_reglas or mostrar_creditos:
            mostrar_reglas = false
            mostrar_creditos = false
            for c in todos_los_botones:
                c.visible = true
            queue_redraw()

func _draw():
    var vp = get_viewport().get_visible_rect().size
    var cx = vp.x / 2.0
    var panel_x = cx - 240.0
    var panel_y = 260.0
    var panel_w = 480.0
    var panel_h = 390.0

    # Fondo espacial
    draw_rect(Rect2(0, 0, vp.x, vp.y), Color("#050a14"))
    draw_rect(Rect2(0, 0, vp.x, vp.y / 2), Color("#0d1a3a", 0.5))

    # Estrellas
    for e in estrellas:
        var alpha = 0.4 + abs(sin(e["pulse"])) * 0.6
        draw_circle(Vector2(e["x"], e["y"]), e["size"], Color(e["color"], alpha))

    # Planetas
    for p in planetas:
        draw_circle(Vector2(p["x"], p["y"]), p["r"], p["color"])
        draw_circle(Vector2(p["x"] - p["r"] * 0.3, p["y"] - p["r"] * 0.3),
            p["r"] * 0.35, Color(1, 1, 1, 0.1))
        if p["anillo"]:
            draw_arc(Vector2(p["x"], p["y"]), p["r"] + 15, -0.5, PI + 0.5, 32,
                Color(p["color"], 0.5), 4.0)

    # Suelo pixel art
    var ground_y = vp.y * 0.88
    draw_rect(Rect2(0, ground_y, vp.x, 12), Color("#5a9e3a"))
    for px in range(0, int(vp.x), 8):
        if int(px / 8) % 2 == 0:
            draw_rect(Rect2(px, ground_y - 5, 4, 5), Color("#6abf40"))
    draw_rect(Rect2(0, ground_y + 12, vp.x, 14), Color("#3d7a28"))
    draw_rect(Rect2(0, ground_y + 26, vp.x, vp.y), Color("#2a1a0e"))

    # Título
    var pulse = abs(sin(pulse_timer * 2.0))
    draw_string(font, Vector2(cx - 155, 110),
        "4 EN RAYA", HORIZONTAL_ALIGNMENT_LEFT, -1, 28,
        Color("#00d4ff", 0.8 + pulse * 0.2))
    draw_string(font, Vector2(cx - 125, 155),
        "DYNAMIC SHIFT", HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
        Color("#e94560", 0.7 + pulse * 0.3))
    draw_string(font, Vector2(cx - 80, 200),
        "CONNECT FOUR", HORIZONTAL_ALIGNMENT_LEFT, -1, 10,
        Color("#e0e0e0", 0.3))

    # Panel central
    draw_rect(Rect2(panel_x + 5, panel_y + 5, panel_w, panel_h), Color(0, 0, 0, 0.4))
    draw_rect(Rect2(panel_x, panel_y, panel_w, panel_h), Color("#0d1a3a", 0.88))
    draw_rect(Rect2(panel_x, panel_y, panel_w, panel_h), Color("#00d4ff"), false, 2.0)
    draw_rect(Rect2(panel_x - 3, panel_y - 3, panel_w + 6, panel_h + 6),
        Color("#00d4ff", 0.2), false, 1.0)

    if font:
        # Encabezado: Jugadores
        draw_rect(Rect2(panel_x, panel_y, panel_w, 44), Color("#00d4ff", 0.12))
        draw_string(font, Vector2(panel_x + 14, panel_y + 16),
            "JUGADORES:", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#00d4ff"))

        # Encabezado: Nicknames
        draw_rect(Rect2(panel_x, panel_y + 100, panel_w, 44), Color("#ffffff", 0.05))
        draw_string(font, Vector2(panel_x + 14, panel_y + 116),
            "NICKNAMES:", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e0e0e0", 0.7))

        # Encabezado: Dificultad
        draw_rect(Rect2(panel_x, panel_y + 160, panel_w, 44), Color("#ffffff", 0.05))
        draw_string(font, Vector2(panel_x + 14, panel_y + 176),
            "DIFICULTAD:", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e0e0e0", 0.7))

    # Paneles de reglas y créditos
    if mostrar_reglas:
        _draw_panel_reglas(vp)
    if mostrar_creditos:
        _draw_panel_creditos(vp)

func _draw_panel_reglas(vp: Vector2):
    draw_rect(Rect2(0, 0, vp.x, vp.y), Color(0, 0, 0, 0.85))
    var pw = 580.0
    var ph = 460.0
    var px = (vp.x - pw) / 2.0
    var py = (vp.y - ph) / 2.0
    draw_rect(Rect2(px + 5, py + 5, pw, ph), Color(0, 0, 0, 0.5))
    draw_rect(Rect2(px, py, pw, ph), Color("#0d1a3a", 0.97))
    draw_rect(Rect2(px, py, pw, ph), Color("#ffe066"), false, 2.5)
    if font:
        draw_string(font, Vector2(px + 180, py + 35),
            "REGLAS", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffe066"))
        var reglas = [
            "- Conecta 4 fichas en linea",
            "  (horizontal, vertical o diagonal)",
            "- Turnos alternados entre jugadores",
            "- Cada 6 turnos aparece un DESAFIO",
            "- Resuelve el desafio para ganar",
            "  una ficha especial",
            "- CAMALEON: cambia color en 2 turnos",
            "- EXPLOSIVA: elimina fichas adyacentes",
            "- BLINDADA: no puede ser eliminada",
			"- Gana quien logre 4 en linea primero"
        ]
        for i in range(reglas.size()):
            draw_string(font, Vector2(px + 30, py + 90 + i * 36),
                reglas[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#e0e0e0"))
        draw_string(font, Vector2(px + 160, py + ph - 40),
            "CLIC PARA CERRAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 8,
            Color("#e0e0e0", 0.5))

func _draw_panel_creditos(vp: Vector2):
    draw_rect(Rect2(0, 0, vp.x, vp.y), Color(0, 0, 0, 0.85))
    var pw = 500.0
    var ph = 360.0
    var px = (vp.x - pw) / 2.0
    var py = (vp.y - ph) / 2.0
    draw_rect(Rect2(px + 5, py + 5, pw, ph), Color(0, 0, 0, 0.5))
    draw_rect(Rect2(px, py, pw, ph), Color("#0d1a3a", 0.97))
    draw_rect(Rect2(px, py, pw, ph), Color("#a855f7"), false, 2.5)
    if font:
        draw_string(font, Vector2(px + 160, py + 35),
            "CREDITOS", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#a855f7"))
        draw_string(font, Vector2(px + 80, py + 100),
            "DISENADO POR:", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e0e0e0", 0.6))
        draw_string(font, Vector2(px + 40, py + 140),
            "SILVIA JULIANA ARIZA VERA",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#ffe066"))
        draw_string(font, Vector2(px + 40, py + 175),
            "MONICA ALEJANDRA TORRADO",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#ffe066"))
        draw_string(font, Vector2(px + 40, py + 210),
            "JUAN SEBASTIAN MONTERO",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#ffe066"))
        draw_string(font, Vector2(px + 100, py + 270),
            "DESARROLLADO EN:", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e0e0e0", 0.6))
        draw_string(font, Vector2(px + 160, py + 305),
            "GODOT 4.6", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#00d4ff"))
        draw_string(font, Vector2(px + 130, py + ph - 40),
            "CLIC PARA CERRAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 8,
            Color("#e0e0e0", 0.5))
