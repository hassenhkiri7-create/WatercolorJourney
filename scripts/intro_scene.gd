extends Node2D

const SCENE_KEYS := ["intro_1", "intro_2", "intro_3", "intro_4", "intro_5"]
const COLORS := [Color("#F2E8D5"), Color("#E8D9BC"), Color("#E7D7C5"), Color("#E8D9BC"), Color("#F2E8D5")]
var _index: int = 0
var _time: float = 0.0
var _duration: float = 4.3
var _fade: float = 1.0
var _phase: String = "in"

func _ready() -> void:
    var hud := preload("res://scenes/DialogueHUD.tscn").instantiate()
    add_child(hud)
    DialogueManager.say(SCENE_KEYS[0], "neutral", 4.0)

func _input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed:
        _go_to_world()
    elif event is InputEventScreenTouch and event.pressed:
        _go_to_world()

func _process(delta: float) -> void:
    _time += delta
    if _phase == "in":
        _fade = move_toward(_fade, 0.0, delta * 1.4)
        if _fade <= 0.0:
            _phase = "hold"
    elif _phase == "hold" and _time > _duration - 0.9:
        _phase = "out"
    elif _phase == "out":
        _fade = move_toward(_fade, 1.0, delta * 1.4)
        if _fade >= 1.0:
            _index += 1
            if _index >= SCENE_KEYS.size():
                _go_to_world()
                return
            _time = 0.0
            _phase = "in"
            DialogueManager.clear()
            DialogueManager.say(SCENE_KEYS[_index], "neutral", 4.0)
    queue_redraw()

func _draw() -> void:
    var base: Color = COLORS[_index]
    draw_rect(Rect2(0, 0, 1280, 720), base)
    var accent := Color("#78999A")
    for i in range(9):
        var x := float(i) * 160.0
        draw_colored_polygon(PackedVector2Array([Vector2(x, 480), Vector2(x + 80, 390 + sin(float(i)) * 40), Vector2(x + 160, 480), Vector2(x + 160, 720), Vector2(x, 720)]), Color(accent.r, accent.g, accent.b, 0.20))
    draw_circle(Vector2(980, 160), 54.0, Color("#E8B44A", 0.75))
    draw_line(Vector2(0, 575), Vector2(1280, 575), Color("#718B70"), 4.0)
    for i in range(20):
        var x := float(i) * 70.0
        draw_circle(Vector2(x, 560 + sin(float(i)) * 8.0), 16.0, Color("#718B70", 0.60))
    draw_rect(Rect2(0, 700, 1280.0 * float(_index + 1) / 5.0, 5), Color("#C97B4A", 0.75))
    if _fade > 0.0:
        draw_rect(Rect2(0, 0, 1280, 720), Color(base.r, base.g, base.b, _fade))

func _go_to_world() -> void:
    if get_tree().current_scene.scene_file_path != "res://scenes/World.tscn":
        DialogueManager.clear()
        get_tree().change_scene_to_file("res://scenes/World.tscn")
