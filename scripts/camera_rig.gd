extends Camera2D

@export var follow_speed: float = 3.0
var target: Node2D

func _ready() -> void:
    position_smoothing_enabled = true
    position_smoothing_speed = follow_speed
    limit_left = 0
    limit_top = 0
    limit_right = 1280
    limit_bottom = 720

func _process(_delta: float) -> void:
    if is_instance_valid(target):
        global_position = global_position.lerp(target.global_position, 0.04)
