extends Node

# موسيقى إجرائية هادئة مستوحاة من البيانو؛ لا تستخدم ألحاناً محمية.
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _time: float = 0.0
var _note_timer: float = 0.0
var _notes: Array[float] = [261.63, 329.63, 392.0, 440.0, 392.0, 329.63, 293.66, 349.23]
var _note_index: int = 0

func _ready() -> void:
    _player = AudioStreamPlayer.new()
    var generator := AudioStreamGenerator.new()
    generator.mix_rate = 22050.0
    generator.buffer_length = 0.25
    _player.stream = generator
    _player.volume_db = -25.0
    add_child(_player)
    _player.play()
    _playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

func _process(delta: float) -> void:
    if _playback == null:
        return
    var volume := float(SaveManager.get_setting("music", 0.55))
    _player.volume_db = linear_to_db(maxf(0.001, volume)) - 26.0
    _time += delta
    _note_timer += delta
    if _note_timer >= 1.15:
        _note_timer = 0.0
        _note_index = (_note_index + 1) % _notes.size()
    var frames := _playback.get_frames_available()
    if frames <= 0:
        return
    var frequency := _notes[_note_index]
    var buffer := PackedVector2Array()
    for i in range(frames):
        var t := _time + float(i) / 22050.0
        var envelope := minf(1.0, _note_timer / 0.10) * (1.0 - smoothstep(0.85, 1.15, _note_timer))
        var wave := sin(t * TAU * frequency) * 0.20
        wave += sin(t * TAU * frequency * 2.0) * 0.045
        wave *= envelope
        buffer.append(Vector2(wave, wave))
    _playback.push_buffer(buffer)
