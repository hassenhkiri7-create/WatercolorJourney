extends Node

const SAVE_PATH := "user://watercolor_journey_save.json"
const DEFAULT_DATA := {
    "settings": {
        "music": 0.55,
        "sfx": 0.80,
        "hints_enabled": true,
        "voice_enabled": true,
        "language": "ar",
        "reduced_motion": false
    },
    "achievements": [],
    "secrets": [],
    "chapters": {"chapter_1": 0.0},
    "first_launch": true
}

var data: Dictionary = {}

func _ready() -> void:
    load_game()

func load_game() -> void:
    data = DEFAULT_DATA.duplicate(true)
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        push_warning("تعذر فتح ملف الحفظ؛ سيتم استخدام إعدادات افتراضية.")
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if parsed is Dictionary:
        _merge_defaults(data, parsed)

func _merge_defaults(target: Dictionary, incoming: Dictionary) -> void:
    for key in incoming.keys():
        if target.has(key) and target[key] is Dictionary and incoming[key] is Dictionary:
            _merge_defaults(target[key], incoming[key])
        else:
            target[key] = incoming[key]

func save_game() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_warning("تعذر كتابة ملف الحفظ: %s" % FileAccess.get_open_error())
        return
    file.store_string(JSON.stringify(data, "  "))
    file.close()

func get_setting(key: String, fallback: Variant = null) -> Variant:
    var settings: Dictionary = data.get("settings", {})
    return settings.get(key, fallback)

func set_setting(key: String, value: Variant) -> void:
    if not data.has("settings"):
        data["settings"] = {}
    data["settings"][key] = value
    save_game()

func mark_chapter_progress(chapter: String, progress: float) -> void:
    if not data.has("chapters"):
        data["chapters"] = {}
    data["chapters"][chapter] = clampf(progress, 0.0, 1.0)
    save_game()
