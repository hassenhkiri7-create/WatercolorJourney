extends Node

var enabled: bool = true
var progress_count: int = 0
var hint_index: int = -1
const HINTS := [
    "جرّب سحب نقطة القمة القريبة من الجسر إلى أسفل قليلاً.",
    "راقب اختلاف ارتفاع جانبي النهر؛ الطريق يحتاج إلى انحدار متصل.",
    "يمكنك لمس المصباح والنافذة والباب لاكتشاف تفاعلاتها."
]

func _ready() -> void:
    enabled = bool(SaveManager.get_setting("hints_enabled", true))

func notify_progress() -> void:
    progress_count += 1
    if progress_count == 1:
        AchievementManager.unlock("first_steps")

func get_hint() -> String:
    if not enabled:
        return "التلميحات متوقفة من الإعدادات."
    hint_index = mini(hint_index + 1, HINTS.size() - 1)
    AchievementManager.unlock("first_hint")
    return HINTS[hint_index]
