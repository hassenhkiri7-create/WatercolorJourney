extends Node2D
class_name TerrainSegment

@export var width: float = 512.0
@export var height: float = 200.0
@export var points: PackedVector2Array = []  # نقاط تحكم قابلة للسحب

var dragging_index: int = -1
@onready var poly: Polygon2D = $Polygon2D
@onready var body: StaticBody2D = $StaticBody2D

func _ready() -> void:
    if points.is_empty():
        points = PackedVector2Array([Vector2(0, 0), Vector2(width * 0.5, -40), Vector2(width, 0)])
    _rebuild()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        var mb := event as InputEventMouseButton
        if mb.button_index == MOUSE_BUTTON_LEFT:
            if mb.pressed:
                dragging_index = _nearest_point(get_local_mouse_position())
            else:
                dragging_index = -1
    elif event is InputEventMouseMotion and dragging_index >= 0:
        points[dragging_index] = get_local_mouse_position()
        _rebuild()

func _nearest_point(pos: Vector2) -> int:
    var best := -1
    var best_d := 60.0
    for i in points.size():
        var d := pos.distance_to(points[i])
        if d < best_d:
            best_d = d
            best = i
    return best

func _rebuild() -> void:
    var top := PackedVector2Array()
    for p in points:
        top.append(p)
    var bottom := PackedVector2Array()
    bottom.append(Vector2(width, height))
    bottom.append(Vector2(0, height))
    var shape := PackedVector2Array(top)
    shape.append_array(bottom)

    poly.polygon = shape
    # تحديث التصادم
    var col := body.get_node("CollisionPolygon2D") as CollisionPolygon2D
    col.polygon = shape