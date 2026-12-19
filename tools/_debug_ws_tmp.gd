extends Node
## Verifies the Water Station visual sync: board text + water ratio at 0..50
## and the watering-can draw subtracting 10.

func _ready() -> void:
	SaveSystem.set_save_directory_override(OS.get_user_data_dir().path_join("ws_dbg_" + str(OS.get_process_id())))
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	for t in ["hand_trowel", "watering_can", "water_bucket", "harvest_basket"]:
		GameState.unlocked_tools.append(t)
		GameState.inventory[t] = 1
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	await get_tree().create_timer(0.5).timeout
	game.hud._close_modal()
	var station = null
	for o in game.world_objects:
		if str(o.get("kind", "")) == "water_station":
			station = o.get("visual")
	print("station=", station, " current=", station.current_water, " max=", station.max_water, " label=", station.status_label.text.replace("\n", " | "))
	# bucket pours: 10 -> 20 -> ... -> 50
	GameState.equip_tool("water_bucket")
	GameState.bucket_water = 10
	for i in range(5):
		GameState.transfer_bucket_to_station()
		GameState.bucket_water = 10 if i < 4 else 0
		await get_tree().process_frame
		print("after pour ", i + 1, ": state=", GameState.water_station_water, " visual=", station.current_water, " ratio=", snappedf(station.get_water_ratio(), 0.01), " label=", station.status_label.text.replace("\n", " | "))
	# draw with the watering can: 50 -> 40 -> 30 -> 20 -> 10 -> 0
	GameState.equip_tool("watering_can")
	for i in range(5):
		GameState.watering_can_water = 0
		var ok = GameState.refill_watering_can()
		await get_tree().process_frame
		print("can draw ", i + 1, " ok=", ok, ": station=", GameState.water_station_water, " visual=", station.current_water, " can=", GameState.watering_can_water, " label=", station.status_label.text.replace("\n", " | "))
	# partial can: refill only tops up (does not take a fresh 10)
	GameState.watering_can_water = 4
	GameState.water_station_water = 20
	GameState.state_changed.emit()
	GameState.refill_watering_can()
	await get_tree().process_frame
	print("partial can 4/10 from station 20 -> can=", GameState.watering_can_water, " station=", GameState.water_station_water, " visual=", station.current_water)
	game.free()
	await get_tree().process_frame
	AudioManager.music_player.stop(); AudioManager.sfx_player.stop()
	GameState.autosave_timer.stop()
	SaveSystem.set_save_directory_override("")
	get_tree().quit(0)
