extends Node
## Autoload responsável por trilhas sonoras em loop e pool de efeitos sonoros (SFX).

const BGM_MENU := preload("res://assets/audio/bgm_menu.wav")
const BGM_LEVEL_1 := preload("res://assets/audio/bgm_level1.wav")
const BGM_LEVEL_2 := preload("res://assets/audio/bgm_level2.wav")
const BGM_LEVEL_3 := preload("res://assets/audio/bgm_level3.wav")
const BGM_BOSS := preload("res://assets/audio/bgm_boss.wav")

const SFX_STREAMS: Dictionary = {
	&"jump": preload("res://assets/audio/sfx_jump.wav"),
	&"attack": preload("res://assets/audio/sfx_attack.wav"),
	&"stomp": preload("res://assets/audio/sfx_stomp.wav"),
	&"enemy_hit": preload("res://assets/audio/sfx_enemy_hit.wav"),
	&"enemy_attack": preload("res://assets/audio/sfx_enemy_attack.wav"),
	&"player_hurt": preload("res://assets/audio/sfx_player_hurt.wav"),
	&"shield": preload("res://assets/audio/sfx_shield.wav"),
	&"holy_bolt": preload("res://assets/audio/sfx_holy_bolt.wav"),
	&"game_start": preload("res://assets/audio/sfx_game_start.wav"),
	&"level_complete": preload("res://assets/audio/sfx_level_complete.wav"),
	&"game_over": preload("res://assets/audio/sfx_game_over.wav"),
}

const SFX_POOL_SIZE: int = 8

var _bgm_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _current_bgm_id: StringName = &""
var _bgm_should_loop: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -8.0
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)

	for i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.volume_db = -3.0
		add_child(player)
		_sfx_pool.append(player)


func play_menu_music() -> void:
	_play_bgm(&"menu", BGM_MENU)


func play_level_music(level_index: int = 0) -> void:
	if level_index >= 3:
		_play_bgm(&"boss", BGM_BOSS)
	elif level_index == 2:
		_play_bgm(&"level_3", BGM_LEVEL_3)
	elif level_index == 1:
		_play_bgm(&"level_2", BGM_LEVEL_2)
	else:
		_play_bgm(&"level_1", BGM_LEVEL_1)


func stop_music() -> void:
	_bgm_should_loop = false
	_current_bgm_id = &""
	_bgm_player.stop()


func play_sfx(sfx_id: StringName, vary_pitch: bool = true) -> void:
	var stream: AudioStream = SFX_STREAMS.get(sfx_id) as AudioStream
	if stream == null or _sfx_pool.is_empty():
		return

	var player: AudioStreamPlayer = _sfx_pool[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_pool.size()
	player.stream = stream
	player.pitch_scale = randf_range(0.95, 1.05) if vary_pitch else 1.0
	player.play()


func play_game_start() -> void:
	play_sfx(&"game_start", false)


func play_level_complete() -> void:
	stop_music()
	play_sfx(&"level_complete", false)


func play_game_over() -> void:
	stop_music()
	play_sfx(&"game_over", false)


func _play_bgm(bgm_id: StringName, source_stream: AudioStream) -> void:
	if _current_bgm_id == bgm_id and _bgm_player.playing:
		return

	_current_bgm_id = bgm_id
	_bgm_should_loop = true

	if source_stream is AudioStreamWAV:
		var wav := source_stream.duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var bytes_per_sample: int = 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
		var channels: int = 2 if wav.stereo else 1
		if bytes_per_sample * channels > 0:
			wav.loop_end = int(wav.data.size() / (bytes_per_sample * channels))
		_bgm_player.stream = wav
	else:
		_bgm_player.stream = source_stream

	_bgm_player.play()


func _on_bgm_finished() -> void:
	if _bgm_should_loop and _bgm_player.stream != null:
		_bgm_player.play()
