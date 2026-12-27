extends Node2D

const BACKDROP_TEXTURE := preload("res://art/backgrounds/valley_backdrop.png")
const TERRAIN_SCENE := preload("res://scenes/TerrainSegment.tscn")
const PLAYER_SCENE := preload("res://scenes/Player.tscn")
const SHEEP_SCENE := preload("res://scenes/Sheep.tscn")
const CAT_SCENE := preload("res://scenes/Cat.tscn")
const HOUSE_SCENE := preload("res://scenes/House.tscn")
const WINDOW_SCENE := preload("res://scenes/Window.tscn")
const LAMP_SCENE := preload("res://scenes/Lamp.tscn")
const WATER_SCENE := preload("res://scenes/Water.tscn")
const WATER_WAVES_SCENE := preload("res://scenes/WaterWaves.tscn")
const PROP_SCRIPT := preload("res://scripts/environment_prop.gd")
const DAY_NIGHT_SCRIPT := preload("res://scripts/day_night.gd")
const SETTINGS_SCENE := preload("res://scenes/SettingsMenu.tscn")
const HUD_SCENE := preload("res://scenes/DialogueHUD.tscn")

var terrain: TerrainSegment
var player: JourneyPlayer
var sheep: Array[MeadowSheep] = []
var cat: JourneyCat
var house: InteractiveHouse
var lamp: InteractiveLamp
var day_night: Node
var dialogue_hud: CanvasLayer
var ui_layer: CanvasLayer
var hint_label: Label
var cave: Node2D
var interior_layer: CanvasLayer
var _time: float = 0.0
var _night_mix: float = 0.0
var _chapter_finished: bool = false
var _letter_taken: bool = false
var _photo_taken: bool = false
var letter_prop: Node2D
var photo_prop: Node2D
var foreground_layer: Node2D
var water_surface: Polygon2D

func _ready() -> void:
    _make_background_layers()
    day_night = DAY_NIGHT_SCRIPT.new()
    day_night.name = "DayNight"
    add_child(day_night)
    terrain = TERRAIN_SCENE.instantiate() as TerrainSegment
    terrain.name = "Terrain"
    terrain.position = Vector2(0, 430)
    terrain.z_index = 10
    add_child(terrain)
    terrain.terrain_changed.connect(_on_terrain_changed)
    terrain.puzzle_completed.connect(_on_puzzle_completed)

    water_surface = WATER_SCENE.instantiate() as Polygon2D
    water_surface.name = "Water"
    water_surface.position = Vector2(775, 575)
    water_surface.z_index = 12
    add_child(water_surface)
    var water_waves := WATER_WAVES_SCENE.instantiate() as Polygon2D
    water_waves.position = Vector2(775, 574)
    water_waves.z_index = 13
    add_child(water_waves)
    var bridge := Node2D.new()
    bridge.name = "FootBridge"
    bridge.set_script(load("res://scripts/bridge.gd"))
    bridge.position = Vector2(805, 378)
    bridge.z_index = 15
    add_child(bridge)
    var foreground_script := load("res://scripts/foreground_details.gd")
    foreground_layer = Node2D.new()
    foreground_layer.set_script(foreground_script)
    foreground_layer.z_index = 14
    foreground_layer.set("terrain", terrain)
    add_child(foreground_layer)

    player = PLAYER_SCENE.instantiate() as JourneyPlayer
    player.name = "Player"
    add_child(player)
    player.position = Vector2(170, terrain.get_surface_y(170.0))
    player.ground_y = terrain.get_surface_y(170.0)
    player.z_index = 22

    house = HOUSE_SCENE.instantiate() as InteractiveHouse
    house.name = "House"
    house.position = Vector2(300, terrain.get_surface_y(300.0))
    house.z_index = 18
    add_child(house)
    house.entered_house.connect(_open_house)

    var window := WINDOW_SCENE.instantiate() as InteractiveWindow
    window.name = "Window"
    window.position = Vector2(-42, -104)
    window.window_width = 40.0
    window.window_height = 46.0
    house.add_child(window)

    lamp = LAMP_SCENE.instantiate() as InteractiveLamp
    lamp.name = "HangingLamp"
    lamp.position = Vector2(1120, 265)
    lamp.z_index = 24
    add_child(lamp)

    cat = CAT_SCENE.instantiate() as JourneyCat
    cat.name = "Cat"
    cat.position = Vector2(115, terrain.get_surface_y(115.0))
    cat.z_index = 23
    add_child(cat)
    cat.follow_target = player

    for i in range(3):
        var animal := SHEEP_SCENE.instantiate() as MeadowSheep
        animal.name = "Sheep%d" % (i + 1)
        animal.position.x = 780.0 + float(i) * 92.0
        animal.ground_y = terrain.get_surface_y(animal.position.x)
        animal.z_index = 21
        add_child(animal)
        sheep.append(animal)

    letter_prop = Node2D.new()
    letter_prop.set_script(PROP_SCRIPT)
    letter_prop.set("kind", "letter")
    letter_prop.position = Vector2(470, terrain.get_surface_y(470.0) - 12.0)
    letter_prop.z_index = 21
    letter_prop.name = "HiddenLetter"
    add_child(letter_prop)

    photo_prop = Node2D.new()
    photo_prop.set_script(PROP_SCRIPT)
    photo_prop.set("kind", "photo")
    photo_prop.position = Vector2(530, terrain.get_surface_y(530.0) - 28.0)
    photo_prop.z_index = 21
    photo_prop.name = "OldPhoto"
    add_child(photo_prop)

    cave = Node2D.new()
    cave.name = "CaveReveal"
    cave.z_index = 19
    cave.position = Vector2(560, 510)
    cave.visible = SaveManager.data.get("secrets", []).has("valley_cave")
    cave.set_script(load("res://scripts/secret_cave.gd"))
    add_child(cave)

    _make_ui()
    dialogue_hud = HUD_SCENE.instantiate() as CanvasLayer
    add_child(dialogue_hud)
    SecretFinder.secret_revealed.connect(_on_secret_revealed)
    AchievementManager.achievement_unlocked.connect(_on_achievement_unlocked)
    DialogueManager.say("world_start", "neutral", 7.0)
    if SaveManager.data.get("first_launch", true):
        SaveManager.data["first_launch"] = false
        SaveManager.save_game()
    queue_redraw()

