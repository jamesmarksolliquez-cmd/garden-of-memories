extends Node

const MUSIC_PATHS := {
	"menu": "res://assets/audio/music/menu_theme.wav",
	"garden": "res://assets/audio/music/garden_theme.wav",
	"interior": "res://assets/audio/music/interior_theme.wav",
	"festival": "res://assets/audio/music/festival_theme.wav"
}
const SFX_PATHS := {
	"plant": "res://assets/audio/sfx/plant.wav",
	"water": "res://assets/audio/sfx/water.wav",
	"refill_water": "res://assets/audio/sfx/refill_water.wav",
	"harvest": "res://assets/audio/sfx/harvest.wav",
	"purchase": "res://assets/audio/sfx/purchase.wav",
	"interact": "res://assets/audio/sfx/interact.wav",
	"ui_hover": "res://assets/audio/sfx/ui_hover.wav",
	"door": "res://assets/audio/sfx/door.wav",
	"weed": "res://assets/audio/sfx/weed.wav",
	"cook": "res://assets/audio/sfx/cook.wav",
	"reward": "res://assets/audio/sfx/reward.wav",
	"quest": "res://assets/audio/sfx/quest.wav",
	"level_up": "res://assets/audio/sfx/level_up.wav"
}

var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var current_theme := ""
var _sfx_cache: Dictionary = {}
var _audio_unlocked := false

func _ready() -> void:
	_ensure_audio_buses()
	set_process_input(true)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "SFX"
	add_child(sfx_player)
	GameState._apply_settings()

func _ensure_audio_buses() -> void:
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) >= 0:
			continue
		AudioServer.add_bus(-1)
		var bus_index := AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(bus_index, bus_name)
		AudioServer.set_bus_send(bus_index, "Master")

func _input(event: InputEvent) -> void:
	if not OS.has_feature("web") or _audio_unlocked:
		return
	if event is InputEventMouseButton or event is InputEventKey or event is InputEventScreenTouch:
		_audio_unlocked = true
		call_deferred("_unlock_audio")

func _unlock_audio() -> void:
	if not _is_main_menu():
		return
	var path := str(MUSIC_PATHS.get("menu", MUSIC_PATHS.menu))
	var stream := load(path) as AudioStreamWAV
	if stream == null:
		push_error("Could not load music track: " + path)
		return
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	music_player.stream = stream
	music_player.play()

func _is_main_menu() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return false
	var script: Script = scene.get_script()
	if script == null:
		return false
	return str(script.resource_path).ends_with("scripts/ui/main_menu.gd")

func play_music(theme: String) -> void:
	if current_theme == theme and music_player.playing:
		return
	var path := str(MUSIC_PATHS.get(theme, MUSIC_PATHS.menu))
	var stream := load(path) as AudioStreamWAV
	if stream == null:
		push_error("Could not load music track: " + path)
		return
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	music_player.stream = stream
	current_theme = theme
	music_player.play()

func play_sfx(effect: String) -> void:
	var path := str(SFX_PATHS.get(effect, ""))
	if path.is_empty():
		return
	var stream: AudioStream = _sfx_cache.get(effect, null)
	if stream == null:
		stream = load(path) as AudioStream
		if stream == null:
			push_error("Could not load sound effect: " + path)
			return
		_sfx_cache[effect] = stream
	sfx_player.stream = stream
	sfx_player.play()
