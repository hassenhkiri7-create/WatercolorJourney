extends Node

signal line_shown(speaker: String, text: String, mood: String)
signal line_finished
signal language_changed(language: String)

var current_lang: String = "ar"
var _timer: SceneTreeTimer
var _active: bool = false

const LINES := {
    "intro_1": {"ar": "وصلت رسالة قديمة إلى بيت المسافر عند حافة الوادي.", "en": "An old letter arrived at the traveler's home by the valley.", "fr": "Une vieille lettre est arrivée chez le voyageur."},
    "intro_2": {"ar": "لم تكن الرسالة طويلة، لكنها أعادت إليه طريقاً ظن أنه نسيه.", "en": "The letter was brief, but it brought back a road he thought forgotten.", "fr": "La lettre était courte, mais elle a réveillé un chemin oublié."},
    "intro_3": {"ar": "حمل عصاه وخرج مع أول ضوء، يتبع آثاراً تركتها الذكريات.", "en": "He took his walking stick and followed the first light.", "fr": "Il prit son bâton et suivit la première lumière."},
    "intro_4": {"ar": "كانت التلال تخفي طرقاً، والطرق تخفي حكايات.", "en": "The hills hid paths, and the paths hid stories.", "fr": "Les collines cachaient des chemins et des histoires."},
    "intro_5": {"ar": "وهكذا بدأت الرحلة.", "en": "And so the journey began.", "fr": "Ainsi commença le voyage."},
    "world_start": {"ar": "اسحب نقاط التلال لتصنع ممراً آمناً نحو الجسر.", "en": "Drag the hill handles to shape a safe path to the bridge.", "fr": "Déplacez les collines pour tracer un chemin vers le pont."},
    "house_found": {"ar": "في هذا البيت رسالة وصورة من زمن بعيد.", "en": "Inside the cottage are a letter and a photograph from long ago.", "fr": "Dans la maison, une lettre et une photo d'autrefois."},
    "secret_found": {"ar": "لقد كشفت جزءاً مخفياً من الوادي.", "en": "You uncovered a hidden part of the valley.", "fr": "Vous avez révélé une partie cachée de la vallée."},
    "chapter_complete": {"ar": "وصل المسافر إلى الطرف الآخر. ما زالت أمامه طرق كثيرة.", "en": "The traveler reached the other side. Many paths remain.", "fr": "Le voyageur a atteint l'autre rive. D'autres chemins l'attendent."}
}

func _ready() -> void:
    current_lang = str(SaveManager.get_setting("language", "ar"))

func say(key: String, mood: String = "neutral", duration: float = 5.0) -> void:
    var entry: Dictionary = LINES.get(key, {})
    var message := str(entry.get(current_lang, entry.get("en", key)))
    _active = true
    line_shown.emit("المسافر", message, mood)
    _timer = get_tree().create_timer(maxf(0.5, duration))
    _timer.timeout.connect(_finish_line)

func _finish_line() -> void:
    if _active:
        _active = false
        line_finished.emit()

func clear() -> void:
    if _active:
        _active = false
        line_finished.emit()

func set_language(language: String) -> void:
    if language not in ["ar", "en", "fr"]:
        return
    current_lang = language
    SaveManager.set_setting("language", language)
    language_changed.emit(language)