func _process(delta: float) -> void:
    _time += delta
    _night_mix = float(day_night.get("night_mix"))
    if is_instance_valid(player) and is_instance_valid(terrain):
        player.ground_y = terrain.get_surface_y(player.position.x)
        player.night_mix = _night_mix
    for animal in sheep:
        if is_instance_valid(animal):
            animal.ground_y = terrain.get_surface_y(animal.position.x) - 2.0
    if is_instance_valid(cat):
        cat.night_mix = _night_mix
        cat.position.y = terrain.get_surface_y(cat.position.x)
    if is_instance_valid(water_surface) and water_surface.material is ShaderMaterial:
        water_surface.material.set_shader_parameter("night_mix", _night_mix)
    if is_instance_valid(cave):
        cave.visible = SaveManager.data.get("secrets", []).has("valley_cave")
    if not _chapter_finished and player.position.x > 1195.0 and terrain.is_puzzle_solved():
        _finish_chapter()
    queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
    var pressed := false
    var world_pos := Vector2.ZERO
    if event is InputEventMouseButton:
        var mb := event as InputEventMouseButton
        if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
            pressed = true
            world_pos = get_global_mouse_position()
    elif event is InputEventScreenTouch:
        var touch := event as InputEventScreenTouch
        if touch.pressed:
            pressed = true
            world_pos = get_canvas_transform().affine_inverse() * touch.position
    if pressed and world_pos.y > 120.0 and world_pos.y < 670.0:
        if is_instance_valid(cat) and world_pos.distance_to(cat.global_position) < 46.0:
            cat.interact()
            hint_label.text = "القط يرافقك الآن لبعض الطريق."
            get_viewport().set_input_as_handled()
            return
        if is_instance_valid(letter_prop) and letter_prop.visible and world_pos.distance_to(letter_prop.global_position) < 42.0:
            letter_prop.visible = false
            _letter_taken = true
            hint_label.text = "وجدت رسالة قديمة؛ أضيفت إلى دفتر الذكريات."
            AchievementManager.unlock("explorer")
            get_viewport().set_input_as_handled()
            return
        if is_instance_valid(photo_prop) and photo_prop.visible and world_pos.distance_to(photo_prop.global_position) < 42.0:
            photo_prop.visible = false
            _photo_taken = true
            hint_label.text = "وجدت صورة عائلية باهتة."
            AchievementManager.unlock("explorer")
            get_viewport().set_input_as_handled()
            return
        if world_pos.x < 1200.0:
            player.set_destination(world_pos.x)
            AchievementManager.unlock("first_steps")
            get_viewport().set_input_as_handled()

