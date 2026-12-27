extends Node2D
class_name JourneyCat

const COL_BODY := Color("#9C8B7A")
const COL_BELLY := Color("#F2E8D5")
const COL_DARK := Color("#5C4A3A")
const COL_EYE := Color("#2E4A5C")
const COL_NOSE := Color("#D96A5B")
const COL_EAR := Color("#E8B4A8")

var state: String = "idle"
var facing: int = 1
var night_mix: float = 0.0
var _time: float = 0.0
var _state_time: float = 0.0
var _idle_time: float = 0.0
var follow_target: Node2D

func _process(delta: float) -> void:
    _time += delta
    _state_time += delta
    if state == "meow" and _state_time > 1.25:
        state = "idle"
        _state_time = 0.0
    if state == "sit" and _state_time > 4.0:
        state = "idle"
        _state_time = 0.0
    if is_instance_valid(follow_target) and state not in ["sit", "meow", "sleep"]:
        var desired_x := follow_target.position.x - 52.0
        if absf(desired_x - position.x) > 8.0:
            facing = 1 if desired_x > position.x else -1
            position.x = move_toward(position.x, desired_x, 95.0 * delta)
            state = "walk"
            _idle_time = 0.0
        elif state == "walk":
            state = "idle"
            _state_time = 0.0
    if state == "idle":
        _idle_time += delta
        if _idle_time > 18.0:
            state = "sleep"
            _state_time = 0.0
    queue_redraw()

func _draw() -> void:
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(facing), 1.0))
    match state:
        "walk":
            _draw_walk()
        "sit":
            _draw_sit()
        "sleep":
            _draw_sleep()
        "meow":
            _draw_alert()
        _:
            _draw_idle()
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _col(color: Color) -> Color:
    return color.darkened(night_mix * 0.35)

func _ellipse(center: Vector2, rx: float, ry: float, color: Color, segments: int = 24) -> void:
    var points := PackedVector2Array()
    for i in range(segments):
        var angle := TAU * float(i) / float(segments)
        points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
    draw_colored_polygon(points, color)

func _triangle(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
    draw_colored_polygon(PackedVector2Array([a, b, c]), color)

func _draw_legs(phase: float, back_legs: bool) -> void:
    var color := _col(COL_DARK)
    var legs: Array[Vector2] = [Vector2(-10, 6), Vector2(10, 6)] if back_legs else [Vector2(-14, 4), Vector2(14, 4)]
    for i in range(legs.size()):
        var base: Vector2 = legs[i]
        var swing := sin(_time * 8.0 + float(i) * PI + phase * PI) * 3.0
        var point := base + Vector2(swing, 0)
        draw_line(point, point + Vector2(0, 12), color, 3.0)

func _draw_body(breathe: float = 0.0) -> void:
    _ellipse(Vector2(0, -4 - breathe), 22, 13, _col(COL_BODY))
    _ellipse(Vector2(0, -1 - breathe), 14, 8, _col(COL_BELLY))

func _draw_head(offset: Vector2 = Vector2.ZERO, alert: bool = false) -> void:
    var head_center := Vector2(20, -14) + offset
    var ear_height := -10 if not alert else -14
    _triangle(head_center + Vector2(-6, -8), head_center + Vector2(-9, ear_height - 8), head_center + Vector2(-2, -10), _col(COL_BODY))
    _triangle(head_center + Vector2(6, -8), head_center + Vector2(9, ear_height - 8), head_center + Vector2(2, -10), _col(COL_BODY))
    _triangle(head_center + Vector2(-6, -9), head_center + Vector2(-7, ear_height - 7), head_center + Vector2(-3, -10), _col(COL_EAR))
    _triangle(head_center + Vector2(6, -9), head_center + Vector2(7, ear_height - 7), head_center + Vector2(3, -10), _col(COL_EAR))
    _ellipse(head_center, 12, 11, _col(COL_BODY))
    _ellipse(head_center + Vector2(6, 3), 5, 4, _col(COL_BELLY))
    var eye_y := -2 if not alert else -4
    _ellipse(head_center + Vector2(2, eye_y), 1.8, 2.4, _col(COL_EYE))
    _ellipse(head_center + Vector2(9, eye_y), 1.8, 2.4, _col(COL_EYE))
    _triangle(head_center + Vector2(7, 3), head_center + Vector2(9, 3), head_center + Vector2(8, 5), _col(COL_NOSE))

func _draw_tail(wag: float = 0.0) -> void:
    var points := PackedVector2Array()
    var base := Vector2(-20, -6)
    for i in range(10):
        var t := float(i) / 9.0
        var point := base + Vector2(-t * 14.0, -sin(t * PI) * 12.0 - t * 4.0)
        point.x += sin(_time * 4.0 + t * PI) * wag * 3.0
        points.append(point)
    draw_polyline(points, _col(COL_BODY), 4.0)

func _draw_idle() -> void:
    var breathe := sin(_time * 2.0) * 0.8
    _draw_tail(0.3)
    _draw_legs(0.0, true)
    _draw_body(breathe)
    _draw_legs(0.0, false)
    _draw_head(Vector2(0, breathe * 0.5))

func _draw_walk() -> void:
    var bob := sin(_time * 10.0) * 1.5
    _draw_tail(0.8)
    _draw_legs(0.0, true)
    _draw_body(bob)
    _draw_legs(1.0, false)
    _draw_head(Vector2(0, bob * 0.5))

func _draw_sit() -> void:
    var breathe := sin(_time * 2.0) * 0.6
    _draw_tail(0.2)
    _ellipse(Vector2(-4, -4), 20, 14, _col(COL_BODY))
    _ellipse(Vector2(-2, 2), 12, 9, _col(COL_BELLY))
    _draw_legs(0.0, false)
    _ellipse(Vector2(8, -10 + breathe), 10, 12, _col(COL_BODY))
    _draw_head(Vector2(4, -18 + breathe))

func _draw_sleep() -> void:
    var breathe := sin(_time * 1.0) * 0.9
    _draw_tail(0.05)
    _ellipse(Vector2(0, -2), 26, 12 + breathe, _col(COL_BODY))
    _ellipse(Vector2(2, 2), 16, 7, _col(COL_BELLY))
    _draw_head(Vector2(14, -2))
    draw_string(ThemeDB.fallback_font, Vector2(27, -16), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, _col(COL_DARK))

func _draw_alert() -> void:
    _draw_tail(0.6)
    _draw_legs(0.0, true)
    _draw_body(0.0)
    _draw_legs(0.0, false)
    _draw_head(Vector2(0, -4), true)
    _ellipse(Vector2(26, -9), 2.5, 3.0, _col(COL_NOSE))

func interact() -> void:
    if state == "sleep":
        state = "meow"
    elif state == "sit":
        state = "idle"
    else:
        state = "sit"
    _state_time = 0.0
    _idle_time = 0.0
    AchievementManager.unlock("cat_lover")
