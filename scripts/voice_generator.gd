extends Node

# واجهة توافقية للكود الوارد من DeepSeek. لا توجد ملفات تسجيل صوتي ضمن المصادر؛
# لذلك لا ندّعي توليد كلام بشري. يمكن إضافة ملفات أصوات أصلية لاحقاً.
var is_speaking: bool = false
var current_mood: String = "neutral"

func start_speaking(mood: String = "neutral") -> void:
    if not bool(SaveManager.get_setting("voice_enabled", true)):
        return
    current_mood = mood
    is_speaking = true

func stop_speaking() -> void:
    is_speaking = false