func _draw() -> void:
    # خلفية مائية أصلية مرسومة خصيصاً للمشروع؛ طبقات التضاريس والشخصيات
    # والعناصر التفاعلية تبقى عقداً مستقلة فوقها وليست جزءاً مسطحاً من الصورة.
    var backdrop_tint := Color(1.0 - _night_mix * 0.14, 1.0 - _night_mix * 0.16, 1.0 - _night_mix * 0.08, 1.0)
    draw_texture_rect(BACKDROP_TEXTURE, Rect2(0, 0, 1280, 720), false, backdrop_tint)
    _draw_night_overlay()

func _draw_sky() -> void:
    var top := Color("#A9C6D0").lerp(Color("#28394F"), _night_mix)
    var bottom := Color("#F4D9B0").lerp(Color("#48536D"), _night_mix)
    for i in range(36):
        var t := float(i) / 35.0
        var color := top.lerp(bottom, t)
        draw_rect(Rect2(0, float(i) * 21.0, 1280, 22), color)
    var sun_color := Color("#F6D18A").lerp(Color("#D6DCE8"), _night_mix)
    draw_circle(Vector2(1020, 135), 57.0, Color(sun_color.r, sun_color.g, sun_color.b, 0.16))
    draw_circle(Vector2(1020, 135), 39.0, sun_color)
    if _night_mix > 0.25:
        for i in range(26):
            var x := fposmod(float(i) * 83.0 + 42.0, 1260.0)
            var y := 30.0 + fposmod(float(i) * 47.0, 250.0)
            draw_circle(Vector2(x, y), 1.2 + float(i % 3) * 0.4, Color(1.0, 0.94, 0.78, (_night_mix - 0.25) * 0.8))

func _draw_clouds() -> void:
    for i in range(5):
        var x := fposmod(float(i) * 310.0 + _time * 5.0, 1500.0) - 100.0
        var y := 90.0 + float(i % 3) * 42.0
        var c := Color(0.97, 0.92, 0.84, 0.24 * (1.0 - _night_mix * 0.55))
        draw_circle(Vector2(x, y), 22, c)
        draw_circle(Vector2(x + 23, y - 6), 30, c)
        draw_circle(Vector2(x + 53, y + 1), 21, c)
        draw_line(Vector2(x - 4, y + 12), Vector2(x + 65, y + 12), Color(c.r, c.g, c.b, c.a * 0.55), 4.0, true)

func _draw_mountains() -> void:
    var far := PackedVector2Array([Vector2(-30, 360), Vector2(115, 245), Vector2(220, 294), Vector2(380, 175), Vector2(500, 260), Vector2(650, 155), Vector2(790, 262), Vector2(950, 185), Vector2(1110, 270), Vector2(1310, 180), Vector2(1310, 480), Vector2(-30, 480)])
    var middle := PackedVector2Array([Vector2(-20, 390), Vector2(120, 300), Vector2(265, 345), Vector2(405, 245), Vector2(545, 330), Vector2(705, 235), Vector2(840, 330), Vector2(1010, 252), Vector2(1160, 322), Vector2(1310, 250), Vector2(1310, 490), Vector2(-20, 490)])
    draw_colored_polygon(far, Color("#90AEB7").lerp(Color("#45576C"), _night_mix * 0.65))
    draw_colored_polygon(middle, Color("#78999A").lerp(Color("#394B60"), _night_mix * 0.62))
    # قمم مضاءة بخطوط مائية غير منتظمة
    for i in range(8):
        var x := 100.0 + float(i) * 155.0
        var y := 290.0 + sin(float(i) * 1.7) * 48.0
        draw_line(Vector2(x - 35, y), Vector2(x, y - 34), Color(0.91, 0.88, 0.78, 0.28), 4.0, true)
        draw_line(Vector2(x, y - 34), Vector2(x + 34, y + 2), Color(0.92, 0.87, 0.77, 0.16), 3.0, true)
    # أشجار السرو البعيدة
    for i in range(22):
        var x := 30.0 + float(i) * 60.0
        var y := 335.0 + sin(float(i) * 1.9) * 18.0
        draw_colored_polygon(PackedVector2Array([Vector2(x, y - 34), Vector2(x - 9, y + 12), Vector2(x + 9, y + 12)]), Color("#476D68", 0.62))

