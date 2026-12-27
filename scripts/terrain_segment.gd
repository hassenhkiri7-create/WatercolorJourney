extends Node2D
class_name TerrainSegment

signal terrain_changed
signal puzzle_completed

@export var width: float = 1280.0
@export var depth: float = 440.0
@export var control_points: PackedVector2Array = PackedVector2Array()
@export var handle_radius: float = 22.0
@export var show_handles: bool = true

var dragging_index: int = -1
var _poly: Polygon2D
var _body: StaticBody2D
var _collision: CollisionPolygon2D
var _sampled: PackedVector2Array = PackedVector2Array()
var _was_solved: bool = false

func _ready() -> void:
    _poly = get_node_or_null("Polygon2D") as Polygon2D
    _body = get_node_or_null("StaticBody2D") as StaticBody2D
    if _body == null:
        _body = StaticBody2D.new()
        _body.name = "StaticBody2D"
        add_child(_body)
    _collision = _body.get_node_or_null("CollisionPolygon2D") as CollisionPolygon2D
    if _collision == null:
        _collision = CollisionPolygon2D.new()
        _collision.name = "CollisionPolygon2D"
        _body.add_child(_collision)
    if _poly == null:
        _poly = Polygon2D.new()
        _poly.name = "Polygon2D"
        _poly.color = Color("#718B70")
        _poly.z_index = -1
        add_child(_poly)
        move_child(_poly, 0)
    _poly.z_index = -1
    if control_points.is_empty():
        control_points = PackedVector2Array([
            Vector2(0, 0), Vector2(170, -34), Vector2(350, -18),
            Vector2(555, -104), Vector2(755, -82), Vector2(965, -26), Vector2(1280, -10)
        ])
    _rebuild()

func _input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        var mouse_event := event as InputEventMouseButton
        if mouse_event.button_index == MOUSE_BUTTON_LEFT:
            var local := to_local(mouse_event.position)
            if mouse_event.pressed:
                _begin_drag(local)
            elif dragging_index >= 0:
                _end_drag()
    elif event is InputEventMouseMotion and dragging_index >= 0:
        var motion := event as InputEventMouseMotion
        _drag_to(to_local(motion.position))
    elif event is InputEventScreenTouch:
        var touch := event as InputEventScreenTouch
        var local_touch := to_local(touch.position)
        if touch.pressed:
            _begin_drag(local_touch)
        elif dragging_index >= 0:
            _end_drag()
    elif event is InputEventScreenDrag and dragging_index >= 0:
        var drag := event as InputEventScreenDrag
        _drag_to(to_local(drag.position))

func _begin_drag(local_pos: Vector2) -> void:
    if dragging_index >= 0:
        return
    var idx := _nearest_point(local_pos)
    if idx >= 0:
        dragging_index = idx
        get_viewport().set_input_as_handled()

func _drag_to(local_pos: Vector2) -> void:
    var idx := dragging_index
    if idx <= 0 or idx >= control_points.size() - 1:
        return
    var p := control_points[idx]
    p.y = clampf(local_pos.y, -185.0, 38.0)
    control_points[idx] = p
    _rebuild()
    _check_secret_reveal(idx)
    terrain_changed.emit()
    _check_puzzle()

func _end_drag() -> void:
    dragging_index = -1
    HintManager.notify_progress()
    _check_puzzle()
    get_viewport().set_input_as_handled()

func _nearest_point(pos: Vector2) -> int:
    var best := -1
    var best_distance := handle_radius * 1.65
    for i in range(1, control_points.size() - 1):
        var distance := pos.distance_to(control_points[i])
        if distance < best_distance:
            best_distance = distance
            best = i
    return best

func _sample_curve() -> PackedVector2Array:
    var result := PackedVector2Array()
    if control_points.size() < 2:
        return result
    for i in range(control_points.size() - 1):
        var p0: Vector2 = control_points[maxi(i - 1, 0)]
        var p1: Vector2 = control_points[i]
        var p2: Vector2 = control_points[i + 1]
        var p3: Vector2 = control_points[mini(i + 2, control_points.size() - 1)]
        for step in range(12):
            var t := float(step) / 12.0
            var t2 := t * t
            var t3 := t2 * t
            var point := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
            result.append(point)
    result.append(control_points[control_points.size() - 1])
    return result

func _rebuild() -> void:
    _sampled = _sample_curve()
    var shape := PackedVector2Array(_sampled)
    shape.append(Vector2(width, depth))
    shape.append(Vector2(0, depth))
    _poly.polygon = shape
    _collision.polygon = shape
    queue_redraw()

func _draw() -> void:
    if _sampled.size() < 2:
        return
    # طبقات لونية شفافة تمنح سطح الأرض ملمساً مرسوماً يدوياً.
    draw_polyline(_sampled, Color("#D7C99E"), 13.0, true)
    draw_polyline(_sampled, Color("#E6D7A8"), 5.0, true)
    for i in range(18):
        var x := 30.0 + float(i) * 67.0
        var y := _surface_y_local(x)
        var tint := Color("#8DA184") if i % 2 == 0 else Color("#C2B985")
        draw_circle(Vector2(x, y + 10.0 + float(i % 3) * 7.0), 4.0 + float(i % 3), Color(tint.r, tint.g, tint.b, 0.26))
    if show_handles:
        for i in range(1, control_points.size() - 1):
            var p := control_points[i]
            draw_circle(p, handle_radius + 6.0, Color(0.97, 0.91, 0.75, 0.16))
            draw_circle(p, handle_radius, Color("#F2E8D5"))
            draw_arc(p, handle_radius, 0.0, TAU, 32, Color("#9A7956"), 2.0, true)
            draw_circle(p, 4.0, Color("#6B8E7F"))

func _surface_y_local(x: float) -> float:
    if _sampled.is_empty():
        return 0.0
    for i in range(_sampled.size() - 1):
        var a := _sampled[i]
        var b := _sampled[i + 1]
        if x >= a.x and x <= b.x:
            var t := inverse_lerp(a.x, b.x, x)
            return lerpf(a.y, b.y, t)
    return _sampled[_sampled.size() - 1].y

func reset_terrain() -> void:
    dragging_index = -1
    _was_solved = false
    control_points = PackedVector2Array([
        Vector2(0, 0), Vector2(170, -34), Vector2(350, -18),
        Vector2(555, -104), Vector2(755, -82), Vector2(965, -26), Vector2(1280, -10)
    ])
    _rebuild()
    terrain_changed.emit()

func get_surface_y(world_x: float) -> float:
    var local_x := world_x - global_position.x
    return global_position.y + _surface_y_local(local_x)

func _check_secret_reveal(index: int) -> void:
    if index == 3 and control_points[index].y > -30.0:
        SecretFinder.check_reveal(to_global(control_points[index]))

func _check_puzzle() -> void:
    if _was_solved:
        return
    if control_points.size() > 4 and control_points[3].y > -62.0 and control_points[4].y > -105.0:
        _was_solved = true
        puzzle_completed.emit()
        AchievementManager.unlock("chapter_3")

func is_puzzle_solved() -> bool:
    return _was_solved

func reveal_handles(visible: bool) -> void:
    show_handles = visible
    queue_redraw()
