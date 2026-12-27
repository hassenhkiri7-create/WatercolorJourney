extends Node2D

var terrain: TerrainSegment
var time: float = 0.0

func _process(delta: float) -> void:
    time += delta
    queue_redraw()

func _draw() -> void:
    if not is_instance_valid(terrain):
        return
    for i in range(74):
        var x := 8.0 + float(i) * 17.2
        var y := terrain.get_surface_y(x) - 3.0
        var stem_height := 6.0 + float(i % 4) * 2.5
        draw_line(Vector2(x, y), Vector2(x + sin(float(i) * 3.0 + time * 0.4) * 2.0, y - stem_height), Color("#55735C", 0.72), 1.6)
        if i % 3 == 0:
            var flower := Color("#D96A5B") if i % 2 == 0 else Color("#E8B44A")
            draw_circle(Vector2(x, y - stem_height), 3.0, flower)
            draw_circle(Vector2(x + 3, y - stem_height - 1), 2.0, Color("#F2E8D5"))
        elif i % 4 == 0:
            draw_ellipse(Vector2(x, y - 4), 5, 2, Color("#8CA084", 0.65))
    # أحجار صغيرة عند حافة الطريق
    for i in range(17):
        var x := 42.0 + float(i) * 73.0
        var y := terrain.get_surface_y(x) + 11.0
        draw_ellipse(Vector2(x, y), 6.0 + float(i % 3), 3.0, Color("#9A8B72", 0.45))

func draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
    var points := PackedVector2Array()
    for i in range(18):
        var a := TAU * float(i) / 18.0
        points.append(center + Vector2(cos(a) * rx, sin(a) * ry))
    draw_colored_polygon(points, color)
