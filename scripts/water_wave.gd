extends Polygon2D

# نسخة تطويرية من موجة السطح الواردة في ملفات DeepSeek.
@export var wave_height: float = 7.0
@export var wave_freq: float = 0.018
@export var wave_speed: float = 0.7
@export var width: float = 480.0
@export var height: float = 36.0
@export var segments: int = 64
var _time: float = 0.0

func _ready() -> void:
    _rebuild()

func _process(delta: float) -> void:
    if not bool(SaveManager.get_setting("reduced_motion", false)):
        _time += delta
        _rebuild()

func _rebuild() -> void:
    var points := PackedVector2Array()
    for i in range(segments + 1):
        var x := width * float(i) / float(segments)
        var y := sin(x * wave_freq + _time * wave_speed) * wave_height
        y += sin(x * wave_freq * 2.3 - _time * wave_speed * 0.7) * wave_height * 0.35
        points.append(Vector2(x, y))
    points.append(Vector2(width, height))
    points.append(Vector2(0, height))
    polygon = points
