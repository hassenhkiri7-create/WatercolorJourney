extends Node2D
class_name MeadowSheep

@export var flee_distance: float = 112.0
@export var flee_speed: float = 86.0
@export var flee_duration: float = 1.7
var player: Node2D
var state: String = "graze"
var facing: int = 1
var _time: float = 0.0
var _flee_timer: float = 0.0
var home_x: float = 0.0
var ground_y: float = 0.0

func _ready() -> void:
    home_x = position.x
    var root := get_tree().current_scene
    if root:
        player = root.get_node_or_null("Player")

func _process(delta: float) -> void:
    _time += delta
    if not is_instance_valid(player):
        player = get_tree().current_scene.get_node_or_null("Player")
    if is_instance_valid(player):
        var distance := global_position.distance_to(player.global_position)
        if state == "graze" and distance < flee_distance:
            state = "flee"
            _flee_timer = flee_duration
            facing = 1 if global_position.x > player.global_position.x else -1
            var flee_count := int(SaveManager.data.get("sheep_flee_count", 0)) + 1
            SaveManager.data["sheep_flee_count"] = flee_count
            if flee_count >= 10:
                AchievementManager.unlock("sheep_friend")
            SaveManager.save_game()
        if state == "flee":
            position.x += float(facing) * flee_speed * delta
            _flee_timer -= delta
            if _flee_timer <= 0.0:
                state = "graze"
    if absf(position.x - home_x) > 190.0:
        position.x = move_toward(position.x, home_x, 12.0 * delta)
    position.y = ground_y
    queue_redraw()

func _draw() -> void:
    draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(facing), 1.0))
    var bob := sin(_time * 3.0) * 1.0 if state == "graze" else absf(sin(_time * 13.0)) * 2.2
    var wool := Color("#F2E8D5")
    var shadow := Color("#D9CBB0")
    var face := Color("#5C4A3A")
    draw_line(Vector2(-10, 5), Vector2(-12, 17), Color("#8B6F47"), 3.0)
    draw_line(Vector2(9, 5), Vector2(10, 17), Color("#8B6F47"), 3.0)
    for i in range(7):
        var x := -18.0 + float(i) * 6.0
        var y := -9.0 + sin(float(i) * 0.85) * 3.0 + bob
        draw_circle(Vector2(x, y), 8.5, wool)
    draw_ellipse(Vector2(0, -5 + bob), 19.0, 12.0, wool)
    draw_ellipse(Vector2(-4, -2 + bob), 12.0, 7.0, shadow)
    draw_circle(Vector2(19, -10 + bob), 8.0, face)
    draw_circle(Vector2(22, -12 + bob), 1.2, Color("#1F2728"))
    draw_triangle(Vector2(14, -16 + bob), Vector2(11, -23 + bob), Vector2(18, -18 + bob), face)
    draw_circle(Vector2(-22, -7 + bob), 5.0, wool)
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func draw_ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
    var pts := PackedVector2Array()
    for i in range(22):
        var a := TAU * float(i) / 22.0
        pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
    draw_colored_polygon(pts, color)

func draw_triangle(a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
    draw_colored_polygon(PackedVector2Array([a, b, c]), color)