func _draw_distant_village() -> void:
    for i in range(7):
        var x := 630.0 + float(i) * 57.0
        var y := 290.0 + sin(float(i) * 1.4) * 17.0
        draw_rect(Rect2(x, y - 34, 37, 34), Color("#D5B998").lerp(Color("#66717C"), _night_mix * 0.5))
        draw_colored_polygon(PackedVector2Array([Vector2(x - 4, y - 34), Vector2(x + 18, y - 52), Vector2(x + 42, y - 34)]), Color("#A96C55"))
        draw_rect(Rect2(x + 7, y - 23, 7, 10), Color("#E8B44A", 0.75))
    # برج الكنيسة البعيد
    draw_rect(Rect2(905, 212, 24, 78), Color("#D8C4A6"))
    draw_colored_polygon(PackedVector2Array([Vector2(899, 214), Vector2(917, 174), Vector2(935, 214)]), Color("#9B705A"))

func _draw_mist() -> void:
    for i in range(6):
        var y := 300.0 + float(i) * 38.0 + sin(_time * 0.2 + float(i)) * 6.0
        draw_line(Vector2(0, y), Vector2(1280, y + sin(float(i)) * 9.0), Color(0.95, 0.92, 0.84, 0.10 * (1.0 - _night_mix * 0.4)), 18.0, true)

func _draw_waterfall_and_bridge() -> void:
    # شلال بعيد، يظهر بين طبقات الجبال
    for i in range(10):
        var x := 820.0 + float(i) * 5.0 + sin(_time * 2.0 + float(i)) * 2.0
        draw_line(Vector2(x, 350), Vector2(x + 2, 520), Color(0.66, 0.83, 0.84, 0.34), 3.0, true)
    draw_colored_polygon(PackedVector2Array([Vector2(775, 530), Vector2(880, 530), Vector2(1040, 720), Vector2(660, 720)]), Color(0.25, 0.53, 0.62, 0.30))
    # جسور خشبية ريفية مع حبال جانبية
    draw_line(Vector2(700, 420), Vector2(910, 420), Color("#69513D"), 8.0, true)
    draw_line(Vector2(700, 405), Vector2(910, 405), Color("#8A6A4C"), 3.0, true)
    for i in range(11):
        var x := 705.0 + float(i) * 20.0
        draw_line(Vector2(x, 416), Vector2(x + 2, 429), Color("#4F463D"), 2.0)
    draw_line(Vector2(700, 405), Vector2(910, 405), Color("#8D755B"), 2.0)
    for x in [700.0, 910.0]:
        draw_line(Vector2(x, 398), Vector2(x, 448), Color("#72583F"), 6.0, true)

func _draw_tree_line() -> void:
    _draw_tree(Vector2(85, 390), 1.45, Color("#A66D4B"), Color("#71896A"))
    _draw_tree(Vector2(1180, 385), 1.65, Color("#755A42"), Color("#6D8667"))
    _draw_tree(Vector2(1045, 367), 0.70, Color("#806044"), Color("#789276"))
    _draw_tree(Vector2(520, 385), 0.56, Color("#7B624A"), Color("#718E7B"))

func _draw_tree(base: Vector2, scale: float, trunk_color: Color, leaf_color: Color) -> void:
    draw_line(base + Vector2(0, 4), base + Vector2(-3, -76 * scale), trunk_color, 9.0 * scale, true)
    draw_line(base + Vector2(-2, -45 * scale), base + Vector2(-30 * scale, -76 * scale), trunk_color, 4.0 * scale, true)
    draw_line(base + Vector2(-1, -59 * scale), base + Vector2(31 * scale, -90 * scale), trunk_color, 4.0 * scale, true)
    for i in range(11):
        var angle := float(i) * 2.399
        var radius := (15.0 + float(i % 4) * 8.0) * scale
        var p := base + Vector2(cos(angle) * radius, -92.0 * scale + sin(angle) * radius * 0.70)
        var tint := leaf_color.lightened(float(i % 3) * 0.07)
        draw_circle(p, (20.0 + float(i % 3) * 3.0) * scale, Color(tint.r, tint.g, tint.b, 0.80))
        draw_circle(p + Vector2(-4, -5), 8.0 * scale, Color(0.93, 0.87, 0.70, 0.13))

