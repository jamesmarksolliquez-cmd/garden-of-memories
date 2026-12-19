extends Node
## Captures the new Smart Mission Guide in the live game HUD:
##  - quest card headline at Mission 2 (before claim)
##  - the Missions panel with the full MISSION GUIDE card
##  - the Gardening Guide "WHAT TO BUY" shopping list
## Run: godot --path . res://tools/capture_mission_guide.tscn

const OUT_DIR := "res://documentation/screenshots/"

func _ready() -> void:
	SaveSystem.set_save_directory_override(OS.get_user_data_dir().path_join("guide_capture_" + str(OS.get_process_id())))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await get_tree().process_frame
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	# M1 done: chore turned in + reward claimed -> 35 coins, Mission 2 active.
	GameState.collect_leaf_pile(0)
	GameState.collect_leaf_pile(1)
	GameState.collect_leaf_pile(2)
	GameState.turn_in_leaf_chore()
	GameState.claim_current_mission_reward()
	GameState.mark_building_visited("market")
	GameState.buy_item("carrot_seed", 1)
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await _wait_frames(8)
	game.hud._close_modal()
	game.player.global_position = Vector2(827, 560)
	game.player.camera.reset_smoothing()
	await _wait_frames(6)
	await _snap("guide_m2_questcard.png")
	game.hud.open_missions()
	await _wait_frames(4)
	await _snap("guide_m2_missions.png")
	game.hud.open_gardening_tips()
	await _wait_frames(4)
	await _snap("guide_gardening_tips.png")
	game.hud._close_modal()
	# Advance to Mission 8 claim screen to show the NEXT-mission buy preview.
	# Fixture the real state a player has at that point (starter kit + shovel owned,
	# rake still locked until this reward) so the preview reads naturally.
	GameState.mission_index = 7
	GameState.mission_progress[7] = [4, 1, 3]
	for tid in ["hand_trowel", "watering_can", "water_bucket", "harvest_basket", "garden_shovel"]:
		GameState.unlocked_tools.append(tid)
		GameState.inventory[tid] = 1
	GameState.coins = 160
	await _wait_frames(2)
	game.hud.show_mission_complete_modal(GameState.missions_data[7])
	await _wait_frames(4)
	await _snap("guide_m8_complete.png")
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
