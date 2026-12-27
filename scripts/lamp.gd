extends Node2D
class_name InteractiveLamp

signal light_changed(is_lit: bool)
@export var is_lit: bool = true
var _glow: float = 0.0
var _time: float = 0.0

func _ready() -> void:
    _glow = 1.0 if is_lit else 0.0

func _input(event: InputEvent) -> void:
    var pressed := false
    var pos := Vector2.ZERO
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        pressed = true
        pos = to_local(event.position)
    elif event is InputEventScreenTouch and event.pressed:
        pressed = true
        pos = to_local(event.position)
    if pressed and Rect2(-35, -48, 70, 96).has_point(pos):
        is_lit = not is_lit
        light_changed.emit(is_lit)
        get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
    _time += delta
    _glow = move_toward(_glow, 1.0 if is_lit else 0.0, delta * 3.2)
    queue_redraw()

func _draw() -> void:
    var pulse := 0.92 + sin(_time * 3.0) * 0.08
    if _glow > 0.01:
        draw_circle(Vector2(0, 6), 38.0 * pulse, Color(1.0, 0.72, 0.34, 0.13 * _glow))
        draw_circle(Vector2(0, 6), 23.0 * pulse, Color(1.0, 0.79, 0.48, 0.22 * _glow))
    draw_line(Vector2(0, -52), Vector2(0, -32), Color("#55483C"), 3.0)
    draw_line(Vector2(-13, -32), Vector2(13, -32), Color("#55483C"), 3.0)
    draw_colored_polygon(PackedVector2Array([Vector2(-12, -29), Vector2(12, -29), Vector2(9, 20), Vector2(-9, 20)]), Color("#8B6747"))
    draw_rect(Rect2(-9, -24, 18, 38), Color(1.0, 0.82, 0.49, 0.92 * _glow))
    draw_arc(Vector2(0, -5), 19.0, PI, TAU, 24, Color("#55483C"), 2.5, true)
    draw_line(Vector2(-11, 20), Vector2(11, 20), Color("#55483C"), 3.0)