func _draw_foreground_flora() -> void:
    for i in range(60):
        var x := float(i) * 23.0 + fposmod(float(i * 31), 17.0)
        var y := 438.0 + sin(x * 0.009) * 22.0
        var petal := Color("#D96A5B") if i % 3 == 0 else Color("#E8B44A")
        draw_line(Vector2(x, y + 8), Vector2(x + sin(float(i)) * 2.0, y - 2), Color("#58765F"), 1.5)
        draw_circle(Vector2(x, y - 4), 3.5, petal)
        draw_circle(Vector2(x + 3, y - 7), 2.4, Color("#F2E8D5"))

func _draw_night_overlay() -> void:
    if _night_mix > 0.01:
        draw_rect(Rect2(0, 0, 1280, 720), Color(0.10, 0.16, 0.28, _night_mix * 0.34))

func _draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
    var pts := PackedVector2Array()
    for i in range(28):
        var a := TAU * float(i) / 28.0
        pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
    draw_colored_polygon(pts, color)

func _make_background_layers() -> void:
    # لا حاجة إلى أصول خارجية حتى يفتح المشروع مباشرة؛ الرسوم مرسومة برمجياً
    # وتبقى الصورة المرجعية في art/reference لاستخدامها عند فصل طبقات الفن لاحقاً.
    pass

