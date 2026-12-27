extends CanvasLayer

var _panel: PanelContainer
var _music: HSlider
var _sfx: HSlider
var _hints: CheckButton
var _voice: CheckButton
var _reduced: CheckButton

func _ready() -> void:
    var dim := ColorRect.new()
    dim.color = Color(0.12, 0.14, 0.16, 0.58)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(dim)
    _panel = PanelContainer.new()
    _panel.position = Vector2(360, 75)
    _panel.size = Vector2(560, 570)
    _panel.add_theme_stylebox_override("panel", _style(Color("#EFE2CA"), Color("#8B6F47")))
    add_child(_panel)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 12)
    _panel.add_child(box)

    var title := Label.new()
    title.text = "إعدادات الرحلة"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    title.add_theme_color_override("font_color", Color("#5C4A3A"))
    box.add_child(title)

    var lang_title := Label.new()
    lang_title.text = "اللغة"
    lang_title.add_theme_font_size_override("font_size", 18)
    lang_title.add_theme_color_override("font_color", Color("#5C4A3A"))
    box.add_child(lang_title)
    var lang_row := HBoxContainer.new()
    box.add_child(lang_row)
    _add_language_button(lang_row, "العربية", "ar")
    _add_language_button(lang_row, "English", "en")
    _add_language_button(lang_row, "Français", "fr")

    _hints = CheckButton.new()
    _hints.text = "إظهار التلميحات"
    _hints.button_pressed = bool(SaveManager.get_setting("hints_enabled", true))
    _hints.toggled.connect(func(value: bool):
        SaveManager.set_setting("hints_enabled", value)
        HintManager.enabled = value
    )
    box.add_child(_hints)

    _voice = CheckButton.new()
    _voice.text = "السماح بإشارات الصوت"
    _voice.button_pressed = bool(SaveManager.get_setting("voice_enabled", true))
    _voice.toggled.connect(func(value: bool):
        SaveManager.set_setting("voice_enabled", value)
        if not value:
            VoiceGenerator.stop_speaking()
    )
    box.add_child(_voice)

    _reduced = CheckButton.new()
    _reduced.text = "تقليل الحركة والمؤثرات"
    _reduced.button_pressed = bool(SaveManager.get_setting("reduced_motion", false))
    _reduced.toggled.connect(func(value: bool): SaveManager.set_setting("reduced_motion", value))
    box.add_child(_reduced)

    _music = _add_slider(box, "مستوى الموسيقى", float(SaveManager.get_setting("music", 0.55)))
    _music.value_changed.connect(func(value: float): SaveManager.set_setting("music", value))
    _sfx = _add_slider(box, "مستوى المؤثرات", float(SaveManager.get_setting("sfx", 0.80)))
    _sfx.value_changed.connect(func(value: float): SaveManager.set_setting("sfx", value))

    var close := Button.new()
    close.text = "إغلاق والعودة"
    close.custom_minimum_size = Vector2(0, 48)
    close.pressed.connect(queue_free)
    box.add_child(close)

func _add_language_button(parent: HBoxContainer, title: String, language: String) -> void:
    var button := Button.new()
    button.text = title
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.pressed.connect(func(): DialogueManager.set_language(language))
    parent.add_child(button)

func _add_slider(parent: VBoxContainer, title_text: String, initial: float) -> HSlider:
    var heading := Label.new()
    heading.text = title_text
    heading.add_theme_color_override("font_color", Color("#5C4A3A"))
    parent.add_child(heading)
    var slider := HSlider.new()
    slider.min_value = 0.0
    slider.max_value = 1.0
    slider.step = 0.05
    slider.value = initial
    slider.custom_minimum_size = Vector2(0, 28)
    parent.add_child(slider)
    return slider

func _style(fill: Color, border: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border
    style.set_border_width_all(3)
    style.set_corner_radius_all(18)
    style.content_margin_left = 22
    style.content_margin_right = 22
    style.content_margin_top = 18
    style.content_margin_bottom = 18
    return style
