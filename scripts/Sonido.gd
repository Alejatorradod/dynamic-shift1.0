extends Node

var musica_menu: AudioStreamPlayer
var musica_juego: AudioStreamPlayer
var sfx_clic: AudioStreamPlayer
var sfx_ficha: AudioStreamPlayer
var sfx_explosion: AudioStreamPlayer
var sfx_ganador: AudioStreamPlayer

var activo = true

func _ready():
    # Música menú
    musica_menu = AudioStreamPlayer.new()
    musica_menu.stream = load("res://assets/sounds/inicio_menu.wav")
    musica_menu.volume_db = -10
    musica_menu.autoplay = false
    add_child(musica_menu)
    

    # Música juego
    musica_juego = AudioStreamPlayer.new()
    musica_juego.stream = load("res://assets/sounds/tablero.wav")
    musica_juego.volume_db = -10
    musica_juego.autoplay = false
    add_child(musica_juego)

    # Efectos
    sfx_clic = AudioStreamPlayer.new()
    sfx_clic.stream = load("res://assets/sounds/clicbotones.wav")
    sfx_clic.volume_db = -5
    add_child(sfx_clic)

    sfx_ficha = AudioStreamPlayer.new()
    sfx_ficha.stream = load("res://assets/sounds/ficha_cae.wav")
    sfx_ficha.volume_db = -5
    add_child(sfx_ficha)

    sfx_explosion = AudioStreamPlayer.new()
    sfx_explosion.stream = load("res://assets/sounds/explosion.wav")
    sfx_explosion.volume_db = -3
    add_child(sfx_explosion)

    sfx_ganador = AudioStreamPlayer.new()
    sfx_ganador.stream = load("res://assets/sounds/ganador.wav")
    sfx_ganador.volume_db = -5
    add_child(sfx_ganador)

func play_musica_menu():
    if not activo:
        return
    musica_juego.stop()
    if not musica_menu.playing:
        musica_menu.play()

func play_musica_juego():
    if not activo:
        return
    musica_menu.stop()
    if not musica_juego.playing:
        musica_juego.play()

func stop_musica():
    musica_menu.stop()
    musica_juego.stop()

func play_clic():
    if activo:
        sfx_clic.play()

func play_ficha():
    if activo:
        sfx_ficha.play()

func play_explosion():
    if activo:
        sfx_explosion.play()

func play_ganador():
    if activo:
        sfx_ganador.play()

func toggle_Sonido(estado: bool):
    activo = estado
    if not activo:
        stop_musica()
