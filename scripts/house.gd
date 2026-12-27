extends Node2D
class_name InteractiveHouse

signal entered_house
var door_open: bool = false
var _time: float = 0.0

func _process(delta: float) -> void:
    _time += delta
    queue_redraw()

func _input(event: InputEvent) -> void:
    var pressed := false
    var pos := Vector2.ZERO
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        pressed = true
        pos = to_local(event.position)
    elif event is InputEventScreenTouch and event.pressed:
        pressed = true
        pos = to_local(event.position)
    if pressed and absf(pos.x) < 27.0 and pos.y > -58.0 and pos.y < 4.0:
        door_open = not door_open
        if door_open:
            entered_house.emit()
        get_viewport().set_input_as_handled()

func _draw() -> void:
    # ظلّ البيت
    draw_ellipse(Vector2(0, 3), 89, 11, Color(0.20, 0.21, 0.17, 0.17))
    # جسم الكوخ وطبقاته اللونية
    draw_rect(Rect2(-66, -87, 132, 86), Color("#D8B98E"))
    draw_rect(Rect2(-59, -80, 118, 72), Color("#E9D4B0"))
    draw_colored_polygon(PackedVector2Array([Vector2(-83, -84), Vector2(0, -143), Vector2(82, -84)]), Color("#9D6045"))
    draw_colored_polygon(PackedVector2Array([Vector2(-75, -85), Vector2(0, -135), Vector2(75, -85)]), Color("#B87553"))
    # المدخنة والدخان
    draw_rect(Rect2(34, -137, 18, 39), Color("#9C8B7A"))
    for i in range(3):
        var puff := Vector2(43 + sin(_time * 1.1 + float(i)) * 8.0, -150 - float(i) * 17.0 - fmod(_time * 9.0, 12.0))
        draw_circle(puff, 5.0 + float(i), Color(0.91, 0.89, 0.82, 0.19))
    # الباب
    draw_rect(Rect2(-23, -59, 46, 59), Color("#72533D"))
    draw_rect(Rect2(-18, -54, 36, 54), Color("#946D4C"))
    if door_open:
        draw_rect(Rect2(-18, -54, 36, 54), Color("#453B36"))
        draw_rect(Rect2(6, -54, 10, 54), Color("#A47C58"))
    draw_circle(Vector2(11, -30), 2.2, Color("#E8B44A"))
    # مصباح بجانب الباب
    draw_line(Vector2(32, -77), Vector2(32, -60), Color("#5C4A3A"), 2.0)
    draw_rect(Rect2(26, -60, 12, 19), Color("#E8B44A"))
    draw_rect(Rect2(-51, -72, 25, 30), Color("#5C4A3A"))
    draw_rect(Rect2(-47, -68, 17, 22), Color("#E8B44A"))
    # حجارة وزهور صغيرة
    for i in range(7):
        var x := -61.0 + float(i) * 19.0
        draw_circle(Vector2(x, -2), 2.0 + float(i % 2), Color("#D96A5B" if i % 3 == 0 else "#D9C58C"))

func draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
    var pts := PackedVector2Array()
    for i in range(28):
        var angle := TAU * float(i) / 28.0
        pts.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
    draw_colored_polygon(pts, color)
