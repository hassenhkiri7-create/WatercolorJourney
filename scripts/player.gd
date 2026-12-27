extends Node2D
class_name JourneyPlayer

var target_x: float = 190.0
var move_speed: float = 105.0
var state: String = "idle"
var facing: int = 1
var _time: float = 0.0
var night_mix: float = 0.0
var ground_y: float = 0.0

func set_destination(x: float) -> void:
    target_x = clampf(x, 50.0, 1230.0)
    if absf(target_x - position.x) > 5.0:
        state = "walk"
        facing = 1 if target_x > position.x else -1

func _process(delta: float) -> void:
    _time += delta
    if state == "walk":
        var old_x := position.x
        position.x = move_toward(position.x, target_x, move_speed * delta)
        if absf(position.x - old_x) < 0.1 or absf(position.x - target_x) < 1.0:
            state = "idle"
    position.y = ground_y
    queue_redraw()

func _shade(color: Color) -> Color:
    return color.lerp(Color("#343D50"), night_mix * 0.43)

func _draw() -> void:
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(facing), 1.0))
    var bob := sin(_time * 10.0) * 2.2 if state == "walk" else sin(_time * 2.0) * 0.8
    var coat := _shade(Color("#5B7180"))
    var coat_light := _shade(Color("#79909A"))
    var skin := _shade(Color("#D5B18B"))
    var dark := _shade(Color("#55483C"))
    # الظل أسفل القدمين
    draw_ellipse(Vector2(0, 2), 18.0, 4.0, Color(0.18, 0.19, 0.17, 0.18))
    # الحقيبة وكتفها
    draw_circle(Vector2(-12, -39 + bob), 11.0, _shade(Color("#9A704C")))
    draw_arc(Vector2(-12, -39 + bob), 12.0, -1.3, 1.8, 20, dark, 2.2, true)
    # الساقان وحذاءان
    var stride := sin(_time * 10.0) * 5.0 if state == "walk" else 0.0
    draw_line(Vector2(-5, -18 + bob), Vector2(-7 + stride, 0), dark, 5.0, true)
    draw_line(Vector2(5, -18 + bob), Vector2(7 - stride, 0), dark, 5.0, true)
    draw_line(Vector2(-9 + stride, 0), Vector2(-2 + stride, 0), Color("#3E3935"), 5.0, true)
    draw_line(Vector2(5 - stride, 0), Vector2(12 - stride, 0), Color("#3E3935"), 5.0, true)
    # المعطف
    var coat_points := PackedVector2Array([Vector2(-12, -52 + bob), Vector2(12, -51 + bob), Vector2(17, -20 + bob), Vector2(10, -15 + bob), Vector2(-12, -17 + bob), Vector2(-17, -28 + bob)])
    draw_colored_polygon(coat_points, coat)
    draw_line(Vector2(-7, -49 + bob), Vector2(6, -22 + bob), coat_light, 2.0, true)
    # الذراع والعصا
    draw_line(Vector2(10, -43 + bob), Vector2(18, -24 + bob), skin, 5.0, true)
    draw_line(Vector2(17, -24 + bob), Vector2(27, -1), Color("#8C6745"), 2.8, true)
    draw_line(Vector2(-11, -42 + bob), Vector2(-19, -31 + bob), coat_light, 5.0, true)
    # الرقبة والوجه واللحية
    draw_rect(Rect2(-4, -61 + bob, 8, 12), skin)
    draw_circle(Vector2(0, -68 + bob), 12.0, skin)
    draw_circle(Vector2(2, -59 + bob), 8.0, Color("#E4D9C7"))
    draw_circle(Vector2(5, -65 + bob), 1.4, dark)
    draw_line(Vector2(-8, -74 + bob), Vector2(8, -75 + bob), dark, 3.0, true)
    # قبعة قماشية
    draw_colored_polygon(PackedVector2Array([Vector2(-13, -76 + bob), Vector2(-6, -88 + bob), Vector2(8, -87 + bob), Vector2(14, -75 + bob)]), Color("#8F7658"))
    draw_line(Vector2(-15, -75 + bob), Vector2(15, -75 + bob), Color("#6D5847"), 3.0, true)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
    var pts := PackedVector2Array()
    for i in range(28):
        var angle := TAU * float(i) / 28.0
        pts.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
    draw_colored_polygon(pts, color)
