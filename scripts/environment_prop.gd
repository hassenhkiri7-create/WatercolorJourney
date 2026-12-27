extends Node2D
class_name EnvironmentProp

@export_enum("bush", "house", "letter", "photo") var kind: String = "bush"
var _time: float = 0.0
var _appear: float = 0.0

func _process(delta: float) -> void:
    _time += delta
    _appear = minf(1.0, _appear + delta * 2.0)
    queue_redraw()

func _draw() -> void:
    match kind:
        "house": _draw_house()
        "letter": _draw_letter()
        "photo": _draw_photo()
        _: _draw_bush()

func _draw_house() -> void:
    var s := _appear
    draw_rect(Rect2(-40 * s, -50 * s, 80 * s, 60 * s), Color("#C97B4A"))
    draw_colored_polygon(PackedVector2Array([Vector2(-50 * s, -50 * s), Vector2(0, -80 * s), Vector2(50 * s, -50 * s)]), Color("#8B4A2A"))
    draw_rect(Rect2(-10 * s, -15 * s, 20 * s, 25 * s), Color("#5C4A3A"))
    draw_rect(Rect2(15 * s, -35 * s, 12 * s, 12 * s), Color("#E8B44A"))
    draw_circle(Vector2(0, -80 * s - sin(_time * 2.0) * 5.0), 6.0 * s, Color(0.8, 0.8, 0.8, 0.4))

func _draw_letter() -> void:
    var s := _appear
    var bob := sin(_time * 3.0) * 3.0
    draw_rect(Rect2(-20 * s, -12 * s + bob, 40 * s, 24 * s), Color("#F2E8D5"))
    draw_rect(Rect2(-20 * s, -12 * s + bob, 40 * s, 24 * s), Color("#D96A5B"), false, 2.0)
    draw_line(Vector2(-20 * s, -12 * s + bob), Vector2(0, bob), Color("#D96A5B"), 1.5)
    draw_line(Vector2(20 * s, -12 * s + bob), Vector2(0, bob), Color("#D96A5B"), 1.5)

func _draw_photo() -> void:
    var s := _appear
    draw_rect(Rect2(-30 * s, -20 * s, 60 * s, 40 * s), Color("#5C4A3A"))
    draw_rect(Rect2(-26 * s, -16 * s, 52 * s, 32 * s), Color("#F2E8D5"))
    draw_circle(Vector2(-10 * s, 0), 6 * s, Color("#9C8B7A"))
    draw_circle(Vector2(10 * s, 0), 6 * s, Color("#9C8B7A"))
    draw_circle(Vector2(-10 * s, 0), 3 * s, Color("#5C4A3A"))
    draw_circle(Vector2(10 * s, 0), 3 * s, Color("#5C4A3A"))

func _draw_bush() -> void:
    var s := _appear
    for i in range(3):
        draw_circle(Vector2(float(i - 1) * 12.0, 0) * s, 10.0 * s, Color("#6B8E7F"))
    for i in range(5):
        var angle := float(i) / 5.0 * TAU
        draw_circle(Vector2(cos(angle) * 10.0, sin(angle) * 10.0) * s, 3.0 * s, Color("#D96A5B"))
