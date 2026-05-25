extends Node

const ORACIONES = [
    # Español
    {
        "palabras": ["El", "gato", "come", "pescado"],
        "idioma": "ES"
    },
    {
        "palabras": ["Maria", "juega", "en", "el", "parque"],
        "idioma": "ES"
    },
    {
        "palabras": ["Los", "ninos", "leen", "libros", "en", "clase"],
        "idioma": "ES"
    },
    {
        "palabras": ["El", "sol", "sale", "por", "el", "oriente"],
        "idioma": "ES"
    },
    {
        "palabras": ["Nosotros", "aprendemos", "jugando", "juntos"],
        "idioma": "ES"
    },
    # English
    {
        "palabras": ["The", "dog", "runs", "fast"],
        "idioma": "EN"
    },
    {
        "palabras": ["She", "reads", "a", "book", "every", "day"],
        "idioma": "EN"
    },
    {
        "palabras": ["They", "play", "soccer", "in", "the", "park"],
        "idioma": "EN"
    },
    {
        "palabras": ["We", "learn", "new", "things", "together"],
        "idioma": "EN"
    },
    {
        "palabras": ["The", "cat", "sits", "on", "the", "mat"],
        "idioma": "EN"
    },
]

func get_random() -> Dictionary:
    var idx = randi() % ORACIONES.size()
    return ORACIONES[idx]
