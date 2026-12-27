extends Node2D
class_name InteractiveWindow

signal toggled(is_open: bool)
@export var is_open: bool = false
@export var window_width: float = 74.0
@export var window_height: float = 88.0
var _anim: float = 0.0
var _target: float = 0.0
var _time: float = 0.0

const FRAME_COLOR := Color("#5C4A3A")
const SHUTTER_COLOR := Color("#8B6F47")
const SHUTTER_DARK := Color("#6B4F27")
const INTERIOR_COLOR := Color("#F2E8D5")

func _ready() -> void:
    _target = 1.0 if is_open else 0.0
    _anim = _target

func _input(event: InputEvent) -> void:
    var pos := Vector2.ZERO
    var pressed := false
    if event is InputEventMouseButton:
        var mb := event as InputEventMouseButton
        if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
            pos = to_local(mb.position)
            pressed = true
    elif event is InputEventScreenTouch:
        var touch := event as InputEventScreenTouch
        if touch.pressed:
            pos = to_local(touch.position)
            pressed = true
    if pressed and absf(pos.x) <= window_width * 0.75 and absf(pos.y) <= window_height * 0.75:
        toggle()
        get_viewport().set_input_as_handled()

func toggle() -> void:
    is_open = not is_open
    _target = 1.0 if is_open else 0.0
    toggled.emit(is_open)

func _process(delta: float) -> void:
    _time += delta
    _anim = move_toward(_anim, _target, delta * 4.6)
    queue_redraw()

func _draw() -> void:
    var w := window_width
    var h := window_height
    var half_w := w * 0.5
    var half_h := h * 0.5
    draw_rect(Rect2(-half_w, -half_h, w, h), Color("#B8D3D1"))
    if _anim > 0.03:
        draw_rect(Rect2(-half_w, -half_h, w, h), INTERIOR_COLOR.lightened(_anim * 0.2))
        draw_circle(Vector2(15, -12), 14.0 * _anim, Color(1.0, 0.82, 0.48, 0.45 * _anim))
    draw_rect(Rect2(-half_w, -half_h, w, h), FRAME_COLOR, false, 5.0)
    var slide := _anim * half_w
    if _anim < 0.995:
        draw_rect(Rect2(-half_w - slide, -half_h, half_w, h), SHUTTER_COLOR)
        draw_line(Vector2(-half_w - slide + half_w * 0.5, -half_h), Vector2(-half_w - slide + half_w * 0.5, half_h), SHUTTER_DARK, 2.0)
        draw_rect(Rect2(slide, -half_h, half_w, h), SHUTTER_COLOR)
        draw_line(Vector2(slide + half_w * 0.5, -half_h), Vector2(slide + half_w * 0.5, half_h), SHUTTER_DARK, 2.0)
