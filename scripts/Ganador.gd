extends Control

var font: FontFile
var confeti = []
var pulse_timer = 0.0
var winner_name = ""
var winner_points = 0

const COLORES_CONFETI = [
    Color("#e94560"), Color("#f5a623"), Color("#00d4aa"),
    Color("#a855f7"), Color("#ff6b35"), Color("#00d4ff"),
    Color("#ffe066"), Color("#ff00aa")
]

func _ready():
    font = load("res://assets/fonts/PressStart2P-Regular.ttf")
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    winner_name = Puntajes.ultimo_ganador
    winner_points = Puntajes.ultimo_puntaje
    var vp = get_viewport().get_visible_rect().size
    for i in range(120):
        confeti.append({
            "x": randf_range(0, vp.x),
            "y": randf_range(-vp.y, 0),
            "w": randf_range(8, 18),
            "h": randf_range(5, 12),
            "speed": randf_range(80, 220),
            "rot": randf_range(0, TAU),
            "rot_speed": randf_range(-3, 3),
            "color": COLORES_CONFETI[randi() % COLORES_CONFETI.size()],
            "wobble": randf_range(0, TAU),
            "wobble_speed": randf_range(1, 4)
        })
    _crear_botones()
    queue_redraw()

func _crear_botones():
    var vp = get_viewport().get_visible_rect().size

    var btn_jugar = Button.new()
    btn_jugar.text = ">> JUGAR DE NUEVO <<"
    btn_jugar.position = Vector2(vp.x / 2 - 200, vp.y * 0.72)
    btn_jugar.size = Vector2(400, 55)
    btn_jugar.add_theme_font_override("font", font)
    btn_jugar.add_theme_font_size_override("font_size", 10)
    btn_jugar.add_theme_color_override("font_color", Color("#0d0d0d"))
    btn_jugar.add_theme_stylebox_override("normal", _make_stylebox(Color("#e94560"), Color("#e94560")))
    btn_jugar.add_theme_stylebox_override("hover", _make_stylebox(Color("#ff6b8a"), Color("#ff6b8a")))
    btn_jugar.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/Menu.tscn"))
    add_child(btn_jugar)

    var btn_scores = Button.new()
    btn_scores.text = "TOP 10"
    btn_scores.position = Vector2(vp.x / 2 - 100, vp.y * 0.72 + 70)
    btn_scores.size = Vector2(200, 50)
    btn_scores.add_theme_font_override("font", font)
    btn_scores.add_theme_font_size_override("font_size", 10)
    btn_scores.add_theme_color_override("font_color", Color("#f5a623"))
    btn_scores.add_theme_stylebox_override("normal", _make_stylebox(Color("#1a1a2e"), Color("#f5a623")))
    btn_scores.add_theme_stylebox_override("hover", _make_stylebox(Color("#f5a623", 0.2), Color("#f5a623")))
    btn_scores.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/Scores.tscn"))
    add_child(btn_scores)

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

func _process(delta):
    pulse_timer += delta
    var vp = get_viewport().get_visible_rect().size
    for c in confeti:
        c["y"] += c["speed"] * delta
        c["rot"] += c["rot_speed"] * delta
        c["wobble"] += c["wobble_speed"] * delta
        c["x"] += sin(c["wobble"]) * 1.5
        if c["y"] > vp.y + 20:
            c["y"] = randf_range(-50, -10)
            c["x"] = randf_range(0, vp.x)
    queue_redraw()

func _draw():
    var vp = get_viewport().get_visible_rect().size

    draw_rect(Rect2(0, 0, vp.x, vp.y), Color("#0d0d0d"))

    for c in confeti:
        var transform = Transform2D(c["rot"], Vector2(c["x"], c["y"]))
        draw_set_transform_matrix(transform)
        draw_rect(Rect2(-c["w"]/2, -c["h"]/2, c["w"], c["h"]), c["color"])
    draw_set_transform_matrix(Transform2D.IDENTITY)

    var panel_w = 500.0
    var panel_h = 300.0
    var panel_x = (vp.x - panel_w) / 2.0
    var panel_y = vp.y * 0.15

    draw_rect(Rect2(panel_x + 6, panel_y + 6, panel_w, panel_h), Color(0, 0, 0, 0.5))
    draw_rect(Rect2(panel_x, panel_y, panel_w, panel_h), Color("#1a1a2e", 0.95))
    draw_rect(Rect2(panel_x, panel_y, panel_w, panel_h), Color("#e94560"), false, 3.0)
    draw_rect(Rect2(panel_x - 4, panel_y - 4, panel_w + 8, panel_h + 8),
        Color("#e94560", 0.3), false, 1.5)

    if font:
        var trophy_pulse = abs(sin(pulse_timer * 2.0)) * 10
        draw_string(font, Vector2(vp.x / 2 - 20, panel_y + 55 - trophy_pulse),
            "*", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color("#ffe066"))

        var pulse = abs(sin(pulse_timer * 3.0))
        draw_string(font, Vector2(panel_x + 60, panel_y + 110),
            "GANADOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 22,
            Color("#e94560", 0.7 + pulse * 0.3))

        draw_string(font, Vector2(panel_x + 40, panel_y + 160),
            winner_name.to_upper(),
            HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#ffe066"))

        draw_string(font, Vector2(panel_x + 80, panel_y + 210),
            str(winner_points) + " PUNTOS",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#00d4aa"))

        draw_string(font, Vector2(panel_x + 20, panel_y + 160), "*",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffe066", 0.6))
        draw_string(font, Vector2(panel_x + panel_w - 40, panel_y + 160), "*",
            HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffe066", 0.6))