func _make_ui() -> void:
    ui_layer = CanvasLayer.new()
    ui_layer.name = "GameUI"
    add_child(ui_layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    ui_layer.add_child(root)

    var title := Label.new()
    title.text = "رحلة الألوان المائية  •  الفصل الأول: الوادي"
    title.position = Vector2(380, 22)
    title.size = Vector2(520, 42)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", Color("#55483C"))
    title.add_theme_font_size_override("font_size", 23)
    root.add_child(title)

    var hint_button := _make_button("تلميح", Vector2(24, 24), Vector2(118, 54))
    root.add_child(hint_button)
    hint_button.pressed.connect(_show_hint)
    var settings_button := _make_button("الإعدادات", Vector2(24, 88), Vector2(118, 54))
    root.add_child(settings_button)
    settings_button.pressed.connect(_open_settings)
    var reset_button := _make_button("إعادة", Vector2(24, 152), Vector2(118, 54))
    root.add_child(reset_button)
    reset_button.pressed.connect(_reset_level)

    var instruction := PanelContainer.new()
    instruction.position = Vector2(305, 645)
    instruction.size = Vector2(670, 52)
    instruction.add_theme_stylebox_override("panel", _panel_style(Color(0.95, 0.90, 0.80, 0.88), Color("#9C8B7A")))
    root.add_child(instruction)
    hint_label = Label.new()
    hint_label.text = "اسحب الدوائر على التلال لتغيير شكل الطريق • المس البيت والمصباح والقط للتفاعل"
    hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint_label.add_theme_color_override("font_color", Color("#51463D"))
    hint_label.add_theme_font_size_override("font_size", 17)
    instruction.add_child(hint_label)

    var status := Label.new()
    status.name = "StatusLabel"
    status.position = Vector2(1000, 28)
    status.size = Vector2(255, 28)
    status.text = "المهمة: افتح الطريق نحو الجسر"
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    status.add_theme_color_override("font_color", Color("#55483C"))
    status.add_theme_font_size_override("font_size", 15)
    root.add_child(status)

func _make_button(text_value: String, pos: Vector2, button_size: Vector2) -> Button:
    var button := Button.new()
    button.text = text_value
    button.position = pos
    button.size = button_size
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", 17)
    button.add_theme_color_override("font_color", Color("#57483C"))
    button.add_theme_stylebox_override("normal", _panel_style(Color("#F0E3CB"), Color("#9A765A")))
    button.add_theme_stylebox_override("hover", _panel_style(Color("#F8EBD2"), Color("#8F7157")))
    button.add_theme_stylebox_override("pressed", _panel_style(Color("#D9C59D"), Color("#8F7157")))
    return button

func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border
    style.set_border_width_all(2)
    style.set_corner_radius_all(14)
    style.content_margin_left = 10
    style.content_margin_right = 10
    style.content_margin_top = 5
    style.content_margin_bottom = 5
    return style

func _show_hint() -> void:
    hint_label.text = HintManager.get_hint()

func _open_settings() -> void:
    var settings := SETTINGS_SCENE.instantiate()
    add_child(settings)

func _reset_level() -> void:
    terrain.reset_terrain()
    _chapter_finished = false
    player.position.x = 170.0
    player.set_destination(170.0)
    hint_label.text = "أعيد تشكيل التلال إلى وضعها الأول."

func _on_terrain_changed() -> void:
    if is_instance_valid(player):
        player.ground_y = terrain.get_surface_y(player.position.x)

func _on_puzzle_completed() -> void:
    hint_label.text = "أحسنت! أصبح الطريق أكثر سلاسة. تحرّك نحو نهاية الجسر."
    DialogueManager.say("secret_found", "happy", 5.0)

func _on_secret_revealed(_secret_id: String, _position: Vector2) -> void:
    hint_label.text = "انكشف مدخل مخفي تحت التل!"
    DialogueManager.say("secret_found", "happy", 5.0)
    if is_instance_valid(cave):
        cave.visible = true

func _on_achievement_unlocked(_id: String, title_text: String) -> void:
    hint_label.text = "إنجاز جديد: " + title_text

func _open_house() -> void:
    AchievementManager.unlock("chapter_2")
    DialogueManager.say("house_found", "neutral", 5.0)
    if interior_layer != null:
        interior_layer.queue_free()
    interior_layer = CanvasLayer.new()
    interior_layer.name = "HouseInterior"
    add_child(interior_layer)
    var dim := ColorRect.new()
    dim.color = Color(0.12, 0.14, 0.16, 0.68)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    interior_layer.add_child(dim)
    var panel := PanelContainer.new()
    panel.position = Vector2(360, 120)
    panel.size = Vector2(560, 470)
    panel.add_theme_stylebox_override("panel", _panel_style(Color("#E8D9BC"), Color("#84664D")))
    interior_layer.add_child(panel)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 16)
    panel.add_child(box)
    var heading := Label.new()
    heading.text = "داخل البيت القديم"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 28)
    heading.add_theme_color_override("font_color", Color("#5C4A3A"))
    box.add_child(heading)
    var description := Label.new()
    description.text = "رائحة الخشب والقهوة تملأ الغرفة. على الطاولة رسالة وصورة باهتة."
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    description.add_theme_font_size_override("font_size", 19)
    description.add_theme_color_override("font_color", Color("#5C4A3A"))
    box.add_child(description)
    var room := ColorRect.new()
    room.custom_minimum_size = Vector2(500, 220)
    room.color = Color("#CBAE83")
    box.add_child(room)
    var table := ColorRect.new()
    table.color = Color("#8A6347")
    table.position = Vector2(150, 138)
    table.size = Vector2(200, 16)
    room.add_child(table)
    var note := Label.new()
    note.text = "✉ رسالة قديمة     ▣ صورة عائلية"
    note.position = Vector2(104, 92)
    note.add_theme_font_size_override("font_size", 18)
    note.add_theme_color_override("font_color", Color("#F4E8D3"))
    room.add_child(note)
    var close := _make_button("العودة إلى الرحلة", Vector2.ZERO, Vector2(500, 52))
    box.add_child(close)
    close.pressed.connect(func():
        interior_layer.queue_free()
        interior_layer = null
    )

func _finish_chapter() -> void:
    _chapter_finished = true
    SaveManager.mark_chapter_progress("chapter_1", 1.0)
    AchievementManager.unlock("ending_seen")
    DialogueManager.say("chapter_complete", "happy", 7.0)
    hint_label.text = "اكتمل الفصل الأول! يمكنك إعادة تشكيل التلال واستكشاف المكان."
