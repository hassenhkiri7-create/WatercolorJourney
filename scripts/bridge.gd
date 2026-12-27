extends Node2D

var _time: float = 0.0

func _process(delta: float) -> void:
    _time += delta
    queue_redraw()

func _draw() -> void:
    # أعمدة حجرية
    for x in [-108.0, 108.0]:
        draw_rect(Rect2(x - 9, -7, 18, 55), Color("#82715F"))
        draw_line(Vector2(x - 7, -3), Vector2(x + 7, -3), Color("#C7B497"), 2.0)
    # ألواح خشبية
    for i in range(15):
        var x := -105.0 + float(i) * 15.0
        var sway := sin(_time * 1.5 + float(i) * 0.4) * 0.6
        draw_line(Vector2(x, 0 + sway), Vector2(x + 12, 0 + sway), Color("#8B684B"), 7.0, true)
        draw_line(Vector2(x, -2 + sway), Vector2(x + 10, -2 + sway), Color("#B58B61"), 1.2, true)
    # حبال جانبية وانحناء بسيط
    draw_line(Vector2(-110, -28), Vector2(0, -13), Color("#6C5846"), 2.5, true)
    draw_line(Vector2(0, -13), Vector2(110, -28), Color("#6C5846"), 2.5, true)
    for i in range(9):
        var x := -100.0 + float(i) * 25.0
        var y := -27.0 + absf(x) * 0.12
        draw_line(Vector2(x, y), Vector2(x, -1), Color("#7D6249"), 1.5)
