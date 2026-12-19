extends Node

func _ready() -> void:
	SaveSystem.set_save_directory_override(OS.get_user_data_dir().path_join("audit2_" + str(OS.get_process_id())))
	await get_tree().process_frame
	GameState.start_new_game()
	GameState.is_new_game_launch = false
	var game := (load("res://scenes/gameplay/garden.tscn") as PackedScene).instantiate() as Node2D
	add_child(game)
	for _i in range(6):
		await get_tree().process_frame
	game.hud._close_modal()

	for o in game.world_objects:
		if str(o.get("kind", "")) == "water_barrel":
			var a = o.get("visual")
			print("ANCHOR global=", (a as Node2D).global_position)
			for ch in a.get_children():
				if ch is Control:
					var c := ch as Control
					print("  CONTROL ", ch.name, " local_pos=", c.position, " global_pos=", c.global_position, " size=", c.size)
				elif ch is Node2D:
					print("  NODE2D ", ch.name, " global=", (ch as Node2D).global_position)
	print("AUDIT2_DONE")
	get_tree().quit(0)
