extends Control

var font: FontFile

func _ready():
    font = load("res://assets/fonts/PressStart2P-Regular.ttf")
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _crear_ui()

func _crear_ui():
    var bg = ColorRect.new()
    bg.color = Color("#0d0d0d")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var titulo = Label.new()
    titulo.text = "TOP 10"
    titulo.add_theme_font_override("font", font)
    titulo.add_theme_font_size_override("font_size", 20)
    titulo.add_theme_color_override("font_color", Color("#f5a623"))
    titulo.position = Vector2(260, 40)
    add_child(titulo)

    var lista = Puntajes.cargar_puntajes()

    for i in range(lista.size()):
        var entry = lista[i]
        var color = Color("#f5a623") if i == 0 else Color("#e0e0e0")

        var lbl = Label.new()
        lbl.text = str(i + 1) + ".  " + entry["nombre"] + "   " + str(entry["puntos"]) + " pts"
        lbl.add_theme_font_override("font", font)
        lbl.add_theme_font_size_override("font_size", 10)
        lbl.add_theme_color_override("font_color", color)
        lbl.position = Vector2(100, 120 + i * 44)
        add_child(lbl)

    if lista.is_empty():
        var lbl = Label.new()
        lbl.text = "AUN NO HAY PUNTAJES"
        lbl.add_theme_font_override("font", font)
        lbl.add_theme_font_size_override("font_size", 10)
        lbl.add_theme_color_override("font_color", Color("#e0e0e0", 0.4))
        lbl.position = Vector2(140, 300)
        add_child(lbl)

    var btn_volver = Button.new()
    btn_volver.text = "<< VOLVER"
    btn_volver.position = Vector2(220, 660)
    btn_volver.size = Vector2(260, 50)
    btn_volver.add_theme_font_override("font", font)
    btn_volver.add_theme_font_size_override("font_size", 10)
    btn_volver.add_theme_color_override("font_color", Color("#e0e0e0"))
    var sb = StyleBoxFlat.new()
    sb.bg_color = Color("#1a1a2e")
    sb.border_color = Color("#e94560")
    sb.border_width_left = 2
    sb.border_width_right = 2
    sb.border_width_top = 2
    sb.border_width_bottom = 2
    sb.corner_radius_top_left = 6
    sb.corner_radius_top_right = 6
    sb.corner_radius_bottom_left = 6
    sb.corner_radius_bottom_right = 6
    btn_volver.add_theme_stylebox_override("normal", sb)
    btn_volver.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/Menu.tscn"))
    add_child(btn_volver)
