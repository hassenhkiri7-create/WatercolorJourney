extends Node

signal cycle_changed(night_mix: float)

@export var cycle_duration: float = 420.0
@export_range(0.0, 1.0) var start_time: float = 0.72
var elapsed: float = 0.0
var night_mix: float = 0.0

func _ready() -> void:
    elapsed = start_time * cycle_duration
    _update_mix()

func _process(delta: float) -> void:
    if bool(SaveManager.get_setting("reduced_motion", false)):
        return
    elapsed = fmod(elapsed + delta, cycle_duration)
    _update_mix()

func _update_mix() -> void:
    var phase := elapsed / maxf(1.0, cycle_duration)
    # النهار في منتصف الدورة، والليل عند الطرفين.
    night_mix = clampf((0.30 - sin(phase * TAU - PI * 0.5) * 0.5), 0.0, 0.72)
    cycle_changed.emit(night_mix)
