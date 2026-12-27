extends Polygon2D

@export var surface_width: float = 490.0
@export var surface_height: float = 150.0

func _ready() -> void:
    polygon = PackedVector2Array([Vector2(0, 0), Vector2(surface_width, 0), Vector2(surface_width, surface_height), Vector2(0, surface_height)])
    if material == null:
        var shader_material := ShaderMaterial.new()
        shader_material.shader = load("res://shaders/water.gdshader") as Shader
        material = shader_material
