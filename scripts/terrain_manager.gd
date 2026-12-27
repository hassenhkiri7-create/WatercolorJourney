extends Node

signal all_paths_open
var segments: Array[TerrainSegment] = []

func register_segment(segment: TerrainSegment) -> void:
    if not segments.has(segment):
        segments.append(segment)
        segment.puzzle_completed.connect(_on_segment_completed)

func _on_segment_completed() -> void:
    var complete := true
    for segment in segments:
        if is_instance_valid(segment) and not segment.is_puzzle_solved():
            complete = false
    if complete:
        all_paths_open.emit()
