extends Node2D

var _time: float = 0.0

func _process(delta: float) -> void:
    _time += delta
    queue_redraw()

func _draw() -> void:
    draw_circle(Vector2(0, 0), 60.0, Color("#4D4943"))
    draw_circle(Vector2(0, 10), 48.0, Color("#242F35"))
    draw_colored_polygon(PackedVector2Array([Vector2(-60, 22), Vector2(-43, -32), Vector2(-20, -52), Vector2(20, -52), Vector2(45, -30), Vector2(60, 22)]), Color("#66594B"))
    draw_circle(Vector2(0, 10), 42.0, Color("#202B30"))
    var glow := 0.82 + sin(_time * 2.4) * 0.12
    draw_circle(Vector2(10, 20), 19.0 * glow, Color(1.0, 0.68, 0.34, 0.17))
    draw_circle(Vector2(10, 20), 8.0, Color("#E8B44A"))
    draw_rect(Rect2(-35, 45, 70, 12), Color("#6A513D"))
    draw_rect(Rect2(-28, 57, 56, 10), Color("#806347"))
    draw_line(Vector2(-48, 30), Vector2(-48, 65), Color("#9A7956"), 4.0)
