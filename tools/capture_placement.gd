extends Node
## Captures the upper-centre planting court (placement reference area) at 1280x720.

const OUT_DIR := "res://documentation/screenshots/"

func _ready() -> void:
	SaveSystem.set_save_directory_override(OS.get_user_data_dir().path_join("place_capture_" + str(OS.get_process_id())))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await get_tree().process_frame
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await _wait_frames(8)
	game.hud._close_modal()
	# Camera follows the player; park the player at bed 2/3 top so the marked
	# area sits in the middle of the 1280x720 view.
	game.player.global_position = Vector2(760, 470)
	game.player.camera.reset_smoothing()
	await _wait_frames(6)
	await _snap("place_before.png")
	game.free()
	await _wait_frames(2)
	AudioManager.music_player.stop()
	AudioManager.sfx_player.stop()
	AudioManager.music_player.stream = null
	AudioManager.sfx_player.stream = null
	GameState.autosave_timer.stop()
	SaveSystem.set_save_directory_override("")
	get_tree().quit(0)

func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame

func _snap(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(OUT_DIR + filename)
	if err == OK:
		print("Captured: " + filename)
	else:
		push_error("Failed to save screenshot: " + filename)
