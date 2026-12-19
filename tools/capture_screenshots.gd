extends Node

const OUT_DIR := "res://documentation/screenshots/"

func _ready() -> void:
	SaveSystem.set_save_directory_override("C:/Users/ASUS/.gemini/antigravity/brain/017f5d73-5ac8-4175-bf34-9d6acf400635/scratch/screenshot_saves")
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await get_tree().process_frame
	await get_tree().process_frame

	# 1. Main Menu
	GameState.start_new_game()
	var menu := (load("res://scenes/main_menu/main_menu.tscn") as PackedScene).instantiate()
	add_child(menu)
	await _wait_frames(4)
	await _snap("main_menu_1280x720.png")
	menu.queue_free()
	await _wait_frames(2)

	# 2. Garden Gameplay Setup (with crops at multiple stages, watered beds, expanded beds)
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	GameState.expand_garden()
	GameState.unlocked_crops = ["carrot", "tomato", "potato", "strawberry", "sunflower", "rose"]
	GameState.plots[0] = {"crop": "carrot", "growth": 2, "growth_days": 2, "watered": false}
	GameState.plots[1] = {"crop": "sunflower", "growth": 3, "growth_days": 3, "watered": false}
	GameState.plots[2] = {"crop": "tomato", "growth": 2, "growth_days": 3, "watered": true}
	GameState.plots[3] = {"crop": "rose", "growth": 1, "growth_days": 4, "watered": true}
	GameState.plots[4] = {"crop": "potato", "growth": 0, "growth_days": 3, "watered": false}
	GameState.plots[5] = {"crop": "strawberry", "growth": 4, "growth_days": 4, "watered": false}

	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await _wait_frames(4)

	# Garden Planting Court & Farmhouse view
	game.player.global_position = Vector2(640, 560)
	game.player.camera.reset_smoothing()
	await _wait_frames(5)
	await _snap("garden_1280x720.png")

	# Northern Creek & Bridge view
	game.player.global_position = Vector2(880, 235)
	game.player.camera.reset_smoothing()
	await _wait_frames(5)
	await _snap("garden_creek_1280x720.png")

	# Bottom Pathway, Flower Court & Market view
	game.player.global_position = Vector2(960, 1070)
	game.player.camera.reset_smoothing()
	await _wait_frames(5)
	await _snap("garden_bottom_path_1280x720.png")

	# Inventory Modal
	game.hud.open_inventory()
	await _wait_frames(3)
	await _snap("inventory_panel.png")

	# Mission Complete Reward Modal
	game.hud.show_mission_complete_modal(GameState.missions_data[5])
	await _wait_frames(3)
	await _snap("mission_reward_panel.png")

	# Settings Modal
	game.hud.open_settings()
	await _wait_frames(3)
	await _snap("settings_panel.png")
	game.hud._close_modal()
	await _wait_frames(2)

	# All 5 Interiors
	game.hud.toast_time = 0.0
	game.hud.toast_label.hide()
	for b_id in ["farmhouse", "greenhouse", "shed", "market", "flower_shop"]:
		game._enter_building_immediate(b_id, Vector2.ZERO)
		game.player.camera.reset_smoothing()
		await _wait_frames(5)
		await _snap(b_id + "_interior.png")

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
