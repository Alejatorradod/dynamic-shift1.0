extends Node

var nickname1 = "Jugador 1"
var nickname2 = "Jugador 2"
var dificultad = "facil"
var ultimo_ganador = ""
var ultimo_puntaje = 0
var num_jugadores = 2
var turno_actual = 1


const ARCHIVO = "user://puntajes.json"

func guardar_puntaje(nickname: String, puntos: int):
    var lista = cargar_puntajes()
    lista.append({"nombre": nickname, "puntos": puntos})
    lista.sort_custom(func(a, b): return a["puntos"] > b["puntos"])
    if lista.size() > 10:
        lista = lista.slice(0, 10)
    var archivo = FileAccess.open(ARCHIVO, FileAccess.WRITE)
    archivo.store_string(JSON.stringify(lista))
    archivo.close()

func cargar_puntajes() -> Array:
    if not FileAccess.file_exists(ARCHIVO):
        return []
    var archivo = FileAccess.open(ARCHIVO, FileAccess.READ)
    var texto = archivo.get_as_text()
    archivo.close()
    var resultado = JSON.parse_string(texto)
    if resultado is Array:
        return resultado
    return []
