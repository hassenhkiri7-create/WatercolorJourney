extends CanvasLayer

@onready var label: Label = $Panel/VBox/Label
@onready var speaker_label: Label = $Panel/VBox/SpeakerLabel
@onready var panel: PanelContainer = $Panel

var _char_timer: float = 0.0
var _full_text: String = ""
var _current_index: int = 0
var _typing: bool = false

func _ready() -> void:
    DialogueManager.line_shown.connect(_on_line_shown)
    DialogueManager.line_finished.connect(_on_line_finished)
    panel.modulate.a = 0.0
    label.text = ""
    speaker_label.text = ""
    panel.position = Vector2(330, 548)
    panel.size = Vector2(620, 82)

func _on_line_shown(speaker: String, text_value: String, mood: String) -> void:
    speaker_label.text = speaker
    _full_text = text_value
    _current_index = 0
    _char_timer = 0.0
    _typing = true
    label.text = ""
    panel.modulate.a = 1.0
    match mood:
        "happy": label.add_theme_color_override("font_color", Color("#A86B3D"))
        "sad": label.add_theme_color_override("font_color", Color("#5B8FA8"))
        "funny": label.add_theme_color_override("font_color", Color("#D96A5B"))
        _: label.add_theme_color_override("font_color", Color("#51463D"))
    VoiceGenerator.start_speaking(mood)

func _on_line_finished() -> void:
    _typing = false
    VoiceGenerator.stop_speaking()
    var tween := create_tween()
    tween.tween_property(panel, "modulate:a", 0.0, 0.45)

func _process(delta: float) -> void:
    if not _typing:
        return
    _char_timer += delta
    if _char_timer >= 0.045:
        _char_timer = 0.0
        if _current_index < _full_text.length():
            _current_index += 1
            label.text = _full_text.substr(0, _current_index)
        else:
            _typing = false
            VoiceGenerator.stop_speaking()
