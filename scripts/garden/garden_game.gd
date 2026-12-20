extends Node2D

const MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const PLOT_SCENE: PackedScene = preload("res://scenes/garden/garden_plot.tscn")

const INTERIOR_SCENES := {
	"farmhouse": "res://scenes/interiors/farmhouse_interior.tscn",
	"greenhouse": "res://scenes/interiors/greenhouse_interior.tscn",
	"shed": "res://scenes/interiors/shed_interior.tscn",
	"market": "res://scenes/interiors/market_interior.tscn",
	"flower_shop": "res://scenes/interiors/flower_shop_interior.tscn"
}

const GARDEN_TEXTURE: Texture2D = preload("res://assets/backgrounds/garden_day.svg")
const PATH_TEXTURE: Texture2D = preload("res://assets/environment/paths/garden_paths.svg")
const CREEK_TEXTURE: Texture2D = preload("res://assets/environment/water/creek.svg")
const CREEK_RIPPLE_TEXTURE: Texture2D = preload("res://assets/environment/water/creek_ripples.svg")
const BUCKET_RIPPLE_TEXTURE: Texture2D = preload("res://assets/environment/water/bucket_ripple.svg")
const PLATFORM_TEXTURE: Texture2D = preload("res://assets/environment/decorations/bridge_wood.svg")
const CREEK_ENV_SCRIPT: GDScript = preload("res://scripts/creek_environment.gd")
const WATER_STATION_SCENE: PackedScene = preload("res://scenes/water_station.tscn")

const WEED_TEXTURE: Texture2D = preload("res://assets/environment/grass/weed_patch.svg")
const MEMORY_TEXTURE: Texture2D = preload("res://assets/ui/icons/memory_leaf.svg")
const LANTERN_TEXTURE: Texture2D = preload("res://assets/ui/icons/memory_lantern.svg")
const ARCH_TEXTURE: Texture2D = preload("res://assets/environment/decorations/festival_arch.svg")

const FARMHOUSE_TEXTURE: Texture2D = preload("res://assets/environment/buildings/farmhouse_v2.svg")
const GREENHOUSE_TEXTURE: Texture2D = preload("res://assets/environment/buildings/greenhouse.svg")
const SHED_TEXTURE: Texture2D = preload("res://assets/environment/buildings/storage_shed.svg")
const MARKET_TEXTURE: Texture2D = preload("res://assets/environment/buildings/market_stall.svg")
const FLOWER_SHOP_TEXTURE: Texture2D = preload("res://assets/environment/buildings/flower_shop.svg")

const APPLE_TREE_TEX: Texture2D = preload("res://assets/environment/trees/old_apple_tree.svg")
const PEAR_TREE_TEX: Texture2D = preload("res://assets/environment/trees/pear_tree.svg")
const FLOWER_TREE_TEX: Texture2D = preload("res://assets/environment/trees/flowering_tree.svg")
const PINE_TREE_TEX: Texture2D = preload("res://assets/environment/trees/pine_tree.svg")
const BUSH_GREEN_TEX: Texture2D = preload("res://assets/environment/decorations/bush_green.svg")
const BUSH_FLOWER_TEX: Texture2D = preload("res://assets/environment/decorations/bush_flowering.svg")
const ROCK_TEX: Texture2D = preload("res://assets/environment/decorations/rock_mossy.svg")
const FENCE_H_TEX: Texture2D = preload("res://assets/environment/fences/fence_h.svg")
const BENCH_TEX: Texture2D = preload("res://assets/environment/decorations/garden_bench.svg")

const PLOT_POSITIONS := [
	Vector2(610, 595), Vector2(760, 595), Vector2(910, 595), Vector2(1060, 595),
	Vector2(610, 730), Vector2(760, 730), Vector2(910, 730), Vector2(1060, 730),
	Vector2(610, 865), Vector2(760, 865), Vector2(910, 865), Vector2(1060, 865)
]

## Per-bed label nudges. Empty so all beds share identical centered label alignment.
const LABEL_OFFSETS := {}

# --- Vegetation scatter (Phase 4) -------------------------------------
# Deterministic decoration only: nothing here changes gameplay state.
const VEG_TUFT_SMALL: Texture2D = preload("res://assets/environment/grass/tuft_small.svg")
const VEG_TUFT_TALL: Texture2D = preload("res://assets/environment/grass/tuft_tall.svg")
const VEG_CLOVER: Texture2D = preload("res://assets/environment/grass/clover_patch.svg")
const VEG_LEAVES: Texture2D = preload("res://assets/environment/grass/fallen_leaves.svg")
const VEG_ROCK_SMALL: Texture2D = preload("res://assets/environment/decorations/rock_small.svg")
const VEG_SHADOW: Texture2D = preload("res://assets/environment/decorations/shadow_soft.svg")
const PLAZA_COBBLE_TEX: Texture2D = preload("res://assets/environment/decorations/plaza_cobbles.svg")
const TREE_BIRCH_TEX: Texture2D = preload("res://assets/environment/trees/birch_tree.svg")
const SIGN_TEX: Texture2D = preload("res://assets/environment/decorations/garden_sign.svg")
const COMPOST_TEX: Texture2D = preload("res://assets/environment/decorations/compost_bin.svg")
const TRELLIS_TEX: Texture2D = preload("res://assets/environment/decorations/trellis.svg")
const FENCE_V_TEX: Texture2D = preload("res://assets/environment/fences/fence_v.svg")

# Areas where grass/flowers must never sprout.
const NO_SCATTER_RECTS := [
	Rect2(520, 440, 620, 440),   # central planting court
	Rect2(180, 300, 300, 230),   # farmhouse footprint + porch
	Rect2(170, 650, 210, 200),   # flower shop footprint
	Rect2(1250, 200, 240, 230),  # greenhouse footprint
	Rect2(1510, 392, 220, 226),  # storage shed footprint (matches visual 220x226)
	Rect2(1420, 690, 230, 220),  # market footprint
	Rect2(1130, 620, 200, 180),  # gathering plaza
	Rect2(775, 374, 105, 123),   # compact Water Station footprint (beds 2-3 court)
	Rect2(880, 190, 160, 100),   # river stairs + landing footprint
	Rect2(0, 224, 1920, 44),     # riverside bank: fences/stairs stay clear
]

# Paths (segment pairs)  -  vegetation keeps a margin from them.
const NO_SCATTER_PATHS := [
	[Vector2(320, 492), Vector2(320, 590)],
	[Vector2(320, 590), Vector2(496, 590)],
	[Vector2(496, 388), Vector2(496, 1078)],
	[Vector2(496, 388), Vector2(1360, 388)],
	[Vector2(960, 388), Vector2(960, 236)],
	[Vector2(560, 268), Vector2(1170, 268)],
	[Vector2(1224, 388), Vector2(1224, 1078)],
	[Vector2(1224, 598), Vector2(1618, 598)],
	[Vector2(1224, 902), Vector2(1532, 902)],
	[Vector2(496, 848), Vector2(272, 848)],
	[Vector2(272, 848), Vector2(272, 1078)],
	[Vector2(272, 1078), Vector2(1532, 1078)],
	[Vector2(830, 592), Vector2(1170, 592)],
]

const LANDMARKS := [
	{"id": "farmhouse_yard", "name": "Farmhouse Courtyard", "pos": Vector2(340, 520)},
	{"id": "creek_bank", "name": "Northern Creek", "pos": Vector2(960, 262)},
	{"id": "garden_court", "name": "Central Planting Beds", "pos": Vector2(835, 590)},
	{"id": "flower_court", "name": "Flower Court", "pos": Vector2(290, 940)},
	{"id": "gathering_plaza", "name": "Village Gathering Plaza", "pos": Vector2(1220, 710)}
]

var outdoor_world: Node2D
var background_layer: Node2D
var active_interior: InteriorRoom
var creek_ripples: Sprite2D
var festival_arch_sprite: Sprite2D
var world_fx: Node2D
var vegetation_layer: Node2D
var _scatter_blockers: Array[Rect2] = []

var plot_nodes: Array[Node2D] = []
var world_objects: Array[Dictionary] = []
var world_labels: Node2D
var npc_visuals: Array[Dictionary] = []

var player: CharacterBody2D
var hud: CanvasLayer
var fade_layer: CanvasLayer
var fade_rect: ColorRect

# --- Responsive viewport & camera ---
var _viewport_size: Vector2 = Vector2(1280, 720)
var _camera_zoom: float = 1.0
var is_mobile: bool = false
var is_touch_device: bool = false
var orientation_overlay: Control

# --- Touch controls ---
var touch_joystick: Control
var joystick_knob: Control
var joystick_center: Vector2 = Vector2.ZERO
var joystick_active: bool = false
var joystick_direction: Vector2 = Vector2.ZERO
var touch_action_buttons: Array[Control] = []
var _touch_enabled: bool = false
var has_gamepad: bool = false
var gamepad_deadzone: float = 0.35
var joystick_bg_node: Control
var interact_btn_node: Control
var action_btn_node: Control
var primary_btn_node: Control
var secondary_btn_node: Control
var menu_btn_node: Control
var mobile_settings_panel: Control
var mobile_settings_visible: bool = false
var _first_touch_done: bool = false
var _last_interact_time: float = 0.0
var _interact_debounce: float = 0.5
var _landscape_locked: bool = false
var _modal_was_open: bool = false

var nearest_object: Dictionary = {}
var memory_titles := {
	"photograph": "A faded photograph of Grandpa and neighbors",
	"pressed_rose": "A pressed red rose",
	"wooden_bird": "A carved wooden bird",
	"house_photo": "The old family photograph on the farmhouse wall",
	"grandpa_trowel": "Grandpa's old trowel"
}
var autosave_clock := 0.0
var anim_clock := 0.0
var is_transitioning := false
var is_refilling_creek := false

const INTERACT_RADIUS := 74.0
const BOUNDARY_THICKNESS := 64.0
const LANDMARK_RADIUS := 150.0
const CREEK_LABELS_HIDDEN := ["creek_960"]
const MAX_ACTIVE_WEEDS := 6
const WEED_SPAWN_MIN_SEC := 180.0
const WEED_SPAWN_MAX_SEC := 300.0
const WEED_SPAWN_POINTS := [
	Vector2(420, 445), Vector2(545, 445), Vector2(1070, 438),
	Vector2(425, 735), Vector2(1150, 860), Vector2(835, 965),
	Vector2(490, 880), Vector2(980, 960), Vector2(1240, 680),
	Vector2(360, 600)
]
var weed_spawn_timer: Timer

# --- World Collision & Labels -----------------------------------------

## Adds an invisible rectangular collider to the outdoor world. Every world
## prop (buildings, trees, beds, props) funnels through here.
func _add_blocker(at: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = at
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	outdoor_world.add_child(body)
	return body

## Small caption above a world prop. Hidden by default; shown only while the
## player is close enough to interact (see _update_interaction_hint).
func _world_label(caption: String, at: Vector2) -> Label:
	var label := Label.new()
	label.text = caption
	label.position = at
	label.custom_minimum_size = Vector2(150, 20)
	label.size = label.custom_minimum_size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color("#fff6de"))
	label.add_theme_color_override("font_outline_color", Color("#3b281c"))
	label.add_theme_color_override("font_shadow_color", Color(0.12, 0.09, 0.06, 0.9))
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.visible = false
	var parent: Node = world_labels if is_instance_valid(world_labels) else outdoor_world
	parent.add_child(label)
	return label

## NPC with an idle/walk sprite that the _process loop animates.
func _add_npc(npc_id: String, caption: String, at: Vector2, idle_tex: Texture2D, walk_tex: Texture2D) -> void:
	var anchor := Node2D.new()
	anchor.name = "NPC_" + npc_id
	anchor.position = at
	var sprite := Sprite2D.new()
	sprite.texture = idle_tex
	sprite.position = Vector2(0, -24)
	sprite.scale = Vector2(0.58, 0.58)
	anchor.add_child(sprite)
	outdoor_world.add_child(anchor)
	_add_blocker(at + Vector2(0, 6), Vector2(24, 18))
	if is_instance_valid(world_fx):
		world_fx.add_contact_shadow(anchor, Vector2(0, 8), Vector2(40, 18), 0.4)
	# Label floats well above the NPC head and lives on the non-Y-sorted
	# WorldLabels layer, so no character can occlude it.
	var label := _world_label(caption, at + Vector2(-75, -104))
	npc_visuals.append({
		"id": npc_id,
		"sprite": sprite,
		"idle_tex": idle_tex,
		"walk_tex": walk_tex,
		"phase": float(npc_visuals.size()) * 0.9
	})
	world_objects.append({
		"kind": "npc",
		"id": npc_id,
		"name": caption,
		"position": at,
		"visual": anchor,
		"label": label
	})

## Closed perimeter so the player cannot leave the meadow. The north edge is
## the creek valley, which already has its own blocker.
func _build_boundaries() -> void:
	_add_blocker(Vector2(960, -BOUNDARY_THICKNESS * 0.5), Vector2(1920 + BOUNDARY_THICKNESS * 2.0, BOUNDARY_THICKNESS))
	_add_blocker(Vector2(960, 1280 + BOUNDARY_THICKNESS * 0.5), Vector2(1920 + BOUNDARY_THICKNESS * 2.0, BOUNDARY_THICKNESS))
	_add_blocker(Vector2(-BOUNDARY_THICKNESS * 0.5, 640), Vector2(BOUNDARY_THICKNESS, 1280 + BOUNDARY_THICKNESS * 2.0))
	_add_blocker(Vector2(1920 + BOUNDARY_THICKNESS * 0.5, 640), Vector2(BOUNDARY_THICKNESS, 1280 + BOUNDARY_THICKNESS * 2.0))

# --- Interaction -------------------------------------------------------

func _interact() -> void:
	if is_transitioning or is_refilling_creek:
		return
	if is_instance_valid(hud) and hud.is_modal_open():
		return
	var is_greenhouse := GameState.current_location == "greenhouse" and is_instance_valid(active_interior)

	# Indoor rooms own their own interactable list.
	if is_greenhouse or (GameState.current_location != "garden" and is_instance_valid(active_interior)):
		var target: Dictionary = active_interior.get_nearest_interactable(player.global_position)
		if target.is_empty():
			return
		player.face_toward(target.position)
		_handle_indoor_interaction(target)
		return

	var nearest := _nearest_world_object(player.global_position)
	if nearest.is_empty():
		return
	player.face_toward(nearest.position)
	match str(nearest.get("kind", "")):
		"plot":
			_use_plot(int(nearest.get("index", 0)), false)
		"creek":
			_refill_at_creek()
		"door":
			enter_building(str(nearest.get("id", "")))
		"weed":
			_pull_weed(str(nearest.get("id", "")))
		"stone":
			_remove_stone(str(nearest.get("id", "")))
		"memory":
			_find_memory(str(nearest.get("id", "")))
		"leaf_pile":
			var pile_index := int(str(nearest.get("id", "")).trim_prefix("leaf_pile_"))
			if GameState.collect_leaf_pile(pile_index):
				AudioManager.play_sfx("interact")
		"decoration":
			_place_lantern(nearest)
		"npc":
			_talk_to_npc(str(nearest.get("id", "")))
		"water_station":
			_use_water_station()
		_:
			pass

func _handle_indoor_interaction(target: Dictionary) -> void:
	match str(target.get("kind", "")):
		"exit_door":
			exit_to_garden()
		"gh_plot":
			_use_plot(int(target.get("index", 0)), true)
		"indoor_npc":
			var npc_id := str(target.get("id", ""))
			if npc_id == "bram":
				GameState.talk_to("bram")
				hud.open_crop_buyer()
			else:
				_talk_to_npc(npc_id)
		"bed":
			hud.open_sleep_confirm()
		"wardrobe":
			hud.open_wardrobe()
		"chest":
			hud.open_storage()
		"kitchen":
			hud.open_kitchen()
		"journal":
			hud.open_journal()
		"photo":
			if GameState.collect_memory("house_photo"):
				AudioManager.play_sfx("reward")
			hud.open_journal()
		"bookshelf":
			hud.open_gardening_tips(str(target.get("id", "")) == "flower_guide")
		"tool_rack":
			hud.open_tool_rack()
		"shed_seeds":
			if GameState.collect_shed_seed_pouch():
				AudioManager.play_sfx("reward")
		"fertilizer_crate":
			if GameState.buy_item("fertilizer", 1):
				AudioManager.play_sfx("purchase")
		"market_counter":
			if str(target.get("id", "")) == "shop":
				hud.open_shop()
			elif str(target.get("id", "")) == "produce":
				hud.open_crop_buyer()
			else:
				hud.open_inventory()
		"expansion_board":
			hud.open_expansion_board()
		"flower_counter":
			hud.open_flower_shop()
		"potting_bench":
			hud.open_greenhouse_bench()
		_:
			pass

## A world object that is not currently active (a cleared static weed, a
## regrowing weed, a picked leaf pile) must not be selectable, hinted, or
## show its caption label.
func _is_world_object_hidden(object: Dictionary) -> bool:
	var kind := str(object.get("kind", ""))
	var oid := str(object.get("id", ""))
	if kind == "leaf_pile":
		return GameState.leaf_pile_picked(int(oid.trim_prefix("leaf_pile_")))
	if kind == "weed":
		return _is_weed_hidden(oid)
	return false

func _is_weed_hidden(weed_id: String) -> bool:
	if weed_id.begins_with("dyn_weed_"):
		return not _has_active_weed(weed_id)
	return weed_id in GameState.cleared_weeds

## Walks the world for the closest reachable object (beds are tested
## separately because they live in their own node list).
func _nearest_world_object(from: Vector2) -> Dictionary:
	var best: Dictionary = {}
	# Explicitly float: INTERACT_RADIUS is a constant, and an inferred
	# `:=` type here would be locked to an int and reject float distances.
	var best_dist: float = INTERACT_RADIUS
	# Garden beds are the primary work target: when the player is close
	# enough to a bed, water sources or shrubs beside it never steal the press.
	for i in range(plot_nodes.size()):
		var plot := plot_nodes[i]
		if not is_instance_valid(plot):
			continue
		var plot_dist: float = from.distance_to(plot.global_position)
		if plot_dist <= INTERACT_RADIUS and plot_dist < best_dist:
			best_dist = plot_dist
			best = {"kind": "plot", "index": i, "position": plot.global_position}
	if not best.is_empty():
		nearest_object = best
		return best
	for object in world_objects:
		if _is_world_object_hidden(object):
			continue
		var dist := from.distance_to(object.position)
		var reach: float = INTERACT_RADIUS + (28.0 if str(object.get("kind", "")) == "door" else 0.0)
		if object.has("radius"):
			reach = float(object.radius)
		if dist < reach and dist < best_dist:
			best_dist = dist
			best = object
	nearest_object = best
	return best

func _update_interaction_hint() -> void:
	if not is_instance_valid(hud):
		return
	for obj in world_objects:
		if is_instance_valid(obj.get("label")) and GameState.current_location == "garden":
			var label: Label = obj.label
			var hidden := _is_world_object_hidden(obj)
			label.visible = not hidden and player.global_position.distance_to(obj.position) <= INTERACT_RADIUS + 24.0
	if is_refilling_creek:
		hud.set_interaction_hint("Scooping creek water...")
		return
	var is_indoor := GameState.current_location != "garden"
	if is_indoor and is_instance_valid(active_interior):
		var target: Dictionary = active_interior.get_nearest_interactable(player.global_position)
		hud.set_interaction_hint(str(target.get("hint", "WASD to walk · E to interact")))
		return
	var nearest := _nearest_world_object(player.global_position)
	hud.set_interaction_hint(_hint_for(nearest))

func _hint_for(object: Dictionary) -> String:
	if object.is_empty():
		return "WASD to walk · E to interact"
	match str(object.get("kind", "")):
		"plot":
			return "E · Tend Garden Bed"
		"creek":
			return "E · Fill Water Bucket at the River Stairs"
		"door":
			return "E · Enter " + str(object.get("name", "Building"))
		"weed":
			return "E · Clear Wild Weeds (Shovel)"
		"stone":
			if str(object.get("id", "")) in GameState.cleared_stones:
				return "E · Stone Already Removed"
			return "E · Remove Gray Stone (Shovel)"
		"memory":
			return "E · Inspect " + str(object.get("name", "Keepsake"))
		"leaf_pile":
			return "E · Gather Fallen Leaves (%d/%d) · Turn in to Eli" % [GameState.leaf_chore_collected_count(), GameState.LEAF_CHORE_PILE_COUNT]
		"decoration":
			return "E · Hang a Memory Lantern"
		"npc":
			return "E · Talk to " + str(object.get("name", "Villager"))
		"water_station":
			if GameState.watering_can_water >= GameState.MAX_WATER:
				return "E · Watering Can Full (%d/%d) · Station %d/%d" % [GameState.watering_can_water, GameState.MAX_WATER, GameState.water_station_water, GameState.WATER_STATION_CAPACITY]
			elif GameState.bucket_water > 0:
				if GameState.water_station_water >= GameState.WATER_STATION_CAPACITY:
					return "E · Station Full (%d/%d) · Use Watering Can first" % [GameState.water_station_water, GameState.WATER_STATION_CAPACITY]
				return "E · Pour Bucket into Station (%d/%d)" % [GameState.water_station_water, GameState.WATER_STATION_CAPACITY]
			elif GameState.watering_can_water < GameState.MAX_WATER and GameState.water_station_water > 0:
				return "E · Refill Watering Can (%d/%d)" % [GameState.watering_can_water, GameState.MAX_WATER]
			elif GameState.water_station_water >= GameState.WATER_STATION_CAPACITY:
				return "E · Station Full (%d/%d) · Use Watering Can first" % [GameState.water_station_water, GameState.WATER_STATION_CAPACITY]
			else:
				return "E · Water Station (%d/%d)" % [GameState.water_station_water, GameState.WATER_STATION_CAPACITY]
	return "E · Interact"

# --- Learning the map --------------------------------------------------

func _check_landmarks() -> void:
	for landmark in LANDMARKS:
		if str(landmark.id) in GameState.explored_landmarks:
			continue
		if player.global_position.distance_to(landmark.pos) <= LANDMARK_RADIUS:
			GameState.mark_landmark_explored(str(landmark.id))
			if is_instance_valid(hud):
				hud.set_interaction_hint("Discovered: " + str(landmark.name))

# --- Garden beds -------------------------------------------------------

## Context-sensitive bed interaction: decide from the bed state and the
## equipped tool which gardening action to perform.
func _use_plot(index: int, is_greenhouse: bool) -> void:
	var source_plots := GameState.greenhouse_plots if is_greenhouse else GameState.plots
	if index < 0 or index >= source_plots.size():
		return
	if is_greenhouse and not GameState.greenhouse_restored:
		GameState.notice.emit("Restore the greenhouse before tending indoor beds.")
		return
	var plot: Dictionary = source_plots[index]
	var crop_id := str(plot.get("crop", ""))
	var prepared := bool(plot.get("prepared", true))
	var watered := bool(plot.get("watered", false))
	var tool := GameState.selected_tool
	var node: Node2D = null
	if is_greenhouse and is_instance_valid(active_interior) and index < active_interior.indoor_plots.size():
		node = active_interior.indoor_plots[index]
	elif index < plot_nodes.size():
		node = plot_nodes[index]
	var target_pos: Vector2 = node.global_position if is_instance_valid(node) else player.global_position

	if crop_id.is_empty():
		if not prepared:
			if GameState.prepare_plot(index, is_greenhouse):
				player.play_action("shovel" if bool(plot.get("fresh_soil", false)) else "rake", target_pos)
				AudioManager.play_sfx("weed")
			return
		# A multi-trip Wheelbarrow gathers every ripe bed it can reach.
		if tool == "wheelbarrow" and _harvest_with_wheelbarrow(is_greenhouse, target_pos):
			return
		if tool == "plant_pot":
			if GameState.place_plant_pot(index, is_greenhouse):
				player.play_action("pot", target_pos)
				AudioManager.play_sfx("plant")
			return
		if GameState.plant_plot(index, "", is_greenhouse):
			player.play_action("plant", target_pos)
			AudioManager.play_sfx("plant")
			# Keep the equipped tool as-is: planting never switches tools.
			# The player manually equips the Watering Can when ready to water.
		return

	var crop: Dictionary = GameState.crop_catalog.get(crop_id, {})
	var ready := int(plot.get("growth", 0)) >= int(plot.get("growth_days", int(crop.get("growth_days", 1))))
	if ready:
		# Ripe crops are collected with the Harvest Basket / Wheelbarrow.
		# Any other tool (except fertilizer) gets the ready message: a ripe
		# crop takes no more water until it is harvested and replanted.
		if tool == "harvest_basket":
			_harvest_single(index, is_greenhouse, target_pos)
			return
		if tool == "wheelbarrow":
			_harvest_with_wheelbarrow(is_greenhouse, target_pos)
			return
		if tool != "fertilizer":
			GameState.notice.emit("This crop is ready to harvest!")
			return
	if tool == "fertilizer":
		if GameState.apply_fertilizer_to_plot(index, is_greenhouse):
			player.play_action("fertilize", target_pos)
			AudioManager.play_sfx("plant")
		return
	if not watered:
		# Watering is manual: only an equipped Watering Can waters a crop.
		# The Water Bucket only carries water to the station, and no other
		# tool is swapped in (or out) automatically.
		if tool == "water_bucket":
			GameState.notice.emit("The Water Bucket only carries water to the station. Equip the Watering Can to water crops.")
			return
		if tool != "watering_can":
			GameState.notice.emit("Equip the Watering Can to water this crop.")
			return
		if GameState.water_plot(index, is_greenhouse):
			player.play_action("water", target_pos)
			AudioManager.play_sfx("water")
		return
	GameState.notice.emit("This bed is watered and growing. Sleep to let it grow overnight.")

func _harvest_single(index: int, is_greenhouse: bool, target_pos: Vector2) -> void:
	if GameState.harvest_plot(index, is_greenhouse):
		player.play_action("harvest", target_pos)
		AudioManager.play_sfx("harvest")

## The Wheelbarrow gathers every ripe bed clustered around the bed the
## player triggered, in a single trip.
func _harvest_with_wheelbarrow(is_greenhouse: bool, center: Vector2) -> bool:
	var source_plots := GameState.greenhouse_plots if is_greenhouse else GameState.plots
	var nodes: Array = active_interior.indoor_plots if is_greenhouse and is_instance_valid(active_interior) else plot_nodes
	var gathered := 0
	for i in range(source_plots.size()):
		var plot: Dictionary = source_plots[i]
		var crop_id := str(plot.get("crop", ""))
		if crop_id.is_empty():
			continue
		var crop: Dictionary = GameState.crop_catalog.get(crop_id, {})
		if int(plot.get("growth", 0)) < int(plot.get("growth_days", int(crop.get("growth_days", 1)))):
			continue
		if i < nodes.size() and is_instance_valid(nodes[i]) and center.distance_to((nodes[i] as Node2D).global_position) > 180.0:
			continue
		if GameState.harvest_plot(i, is_greenhouse):
			gathered += 1
	if gathered > 0:
		player.play_action("wheelbarrow", center)
		AudioManager.play_sfx("harvest")
		return true
	GameState.notice.emit("No ripe crops nearby for the wheelbarrow.")
	return false

# --- Water chain: Creek -> Bucket -> Station -> Can -> Crops -----------

func _refill_at_creek() -> void:
	if GameState.selected_tool != "water_bucket":
		GameState.collect_creek_water()
		return
	if not player.begin_creek_refill():
		return
	is_refilling_creek = true
	AudioManager.play_sfx("refill_water")
	await get_tree().create_timer(player.REFILL_DURATION).timeout
	if not is_instance_valid(self) or not is_instance_valid(player):
		return
	GameState.collect_creek_water()
	is_refilling_creek = false
	player.finish_creek_refill()

func _use_water_station() -> void:
	# Pour bucket into station if bucket has water
	if GameState.bucket_water > 0:
		if GameState.water_station_water >= GameState.WATER_STATION_CAPACITY:
			GameState.notice.emit("The water station is full. Draw water with your Watering Can first.")
			return
		GameState.transfer_bucket_to_station()
		AudioManager.play_sfx("water")
		return
	# Refill watering can from station if can is not full and station has water
	if GameState.selected_tool == "watering_can":
		if GameState.watering_can_water >= GameState.MAX_WATER:
			GameState.notice.emit("Your Watering Can is already full.")
			return
		if GameState.water_station_water <= 0:
			GameState.notice.emit("The water station is empty. Fill your bucket at the creek and pour it here first.")
			return
		GameState.refill_watering_can()
		AudioManager.play_sfx("water")
		return
	# If water bucket is equipped but empty, or watering can equipped but full/empty station
	if GameState.selected_tool == "water_bucket":
		GameState.notice.emit("Your Water Bucket is empty. Fill it at the creek stairs first.")
		return
	if GameState.selected_tool == "watering_can":
		# Already handled above
		return
	GameState.notice.emit("Equip the Water Bucket to pour water, or the Watering Can to refill.")

# --- World props -------------------------------------------------------

func _pull_weed(weed_id: String) -> void:
	var object := _find_world_object(weed_id)
	if object.is_empty() or _is_world_object_hidden(object):
		return
	var is_special := bool(object.get("special", false))
	if GameState.clear_weed(weed_id, is_special):
		var at: Vector2 = object.get("position", player.global_position)
		player.play_action("shovel", at)
		AudioManager.play_sfx("weed")
		# Hide the visual AND its floating caption immediately so no "Wild Weeds"
		# text lingers after the patch is cleared. The object entry stays in
		# world_objects so the patch can regrow later at the same spot.
		var vis = object.get("visual")
		if is_instance_valid(vis):
			vis.visible = false
		var lbl = object.get("label")
		if is_instance_valid(lbl):
			lbl.visible = false
		# Dynamic weeds are removed from the active list by GameState.clear_weed;
		# their node entry is dropped here so the random-spot spawner owns them.
		if weed_id.begins_with("dyn_weed_"):
			if is_instance_valid(vis):
				vis.queue_free()
			if is_instance_valid(lbl):
				lbl.queue_free()
			world_objects.erase(object)
	_refresh_world()

func _remove_stone(stone_id: String) -> void:
	var object := _find_world_object(stone_id)
	if object.is_empty():
		return
	if GameState.clear_stone(stone_id):
		player.play_action("shovel", object.get("position", player.global_position))
		AudioManager.play_sfx("reward")
		# Remove the visual, its floating label, and its collision blocker so no
		# gray stone or "Gray Stone" label lingers after it has been cleared.
		var vis = object.get("visual")
		if is_instance_valid(vis):
			vis.queue_free()
		var lbl = object.get("label")
		if is_instance_valid(lbl):
			lbl.queue_free()
		var blocker = object.get("blocker")
		if is_instance_valid(blocker):
			blocker.queue_free()
		world_objects.erase(object)
	_refresh_world()

func _setup_weed_spawner() -> void:
	if is_instance_valid(weed_spawn_timer):
		return
	weed_spawn_timer = Timer.new()
	weed_spawn_timer.one_shot = true
	weed_spawn_timer.wait_time = randf_range(WEED_SPAWN_MIN_SEC, WEED_SPAWN_MAX_SEC)
	weed_spawn_timer.timeout.connect(_on_weed_spawn_timer)
	add_child(weed_spawn_timer)
	weed_spawn_timer.start()

func _on_weed_spawn_timer() -> void:
	spawn_random_weed()
	if is_instance_valid(weed_spawn_timer):
		weed_spawn_timer.wait_time = randf_range(WEED_SPAWN_MIN_SEC, WEED_SPAWN_MAX_SEC)
		weed_spawn_timer.start()

## New morning: wild weeds sprout again at fresh RANDOM spots around the
## garden. Each cleared patch is replaced by a new weed elsewhere, up to
## MAX_ACTIVE_WEEDS visible weeds. Cleared static patches stay cleared.
func regrow_weeds_on_new_day() -> void:
	var cleared_count := 0
	for cleared_id in GameState.cleared_weeds:
		if not _find_world_object(str(cleared_id)).is_empty():
			cleared_count += 1
	var spawned := 0
	var budget := mini(cleared_count, MAX_ACTIVE_WEEDS)
	while spawned < budget and _count_visible_weeds() < MAX_ACTIVE_WEEDS:
		if not spawn_random_weed():
			break
		spawned += 1
	_refresh_world()
	if spawned > 0:
		GameState.notice.emit("New wild weeds sprouted overnight — check around the garden!")
		GameState.save_game()

func _has_active_weed(weed_id: String) -> bool:
	for w in GameState.active_weeds:
		if str(w.get("id", "")) == weed_id:
			return true
	return false

func _count_visible_weeds() -> int:
	var count := 0
	for object in world_objects:
		if str(object.get("kind", "")) == "weed":
			var oid := str(object.get("id", ""))
			if oid.begins_with("dyn_weed_"):
				if _has_active_weed(oid):
					count += 1
			elif oid not in GameState.cleared_weeds:
				count += 1
	return count

func _is_weed_spot_eligible(pos: Vector2) -> bool:
	# Never inside buildings, the plaza, the water station, or the central
	# planting court (all encoded in the no-scatter rectangles).
	for rect in NO_SCATTER_RECTS:
		if rect.has_point(pos):
			return false
	# Keep a clear margin from every path so weeds don't sprout on walkways.
	for segment in NO_SCATTER_PATHS:
		var a: Vector2 = segment[0]
		var b: Vector2 = segment[1]
		if _distance_to_segment(pos, a, b) < 58.0:
			return false
	# Never inside a garden bed (bodies of planted crops).
	for plot_pos in PLOT_POSITIONS:
		if pos.distance_to(plot_pos) < 92.0:
			return false
	# Never on top of an NPC or the water station.
	for object in world_objects:
		var kind := str(object.get("kind", ""))
		if kind == "npc" or kind == "water_station" or kind == "door":
			if pos.distance_to(object.get("position", Vector2.ZERO)) < 76.0:
				return false
	# Never stack a new weed on top of an existing one (static or dynamic).
	for object in world_objects:
		if str(object.get("kind", "")) != "weed":
			continue
		var oid := str(object.get("id", ""))
		var active := _has_active_weed(oid) if oid.begins_with("dyn_weed_") else (oid not in GameState.cleared_weeds)
		if active and pos.distance_to(object.get("position", Vector2.ZERO)) < 70.0:
			return false
	return true

## Pick a random, walkable, unoccupied spot for a wild weed by sampling the
## open garden area and rejecting anything too close to buildings, beds,
## paths, NPCs, the water station, or other weeds. Returns false if the
## sampler cannot find a valid spot within its attempt budget.
func _find_random_weed_spot() -> Vector2:
	var attempts := 60
	for _i in range(attempts):
		var cand := Vector2(
			randf_range(150.0, 1790.0),
			randf_range(320.0, 1140.0)
		)
		if _is_weed_spot_eligible(cand):
			return cand
	return Vector2.INF

func _spawn_dynamic_weed_node(weed_id: String, pos: Vector2, is_special: bool) -> void:
	if not _find_world_object(weed_id).is_empty():
		return
	var caption := "Golden Weed" if is_special else "Wild Weeds"
	_add_interactable("weed", weed_id, pos, WEED_TEXTURE, 0.88 if is_special else 0.82, caption)
	var obj := world_objects[world_objects.size() - 1]
	obj["special"] = is_special
	if is_special:
		var vis = obj.get("visual")
		if is_instance_valid(vis):
			vis.modulate = Color(1.12, 1.0, 0.72, 1.0)
	world_objects[world_objects.size() - 1] = obj

func _restore_dynamic_weeds() -> void:
	for w in GameState.active_weeds:
		var wid := str(w.get("id", ""))
		var pos_arr: Array = w.get("pos", [])
		if wid.is_empty() or pos_arr.size() < 2:
			continue
		var pos := Vector2(float(pos_arr[0]), float(pos_arr[1]))
		var is_special := bool(w.get("special", false))
		_spawn_dynamic_weed_node(wid, pos, is_special)

func spawn_random_weed() -> bool:
	if _count_visible_weeds() >= MAX_ACTIVE_WEEDS:
		return false
	var chosen := _find_random_weed_spot()
	if chosen == Vector2.INF:
		return false
	var is_special := randf() < 0.15
	var wid := "dyn_weed_%d_%d" % [Time.get_ticks_msec(), randi() % 1000]
	GameState.active_weeds.append({"id": wid, "pos": [chosen.x, chosen.y], "special": is_special})
	_spawn_dynamic_weed_node(wid, chosen, is_special)
	_refresh_world()
	return true

func _place_lantern(object: Dictionary) -> void:
	var site_id := str(object.get("id", ""))
	if site_id in GameState.decorations:
		GameState.notice.emit("A lantern already glows here.")
		return
	if GameState.place_decoration(site_id):
		player.play_action("pickup", object.position)
		AudioManager.play_sfx("reward")
	_refresh_world()


func _find_world_object(object_id: String) -> Dictionary:
	for object in world_objects:
		if str(object.get("id", "")) == object_id:
			return object
	return {}

# --- World refresh -----------------------------------------------------

func _refresh_world() -> void:
	for object in world_objects:
		var kind := str(object.get("kind", ""))
		var object_id := str(object.get("id", ""))
		var visual = object.get("visual")
		match kind:
			"weed":
				var weed_active := _has_active_weed(object_id) if object_id.begins_with("dyn_weed_") else (object_id not in GameState.cleared_weeds)
				if is_instance_valid(visual):
					visual.visible = weed_active
				var weed_label = object.get("label")
				if is_instance_valid(weed_label) and not weed_active:
					weed_label.visible = false
			"stone":
				var stone_cleared := object_id in GameState.cleared_stones
				if is_instance_valid(visual):
					# Hide already-cleared stones on reload so they never reappear.
					visual.visible = not stone_cleared
				var blocker = object.get("blocker")
				if is_instance_valid(blocker):
					# StaticBody2D has no `disabled`; the collider's CollisionShape2D
					# is what toggles the physical presence of the stone.
					for sub in (blocker as Node).get_children():
						if sub is CollisionShape2D:
							(sub as CollisionShape2D).disabled = stone_cleared
			"water_station":
				if is_instance_valid(visual):
					visual.current_water = GameState.water_station_water
					visual.max_water = GameState.WATER_STATION_CAPACITY
			"memory":
				if is_instance_valid(visual):
					visual.visible = object_id not in GameState.found_memories
			"leaf_pile":
				if is_instance_valid(visual):
					visual.visible = not GameState.leaf_pile_picked(int(object_id.trim_prefix("leaf_pile_")))
			"decoration":
				if is_instance_valid(visual):
					var lantern: Sprite2D = visual.get_node_or_null("LanternGlow")
					if object_id in GameState.decorations:
						if lantern == null:
							lantern = Sprite2D.new()
							lantern.name = "LanternGlow"
							lantern.texture = LANTERN_TEXTURE
							lantern.scale = Vector2(1.25, 1.25)
							lantern.position = Vector2(0, -26)
							lantern.modulate = Color(1.0, 0.93, 0.62, 1.0)
							visual.add_child(lantern)
					else:
						if is_instance_valid(lantern):
							lantern.queue_free()
	if is_instance_valid(festival_arch_sprite):
		var arch_visible := GameState.festival_unlocked or ("festival_arch" in GameState.decorations)
		festival_arch_sprite.visible = arch_visible
		var arch_anchor := festival_arch_sprite.get_parent()
		if is_instance_valid(arch_anchor):
			for child in arch_anchor.get_children():
				if child is StaticBody2D:
					for sub in child.get_children():
						if sub is CollisionShape2D:
							(sub as CollisionShape2D).disabled = not arch_visible
	for npc in npc_visuals:
		if is_instance_valid(npc.get("sprite")):
			(npc.sprite as Sprite2D).visible = true

func _ready() -> void:
	y_sort_enabled = true
	player = $Player
	player.z_index = 0

	outdoor_world = Node2D.new()
	outdoor_world.name = "OutdoorWorld"
	outdoor_world.y_sort_enabled = true
	add_child(outdoor_world)
	player.reparent(outdoor_world)
	# Non-Y-sorted background layer at Y=0 so the ground/paths always render
	# BEHIND every Y-sorted gameplay prop (buildings, trees, player, etc.)
	# regardless of their world Y position.
	background_layer = Node2D.new()
	background_layer.name = "BackgroundLayer"
	background_layer.y_sort_enabled = false
	background_layer.z_index = -100
	outdoor_world.add_child(background_layer)
	# Interaction labels live on their own non-Y-sorted layer so characters
	# (and bed labels) can never cover an interaction name regardless of Y.
	world_labels = Node2D.new()
	world_labels.name = "WorldLabels"
	world_labels.y_sort_enabled = false
	world_labels.z_index = 100
	outdoor_world.add_child(world_labels)
	_build_world()

	_build_fade_overlay()

	hud = preload("res://scripts/ui/game_hud.gd").new()
	add_child(hud)
	hud.menu_requested.connect(_return_to_menu)
	hud.sleep_requested.connect(_sleep)
	hud.interact_requested.connect(_interact)

	GameState.state_changed.connect(_refresh_world)
	GameState.chapter_changed.connect(_on_chapter_changed)
	GameState.location_change_requested.connect(_on_location_change_requested)

# --- Detect mobile / touch device ---
	_viewport_size = get_viewport().size
	is_mobile = _viewport_size.x <= 960 or _viewport_size.y <= 600
	is_touch_device = false

	# Always enable touch on web builds (iOS Safari, Android Chrome, etc.)
	# UserAgent detection is unreliable; viewport size is a fallback only
	if OS.has_feature("web"):
		is_touch_device = true

	# Fallback: small viewport
	if not is_touch_device and is_mobile:
		is_touch_device = true

	# Enable touch controls on: web build OR small viewport
	_touch_enabled = is_touch_device or is_mobile

	# --- Detect gamepad / controller ---
	has_gamepad = Input.get_connected_joypads().size() > 0

	# --- Full screen for landscape on mobile ---
	if _touch_enabled and _viewport_size.x > _viewport_size.y:
		get_tree().root.fullscreen = true

	# --- Responsive camera zoom ---
	# With canvas_items stretch mode, viewport = window size.
	# Camera zoom scales how much of the world is visible.
	# Base design: 1280x720 at zoom 1.0.
	# On smaller screens, reduce zoom to show more of the world.
	var width_ratio := _viewport_size.x / 1280.0
	var height_ratio := _viewport_size.y / 720.0
	_camera_zoom = min(width_ratio, height_ratio, 1.0)
	if _touch_enabled:
		_camera_zoom = max(_camera_zoom, 0.55)  # Don't zoom out too far on mobile
	_player_zoom_update()

	get_viewport().size_changed.connect(_on_viewport_resized)

	if GameState.current_location != "garden" and INTERIOR_SCENES.has(GameState.current_location):
		_enter_building_immediate(GameState.current_location, GameState.player_position)
	else:
		GameState.current_location = "garden"
		player.global_position = GameState.player_position
		player.set_camera_bounds(Rect2i(0, 0, 1920, 1280))
		AudioManager.play_music("festival" if GameState.chapter_index >= 7 else "garden")

	_refresh_world()

	if _touch_enabled:
		_setup_touch_controls()
		_setup_orientation_overlay()

	if GameState.is_new_game_launch:
		GameState.is_new_game_launch = false
		var chapter: Dictionary = GameState.current_chapter()
		hud.show_dialogue(
			"Grandpa's Letter",
			"Dear gardener,\n\nIf you have come back to the old garden, perhaps you can help it bloom once more. Explore the paths, clear the wild weeds, and visit your neighbors at the Market and Flower Shop.\n\nThe farmhouse, shed, and greenhouse doors are open to you.\n\nWith love,\nGrandpa\n\n" + str(chapter.get("intro", "")),
			"res://assets/characters/grandfather/grandfather.svg"
		)

func _build_fade_overlay() -> void:
	fade_layer = CanvasLayer.new()
	fade_layer.layer = 50
	add_child(fade_layer)
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0.08, 0.12, 0.09, 0.0)
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade_rect)

func _player_zoom_update() -> void:
	if is_instance_valid(player):
		var cam := player.get_node_or_null("Camera2D")
		if is_instance_valid(cam):
			cam.zoom = Vector2(_camera_zoom, _camera_zoom)
			cam.offset = Vector2.ZERO

func _on_viewport_resized() -> void:
	_viewport_size = get_viewport().size
	var width_ratio := _viewport_size.x / 1280.0
	var height_ratio := _viewport_size.y / 720.0
	_camera_zoom = min(width_ratio, height_ratio, 1.0)
	if _touch_enabled:
		_camera_zoom = max(_camera_zoom, 0.55)
	_player_zoom_update()
	_update_orientation_overlay_visibility()
	_reposition_touch_controls()

	# --- Full screen for landscape on mobile ---
	if _touch_enabled and _viewport_size.x > _viewport_size.y:
		get_tree().root.fullscreen = true

func _request_landscape_orientation() -> void:
	if not _touch_enabled:
		return
	# Request landscape via JavaScript Screen Orientation API (Web only)
	if OS.has_feature("web"):
		var js := Engine.get_singleton("JavaScript")
		if js != null:
			js.eval('''
				if (typeof screen !== 'undefined' && screen.orientation) {
					screen.orientation.lock("landscape").catch(function() {});
				}
			''')

func _request_fullscreen() -> void:
	# Request fullscreen via JavaScript Fullscreen API (Web only)
	# Must be called from a user gesture event
	if OS.has_feature("web"):
		var js := Engine.get_singleton("JavaScript")
		if js != null:
			js.eval('''
				if (typeof document !== "undefined" && document.documentElement) {
					var el = document.documentElement;
					if (el.requestFullscreen) {
						el.requestFullscreen().catch(function() {});
					} else if (el.webkitRequestFullscreen) {
						el.webkitRequestFullscreen().catch(function() {});
					}
				}
			''')
	get_tree().root.fullscreen = true

func _setup_orientation_overlay() -> void:
	orientation_overlay = Control.new()
	orientation_overlay.name = "OrientationOverlay"
	orientation_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	orientation_overlay.visible = false
	orientation_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(orientation_overlay)

	# Darkened background behind the overlay message
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.08, 0.06, 0.85)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	orientation_overlay.add_child(bg)

	var container := VBoxContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	orientation_overlay.add_child(container)

	var icon := Label.new()
	icon.text = "⟲"
	icon.add_theme_font_size_override("font_size", 72)
	icon.add_theme_color_override("font_color", Color("#d4c5a8"))
	container.add_child(icon)

	var msg := Label.new()
	msg.text = "Please rotate your device to landscape"
	msg.add_theme_font_size_override("font_size", 20)
	msg.add_theme_color_override("font_color", Color("#ffffff"))
	container.add_child(msg)

	var sub := Label.new()
	sub.text = "Landscape mode is required to play Garden of Memories"
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color("#aaaaaa"))
	container.add_child(sub)

	_update_orientation_overlay_visibility()

func _update_orientation_overlay_visibility() -> void:
	if not is_instance_valid(orientation_overlay):
		return
	var is_landscape := _viewport_size.x > _viewport_size.y
	if _touch_enabled and not is_landscape:
		orientation_overlay.visible = true
	else:
		orientation_overlay.visible = false

func _setup_touch_controls() -> void:
	_request_landscape_orientation()

	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 60
	add_child(ui_layer)

	var touch_container := Control.new()
	touch_container.name = "TouchControls"
	touch_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_container.mouse_filter = Control.MOUSE_FILTER_PASS
	ui_layer.add_child(touch_container)

	# --- Left side: Virtual joystick (bigger for mobile) ---
	var joystick_size := 160.0
	var joystick_bg := Control.new()
	joystick_bg.name = "JoystickBG"
	joystick_bg.size = Vector2(joystick_size, joystick_size)
	joystick_bg.position = Vector2(80, _viewport_size.y - 80 - joystick_size)
	joystick_bg.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)

	# Visible circular joystick base
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.15, 0.2, 0.18, 0.7)
	bg_style.border_width = Vector2(2, 2)
	bg_style.border_color = Color(0.4, 0.5, 0.45, 0.9)
	bg_style.corner_radius_top_left = joystick_size * 0.5
	bg_style.corner_radius_top_right = joystick_size * 0.5
	bg_style.corner_radius_bottom_left = joystick_size * 0.5
	bg_style.corner_radius_bottom_right = joystick_size * 0.5
	joystick_bg.add_theme_stylebox_override("normal", bg_style)
	touch_container.add_child(joystick_bg)
	joystick_bg_node = joystick_bg

	var joystick := Control.new()
	joystick.name = "Joystick"
	joystick.size = Vector2(joystick_size, joystick_size)
	joystick.position = Vector2(80, _viewport_size.y - 80 - joystick_size)
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.mouse_filter = Control.MOUSE_FILTER_PASS
	touch_joystick = joystick
	touch_container.add_child(joystick)

	var knob := Control.new()
	knob.name = "JoystickKnob"
	knob.size = Vector2(70, 70)
	knob.position = Vector2(45, 45)

	# Visible circular joystick thumb
	var knob_style := StyleBoxFlat.new()
	knob_style.bg_color = Color(0.9, 0.9, 0.9, 0.8)
	knob_style.border_width = Vector2(2, 2)
	knob_style.border_color = Color(1, 1, 1, 1.0)
	knob_style.corner_radius_top_left = 35
	knob_style.corner_radius_top_right = 35
	knob_style.corner_radius_bottom_left = 35
	knob_style.corner_radius_bottom_right = 35
	knob.add_theme_stylebox_override("normal", knob_style)
	touch_joystick.add_child(knob)
	joystick_knob = knob

	joystick_center = Vector2(joystick_size * 0.5, joystick_size * 0.5)

	# --- Right side: Action buttons ---
	var btn_size := 80.0
	var btn_margin := 30.0
	var btn_y_start := _viewport_size.y - btn_margin - btn_size

	# Primary action button (Claim rewards / Planting / Buy / Interact)
	var primary_btn := _make_touch_button("ACT", Vector2(_viewport_size.x - btn_margin - btn_size, btn_y_start))
	primary_btn.modulate = Color(0.2, 0.6, 0.3, 0.8)
	touch_container.add_child(primary_btn)
	touch_action_buttons.append(primary_btn)
	primary_btn_node = primary_btn

	# Secondary action button (Interact / Talk / Use)
	var secondary_btn := _make_touch_button("E", Vector2(_viewport_size.x - btn_margin - btn_size, btn_y_start - btn_size - 20))
	secondary_btn.modulate = Color(0.6, 0.5, 0.2, 0.8)
	touch_container.add_child(secondary_btn)
	touch_action_buttons.append(secondary_btn)
	interact_btn_node = secondary_btn

	# Menu button
	var menu_btn := _make_touch_button("MENU", Vector2(_viewport_size.x - btn_margin - btn_size, btn_y_start - (btn_size + 20) * 2))
	menu_btn.modulate = Color(0.4, 0.4, 0.6, 0.8)
	touch_container.add_child(menu_btn)
	touch_action_buttons.append(menu_btn)
	menu_btn_node = menu_btn

	# Connect touch input
	_setup_touch_input(touch_container)

	# --- Mobile settings button ---
	if _touch_enabled:
		_setup_mobile_settings()

func _make_touch_button(label: String, pos: Vector2) -> Control:
	var btn := Control.new()
	btn.size = Vector2(70, 70)
	btn.position = pos
	btn.mouse_filter = Control.MOUSE_FILTER_STOP

	# Visible circular button background
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.3, 0.25, 0.85)
	style.border_width = Vector2(2, 2)
	style.border_color = Color(0.5, 0.6, 0.5, 1.0)
	style.corner_radius_top_left = 35
	style.corner_radius_top_right = 35
	style.corner_radius_bottom_left = 35
	style.corner_radius_bottom_right = 35
	btn.add_theme_stylebox_override("normal", style)

	var pressed_style := StyleBoxFlat.new()
	pressed_style.bg_color = Color(0.3, 0.45, 0.35, 1.0)
	pressed_style.border_width = Vector2(2, 2)
	pressed_style.border_color = Color(0.8, 0.9, 0.8, 1.0)
	pressed_style.corner_radius_top_left = 35
	pressed_style.corner_radius_top_right = 35
	pressed_style.corner_radius_bottom_left = 35
	pressed_style.corner_radius_bottom_right = 35
	btn.add_theme_stylebox_override("pressed", pressed_style)

	var label_node := Label.new()
	label_node.text = label
	label_node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label_node.add_theme_font_size_override("font_size", 24)
	label_node.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(label_node)

	return btn

func _setup_mobile_settings() -> void:
	# Create mobile settings panel for landscape setup and control options
	mobile_settings_panel = Control.new()
	mobile_settings_panel.name = "MobileSettingsPanel"
	mobile_settings_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	mobile_settings_panel.size = Vector2(500, 400)
	mobile_settings_panel.position = Vector2(_viewport_size.x * 0.5 - 250, _viewport_size.y * 0.5 - 200)
	mobile_settings_panel.modulate = Color(0.1, 0.15, 0.12, 0.95)
	mobile_settings_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	mobile_settings_panel.visible = false
	add_child(mobile_settings_panel)

	var title := Label.new()
	title.text = "Mobile Settings"
	title.position = Vector2(150, 30)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	mobile_settings_panel.add_child(title)

	# Landscape mode toggle
	var landscape_label := Label.new()
	landscape_label.text = "Landscape Mode"
	landscape_label.position = Vector2(50, 90)
	landscape_label.add_theme_font_size_override("font_size", 18)
	landscape_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9, 1))
	mobile_settings_panel.add_child(landscape_label)

	var landscape_btn := Button.new()
	landscape_btn.text = "Lock Landscape"
	landscape_btn.size = Vector2(200, 40)
	landscape_btn.position = Vector2(250, 80)
	landscape_btn.pressed.connect(func():
		if OS.has_feature("web"):
			var js := Engine.get_singleton("JavaScript")
			if js != null:
				js.eval('''
					if (typeof screen !== "undefined" && screen.orientation) {
						screen.orientation.lock("landscape").catch(function() {});
					}
				''')
		get_tree().root.fullscreen = true
		_hide_mobile_settings()
	)
	mobile_settings_panel.add_child(landscape_btn)

	# Fullscreen toggle
	var fs_label := Label.new()
	fs_label.text = "Fullscreen"
	fs_label.position = Vector2(50, 140)
	fs_label.add_theme_font_size_override("font_size", 18)
	fs_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9, 1))
	mobile_settings_panel.add_child(fs_label)

	var fs_btn := Button.new()
	fs_btn.text = "Fullscreen On" if get_tree().root.fullscreen else "Fullscreen Off"
	fs_btn.size = Vector2(200, 40)
	fs_btn.position = Vector2(250, 130)
	fs_btn.pressed.connect(func():
		get_tree().root.fullscreen = not get_tree().root.fullscreen
		fs_btn.text = "Fullscreen On" if get_tree().root.fullscreen else "Fullscreen Off"
	)
	mobile_settings_panel.add_child(fs_btn)

	# Control sensitivity
	var sens_label := Label.new()
	sens_label.text = "Joystick Sensitivity"
	sens_label.position = Vector2(50, 190)
	sens_label.add_theme_font_size_override("font_size", 18)
	sens_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9, 1))
	mobile_settings_panel.add_child(sens_label)

	var sens_slider := HSlider.new()
	sens_slider.size = Vector2(200, 30)
	sens_slider.position = Vector2(250, 185)
	sens_slider.min_value = 0.1
	sens_slider.max_value = 0.9
	sens_slider.value = gamepad_deadzone
	sens_slider.value_changed.connect(func(val):
		gamepad_deadzone = val
	)
	mobile_settings_panel.add_child(sens_slider)

	# Close button
	var close_btn := Button.new()
	close_btn.text = "Close"
	close_btn.size = Vector2(120, 40)
	close_btn.position = Vector2(190, 340)
	close_btn.pressed.connect(_hide_mobile_settings)
	mobile_settings_panel.add_child(close_btn)

func _show_mobile_settings() -> void:
	if is_instance_valid(mobile_settings_panel):
		mobile_settings_visible = true
		mobile_settings_panel.visible = true

func _hide_mobile_settings() -> void:
	if is_instance_valid(mobile_settings_panel):
		mobile_settings_visible = false
		mobile_settings_panel.visible = false

func _setup_touch_input(container: Control) -> void:
	# Store container reference for touch handling
	pass

func _toggle_touch_visibility(visible: bool) -> void:
	# Find the touch controls CanvasLayer and show/hide it
	for child in get_children():
		if child is CanvasLayer and child.layer == 60:
			child.visible = visible
			return
	# Fallback: check if touch_container exists
	if is_instance_valid(touch_joystick):
		touch_joystick.visible = visible

func _update_touch_controls(delta: float) -> void:
	# If gamepad is connected and no touch input is active, use controller
	if has_gamepad and not joystick_active:
		var pad_id := Input.get_connected_joypads()[0]
		var gx := Input.get_joy_axis(pad_id, JOY_AXIS_LEFT_X)
		var gy := Input.get_joy_axis(pad_id, JOY_AXIS_LEFT_Y)
		if absf(gx) < gamepad_deadzone:
			gx = 0.0
		if absf(gy) < gamepad_deadzone:
			gy = 0.0
		var dir := Vector2(gx, gy)
		if dir.length_squared() > 0.001:
			dir = dir.normalized()
			player_movement_input(dir)
		else:
			player_movement_input(Vector2.ZERO)
		return

	if not _touch_enabled or not is_instance_valid(touch_joystick):
		return

	var cam := player.get_node_or_null("Camera2D")
	var cam_zoom := 1.0
	if is_instance_valid(cam):
		cam_zoom = cam.zoom.x

	var move_dir := Vector2.ZERO

	if joystick_active and joystick_direction.length() > 0:
		move_dir = joystick_direction
		if is_instance_valid(cam):
			# Apply camera zoom to movement
			pass

	player_movement_input(move_dir)

func player_movement_input(dir: Vector2) -> void:
	if not is_instance_valid(player):
		return
	if dir.length() > 0:
		dir = dir.normalized()
		# Store for player._physics_process to use
		player.movement_locked = false
	else:
		player.movement_locked = true

	# Face toward movement direction
	if dir.length() > 0.01:
		player.face_toward(player.global_position + dir * 100.0)

	# Set touch direction on player for physics processing
	if is_instance_valid(player):
		player.touch_move_direction = dir

func _process(delta: float) -> void:
	anim_clock += delta

	# --- Gamepad connection monitoring ---
	var pads := Input.get_connected_joypads()
	var gamepad_connected := pads.size() > 0
	if gamepad_connected != has_gamepad:
		has_gamepad = gamepad_connected
		if has_gamepad and _touch_enabled:
			# Hide touch controls when gamepad is connected
			_touch_enabled = false
			_toggle_touch_visibility(false)
		elif not has_gamepad and is_mobile:
			# Restore touch controls when gamepad disconnects
			_touch_enabled = true
			_toggle_touch_visibility(true)

	if is_instance_valid(creek_ripples):
		creek_ripples.position.x = 960.0 + sin(anim_clock * 1.1) * 18.0
		creek_ripples.modulate.a = 0.65 + sin(anim_clock * 2.2) * 0.15

	for npc in npc_visuals:
		if is_instance_valid(npc.sprite):
			var phase := float(npc.phase)
			var step_tick := int(anim_clock * 2.4 + phase) % 2
			npc.sprite.texture = npc.walk_tex if step_tick == 1 else npc.idle_tex
			npc.sprite.position.y = -24.0 + sin(anim_clock * 2.5 + phase) * 1.4

	if not is_instance_valid(player):
		return
	var modal_blocking: bool = is_instance_valid(hud) and hud.is_modal_open()
	player.movement_locked = modal_blocking or is_transitioning or is_refilling_creek

	# Sync touch control visibility with modal state so dialogue/menus stay clickable
	if _touch_enabled and is_instance_valid(hud):
		if modal_blocking != _modal_was_open:
			_modal_was_open = modal_blocking
			_toggle_touch_visibility(not modal_blocking)

	if modal_blocking or is_transitioning:
		return

	GameState.set_player_position(player.global_position)
	if GameState.current_location == "garden":
		_check_landmarks()

	autosave_clock += delta
	if autosave_clock >= 8.0:
		autosave_clock = 0.0
		GameState.save_game()

	_update_interaction_hint()

	if _touch_enabled:
		_update_touch_controls(delta)

func _unhandled_input(event: InputEvent) -> void:
	if is_transitioning:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key_ev := event as InputEventKey
		if key_ev.keycode == KEY_ESCAPE:
			if is_instance_valid(hud) and hud.is_modal_open():
				hud._close_modal()
			elif is_instance_valid(hud):
				hud.open_pause_menu()
			get_viewport().set_input_as_handled()
			return
		if is_instance_valid(hud) and hud.is_modal_open():
			return
		if key_ev.keycode >= KEY_1 and key_ev.keycode <= KEY_8:
			var slot_idx := key_ev.keycode - KEY_1
			if GameState.equip_tool_by_slot(slot_idx):
				AudioManager.play_sfx("interact")
			get_viewport().set_input_as_handled()
			return
		if key_ev.keycode == KEY_Q:
			if GameState.cycle_selected_seed(1):
				AudioManager.play_sfx("interact")
			get_viewport().set_input_as_handled()
			return
	if is_instance_valid(hud) and hud.is_modal_open():
		return
	if event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			if GameState.cycle_equipped_tool(-1):
				AudioManager.play_sfx("ui_hover")
			get_viewport().set_input_as_handled()
			return
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if GameState.cycle_equipped_tool(1):
				AudioManager.play_sfx("ui_hover")
			get_viewport().set_input_as_handled()
			return
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			_interact_at_world_click(get_global_mouse_position())
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("interact"):
		_interact()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var hud_key := (event as InputEventKey).keycode
		if hud_key == KEY_M:
			if is_instance_valid(hud):
				hud.open_map()
			get_viewport().set_input_as_handled()

	# --- Touch controls ---
	if _touch_enabled and event is InputEventScreenTouch:
		_handle_touch_event(event as InputEventScreenTouch)
		return
	if _touch_enabled and event is InputEventScreenDrag:
		_handle_touch_drag(event as InputEventScreenDrag)
		return
	if _touch_enabled and event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
		return
	if _touch_enabled and event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)
		return

func _interact_at_world_click(click_pos: Vector2) -> void:
	if is_transitioning or is_refilling_creek:
		return
	var is_gh := GameState.current_location == "greenhouse" and is_instance_valid(active_interior)
	var nodes: Array = active_interior.indoor_plots if is_gh else plot_nodes
	for i in range(nodes.size()):
		var p_node: Node2D = nodes[i]
		if is_instance_valid(p_node) and click_pos.distance_to(p_node.global_position) <= 52.0:
			if player.global_position.distance_to(p_node.global_position) <= 102.0:
				_use_plot(i, is_gh)
				return
	_interact()

func _handle_touch_event(event: InputEventScreenTouch) -> void:
	if not _touch_enabled:
		return
	var pos: Vector2 = event.position
	var pressed: bool = event.pressed

	# Auto-request fullscreen on first user gesture (browser requirement)
	if pressed and not _first_touch_done:
		_first_touch_done = true
		_request_fullscreen()

	# Check joystick area
	if is_instance_valid(touch_joystick):
		var joy_global: Vector2 = touch_joystick.global_position
		var joy_size: Vector2 = touch_joystick.size
		var in_joystick: bool = pos.x >= joy_global.x and pos.x <= joy_global.x + joy_size.x and pos.y >= joy_global.y and pos.y <= joy_global.y + joy_size.y

		if pressed and in_joystick:
			joystick_active = true
			joystick_center = Vector2(joy_global.x + joy_size.x * 0.5, joy_global.y + joy_size.y * 0.5)
			_update_joystick_knob(pos)
		elif not pressed and joystick_active:
			joystick_active = false
			joystick_direction = Vector2.ZERO
			_reset_joystick_knob()

	# Check action buttons
	if pressed:
		# Debounce interact button to prevent accidental repeated activation
		var now: float = Time.get_ticks_msec() / 1000.0
		if now - _last_interact_time < _interact_debounce:
			return
		for btn in touch_action_buttons:
			if is_instance_valid(btn):
				var btn_global: Vector2 = btn.global_position
				var btn_size: Vector2 = btn.size
				if pos.x >= btn_global.x and pos.x <= btn_global.x + btn_size.x and pos.y >= btn_global.y and pos.y <= btn_global.y + btn_size.y:
					_last_interact_time = now
					_handle_touch_button(btn)
					break

func _handle_touch_drag(event: InputEventScreenDrag) -> void:
	if not _touch_enabled or not joystick_active:
		return
	_update_joystick_knob(event.position)

func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if not _touch_enabled:
		return
	var pos: Vector2 = event.position
	var pressed: bool = event.pressed

	if pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# Auto-request fullscreen on first user gesture (browser requirement)
		if not _first_touch_done:
			_first_touch_done = true
			_request_fullscreen()
		# Debounce interact button
		var now: float = Time.get_ticks_msec() / 1000.0
		if now - _last_interact_time < _interact_debounce:
			return
		# Check joystick area
		if is_instance_valid(touch_joystick):
			var joy_global: Vector2 = touch_joystick.global_position
			var joy_size: Vector2 = touch_joystick.size
			var in_joystick: bool = pos.x >= joy_global.x and pos.x <= joy_global.x + joy_size.x and pos.y >= joy_global.y and pos.y <= joy_global.y + joy_size.y
			if in_joystick:
				joystick_active = true
				joystick_center = Vector2(joy_global.x + joy_size.x * 0.5, joy_global.y + joy_size.y * 0.5)
				_update_joystick_knob(pos)
		# Check action buttons
		for btn in touch_action_buttons:
			if is_instance_valid(btn):
				var btn_global: Vector2 = btn.global_position
				var btn_size: Vector2 = btn.size
				if pos.x >= btn_global.x and pos.x <= btn_global.x + btn_size.x and pos.y >= btn_global.y and pos.y <= btn_global.y + btn_size.y:
					_last_interact_time = now
					_handle_touch_button(btn)
					break
	elif not pressed and event.button_index == MOUSE_BUTTON_LEFT:
		joystick_active = false
		joystick_direction = Vector2.ZERO
		_reset_joystick_knob()

func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if not _touch_enabled or not joystick_active:
		return
	_update_joystick_knob(event.position)

func _update_joystick_knob(pos: Vector2) -> void:
	if not is_instance_valid(joystick_knob):
		return
	var offset := pos - joystick_center
	var distance := offset.length()
	var max_distance := 50.0
	if distance > max_distance:
		offset = offset.normalized() * max_distance
	# Knob position relative to joystick node (center at 80,80, knob is 70x70 so half is 35)
	joystick_knob.position = Vector2(45, 45) + offset
	joystick_direction = offset / max_distance

func _reset_joystick_knob() -> void:
	if is_instance_valid(joystick_knob):
		joystick_knob.position = Vector2(45, 45)
	joystick_direction = Vector2.ZERO

func _reposition_touch_controls() -> void:
	if not _touch_enabled:
		return
	if is_instance_valid(joystick_bg_node):
		joystick_bg_node.position = Vector2(80, _viewport_size.y - 80 - 160)
	if is_instance_valid(touch_joystick):
		touch_joystick.position = Vector2(80, _viewport_size.y - 80 - 160)
		joystick_center = Vector2(160, _viewport_size.y - 80 - 80)
	if is_instance_valid(primary_btn_node):
		primary_btn_node.position = Vector2(_viewport_size.x - 110, _viewport_size.y - 110)
	if is_instance_valid(secondary_btn_node):
		secondary_btn_node.position = Vector2(_viewport_size.x - 110, _viewport_size.y - 210)
	if is_instance_valid(menu_btn_node):
		menu_btn_node.position = Vector2(_viewport_size.x - 110, _viewport_size.y - 310)

func _handle_touch_button(btn: Control) -> void:
	if not is_instance_valid(btn):
		return
	var children := btn.get_children()
	if children.size() > 0:
		var label := children[0]
		if label is Label:
			var txt: String = label.text
			if txt == "E":
				_interact()
			elif txt == "ACT":
				_trigger_primary_action()
			elif txt == "MENU":
				if is_instance_valid(hud) and hud.is_modal_open():
					hud._close_modal()
				elif is_instance_valid(hud):
					hud.open_pause_menu()

func _trigger_primary_action() -> void:
	# Use equipped tool or interact
	_interact()

func _build_world() -> void:
	var bg := Sprite2D.new()
	bg.texture = GARDEN_TEXTURE
	bg.position = Vector2(960, 640)
	bg.z_index = -30
	background_layer.add_child(bg)

	var paths := Sprite2D.new()
	paths.texture = PATH_TEXTURE
	paths.position = Vector2(960, 640)
	paths.z_index = -20
	background_layer.add_child(paths)

	# Animated water surface + ambient vegetation sway (visual only).
	world_fx = preload("res://scripts/world/world_fx.gd").new()
	world_fx.name = "WorldFx"
	outdoor_world.add_child(world_fx)
	world_fx.set_creek_frame(Vector2(0, 20), Vector2(1920, 250))

	# Northern creek
	var creek := Sprite2D.new()
	creek.texture = CREEK_TEXTURE
	creek.position = Vector2(960, 145)
	creek.z_index = -18
	outdoor_world.add_child(creek)

	creek_ripples = Sprite2D.new()
	creek_ripples.texture = CREEK_RIPPLE_TEXTURE
	creek_ripples.position = Vector2(960, 145)
	creek_ripples.z_index = -17
	outdoor_world.add_child(creek_ripples)

	# Vegetation is drawn above the paths but below every sorted prop.
	vegetation_layer = Node2D.new()
	vegetation_layer.name = "Vegetation"
	vegetation_layer.z_index = -12
	outdoor_world.add_child(vegetation_layer)

	# Riverside entrance environment (dirt pathway + wooden river stairs +
	# collection landing), drawn once at world coordinates. Static dressing
	# on the vegetation layer; fences/colliders added in the bank dressing.
	var creek_env := CREEK_ENV_SCRIPT.new() as Node2D
	creek_env.name = "CreekEnvironment"
	vegetation_layer.add_child(creek_env)

	# Keep the full creek impassable now that its decorative bridge is removed.
	_add_blocker(Vector2(960, 148), Vector2(1920, 90))

	# Single designated creek refill point on the wooden river-stairs
	# landing (see CreekEnvironment). The dirt pathway and the one fence
	# opening lead straight here; collection anywhere else along the bank
	# is intentionally not offered.
	for cx in [960]:
		world_objects.append({
			"kind": "creek",
			"id": "creek_" + str(cx),
			"position": Vector2(cx, 218),
			"name": "Northern Creek",
			"visual": null,
			"label": null
		})

	# 5 Enterable Buildings (visual + solid footprint + interactive entrance door)
	# Collision boxes match the solid WALLS (not the roof/eaves overhang) so the
	# player can walk right up to the side of each house; bottoms stay just below doors.
	_add_building("farmhouse", "Farmhouse", FARMHOUSE_TEXTURE, Vector2(320, 395), Vector2(320, 416), Vector2(228, 124), Vector2(320, 498))
	_add_building("flower_shop", "Flower Shop", FLOWER_SHOP_TEXTURE, Vector2(270, 745), Vector2(270, 765), Vector2(196, 102), Vector2(270, 836))
	_add_building("greenhouse", "Greenhouse", GREENHOUSE_TEXTURE, Vector2(1360, 305), Vector2(1360, 324), Vector2(220, 104), Vector2(1360, 396))
	_add_building("shed", "Storage Shed", SHED_TEXTURE, Vector2(1620, 505), Vector2(1620, 532), Vector2(160, 128), Vector2(1620, 616))
	_add_building("market", "Village Market", MARKET_TEXTURE, Vector2(1530, 800), Vector2(1530, 822), Vector2(212, 106), Vector2(1530, 895))

	# Water Station (compact, near beds 2-3 court) — matches garden bed wood material
	var water_station := WATER_STATION_SCENE.instantiate() as Node2D
	water_station.name = "WaterStation"
	water_station.position = Vector2(827, 470)
	water_station.z_index = 0
	water_station.current_water = GameState.water_station_water
	water_station.max_water = GameState.WATER_STATION_CAPACITY
	outdoor_world.add_child(water_station)
	# Collision blocker for water station barrel (solid part).
	# Barrel visual spans ~x:789-865, y:434-497. Block the barrel but leave front (y>500) accessible for interaction.
	_add_blocker(Vector2(827, 468), Vector2(76, 56))
	world_objects.append({
		"kind": "water_station",
		"id": "water_station_main",
		"name": "Water Station",
		"position": Vector2(827, 505),
		"visual": water_station,
		"label": null
	})

	# Varied Orchard & Decorative Trees
	_add_tree(APPLE_TREE_TEX, Vector2(140, 410), 0.78)
	_add_tree(APPLE_TREE_TEX, Vector2(1140, 290), 0.72)
	_add_tree(APPLE_TREE_TEX, Vector2(1785, 740), 0.76)
	_add_tree(PEAR_TREE_TEX, Vector2(465, 310), 0.72)
	_add_tree(PEAR_TREE_TEX, Vector2(1700, 360), 0.74)
	_add_tree(PEAR_TREE_TEX, Vector2(155, 1080), 0.75)
	_add_tree(FLOWER_TREE_TEX, Vector2(150, 910), 0.78)
	_add_tree(FLOWER_TREE_TEX, Vector2(1420, 660), 0.74)
	_add_tree(PINE_TREE_TEX, Vector2(90, 300), 0.74)
	_add_tree(PINE_TREE_TEX, Vector2(1825, 295), 0.74)
	_add_tree(PINE_TREE_TEX, Vector2(1820, 1070), 0.76)

	# Decorative Bushes, Rocks, Benches & Perimeter Fences
	for pos in [Vector2(215, 480), Vector2(455, 505), Vector2(1255, 385), Vector2(1500, 368)]:
		_add_prop_with_collider(BUSH_FLOWER_TEX, pos, 0.72, Vector2(40, 22))
	for pos in [Vector2(185, 780), Vector2(360, 780), Vector2(1690, 860), Vector2(1420, 835), Vector2(1070, 95)]:
		_add_prop_with_collider(BUSH_GREEN_TEX, pos, 0.74, Vector2(40, 22))
	var rock_positions := [Vector2(340, 220), Vector2(675, 222), Vector2(1290, 220), Vector2(1620, 225), Vector2(485, 945), Vector2(1090, 930)]
	for i in range(rock_positions.size()):
		_add_stone(rock_positions[i], "stone_%d" % i, 0.68)

	_add_prop_with_collider(BENCH_TEX, Vector2(270, 995), 0.85, Vector2(78, 20))
	_add_prop_with_collider(BENCH_TEX, Vector2(1338, 706), 0.85, Vector2(78, 20))

	for fx in [120, 240, 1680, 1800]:
		_add_prop_with_collider(FENCE_H_TEX, Vector2(fx, 1170), 0.90, Vector2(105, 16))
	for fx in [540, 660, 780, 900, 1020, 1140]:
		_add_prop_with_collider(FENCE_H_TEX, Vector2(fx, 1170), 0.90, Vector2(105, 16))

	# Side fences so the garden feels enclosed without walling the player in.
	for fy in [700, 830, 960]:
		_add_prop_with_collider(FENCE_V_TEX, Vector2(36, fy), 0.86, Vector2(16, 96))
		_add_prop_with_collider(FENCE_V_TEX, Vector2(1884, fy), 0.86, Vector2(16, 96))

	# Garden dressing: signpost, compost bin, trellis, birch. (The decorative
	# spare wheelbarrow beside the greenhouse was removed by request.)
	_add_prop_with_collider(SIGN_TEX, Vector2(540, 905), 0.92, Vector2(20, 18))
	_add_prop_with_collider(COMPOST_TEX, Vector2(1185, 968), 0.94, Vector2(60, 26))
	_add_prop_with_collider(TRELLIS_TEX, Vector2(505, 660), 0.92, Vector2(60, 22))
	_add_tree(TREE_BIRCH_TEX, Vector2(700, 1118), 0.70)
	_add_tree(TREE_BIRCH_TEX, Vector2(1580, 1118), 0.68)

	# Ground vegetation (deterministic; never on paths, beds or buildings).
	_scatter_vegetation()

	# Festival Arch (appears when unlocked in Mission 20)
	# Base-anchored wrapper so the arch sorts by its feet, not its centre.
	var arch_anchor := Node2D.new()
	arch_anchor.name = "FestivalArch"
	arch_anchor.position = Vector2(1220, 580)
	outdoor_world.add_child(arch_anchor)
	festival_arch_sprite = Sprite2D.new()
	festival_arch_sprite.texture = ARCH_TEXTURE
	festival_arch_sprite.position = Vector2(0, -float(ARCH_TEXTURE.get_height()) * 0.5)
	festival_arch_sprite.visible = GameState.festival_unlocked or ("festival_arch" in GameState.decorations)
	arch_anchor.add_child(festival_arch_sprite)
	for post_x in [-57.0, 57.0]:
		var post_body := StaticBody2D.new()
		post_body.position = Vector2(post_x, 0.0)
		var post_col := CollisionShape2D.new()
		var post_shape := RectangleShape2D.new()
		post_shape.size = Vector2(18, 22)
		post_col.shape = post_shape
		post_col.disabled = not festival_arch_sprite.visible
		post_body.add_child(post_col)
		arch_anchor.add_child(post_body)

	# Outdoor Garden Beds
	for i in range(mini(GameState.plots.size(), PLOT_POSITIONS.size())):
		_add_plot(i)

	# Daily village chore: fallen-leaf piles on the farmhouse lawn. Gather
	# them by hand, then turn them in to Eli for coins (once per day).
	var pile_positions := [Vector2(285, 545), Vector2(375, 580), Vector2(465, 550)]
	for pile_i in range(GameState.LEAF_CHORE_PILE_COUNT):
		var pile_pos: Vector2 = pile_positions[pile_i]
		var pile_sprite := Sprite2D.new()
		pile_sprite.name = "LeafPile" + str(pile_i)
		pile_sprite.texture = VEG_LEAVES
		pile_sprite.position = pile_pos
		pile_sprite.scale = Vector2(1.15, 1.15)
		outdoor_world.add_child(pile_sprite)
		var pile_label := _world_label("Fallen Leaves", pile_pos + Vector2(-75, -64))
		world_objects.append({
			"kind": "leaf_pile",
			"id": "leaf_pile_" + str(pile_i),
			"name": "Fallen Leaves",
			"position": pile_pos,
			"visual": pile_sprite,
			"label": pile_label
		})

	# Weeds (6 patches, Mission 2 requires 3)
	_add_interactable("weed", "north_weeds", Vector2(420, 445), WEED_TEXTURE, 0.85, "Wild Weeds")
	_add_interactable("weed", "path_weeds", Vector2(545, 445), WEED_TEXTURE, 0.85, "Wild Weeds")
	_add_interactable("weed", "tree_weeds", Vector2(1070, 438), WEED_TEXTURE, 0.85, "Wild Weeds")
	_add_interactable("weed", "flower_weeds", Vector2(425, 735), WEED_TEXTURE, 0.82, "Wild Weeds")
	_add_interactable("weed", "east_weeds", Vector2(1150, 860), WEED_TEXTURE, 0.82, "Wild Weeds")
	_add_interactable("weed", "south_weeds", Vector2(835, 965), WEED_TEXTURE, 0.82, "Wild Weeds")
	_restore_dynamic_weeds()
	_setup_weed_spawner()

	# Keepsake Memories (3 outdoors + 1 in Farmhouse — 4 total, Mission 22
	# asks for 3 so any three of them complete the collection).
	_add_interactable("memory", "photograph", Vector2(470, 248), MEMORY_TEXTURE, 0.88, "Faded Photograph")
	_add_interactable("memory", "pressed_rose", Vector2(205, 960), MEMORY_TEXTURE, 0.88, "Pressed Rose")
	_add_interactable("memory", "wooden_bird", Vector2(1660, 680), MEMORY_TEXTURE, 0.88, "Carved Wooden Bird")

	# 4 Distinct NPCs. Villagers are placed around the edges of their square
	# so the walkable centre (and the player's approach) stays clear.
	_add_npc("rowan", "Elder Rowan", Vector2(1128, 742),
		preload("res://assets/characters/villagers/elder_rowan.svg"),
		preload("res://assets/characters/villagers/elder_rowan_walk.svg"))
	_add_npc("tessa", "Tessa · Flower Seller", Vector2(356, 892),
		preload("res://assets/characters/villagers/tessa_flower_seller.svg"),
		preload("res://assets/characters/villagers/tessa_walk.svg"))
	_add_npc("eli", "Eli · Farmer", Vector2(1135, 438),
		preload("res://assets/characters/villagers/farmer_eli.svg"),
		preload("res://assets/characters/villagers/farmer_eli_walk.svg"))
	_add_npc("mara", "Mara · Market Vendor", Vector2(1436, 948),
		preload("res://assets/characters/villagers/mara.svg"),
		preload("res://assets/characters/villagers/mara_walk.svg"))

	# --- Plaza dressing: a cobbled ring with a flower bed, purely decorative ---
	_add_plaza_dressing()

	_build_boundaries()


## Village gathering plaza: a paved cobble disc with a kerb and border
## flowers. Purely decorative  -  no colliders, so the plaza stays walkable.
func _add_plaza_dressing() -> void:
	if not is_instance_valid(vegetation_layer):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x5EED
	var center := Vector2(1224, 708)
	var radius := Vector2(104.0, 66.0)

	# --- Paved disc: one baked cobble texture, not loose rock sprites ---
	var paving := Node2D.new()
	paving.name = "PlazaPaving"
	vegetation_layer.add_child(paving)

	var disc := Sprite2D.new()
	disc.texture = PLAZA_COBBLE_TEX
	disc.position = center
	disc.scale = Vector2((radius.x * 2.0 + 26.0) / 256.0, (radius.y * 2.0 + 20.0) / 176.0)
	paving.add_child(disc)

	# Border flowers just outside the kerb (kept off the main avenues).
	for i in range(16):
		var angle := TAU * (float(i) + 0.5) / 16.0
		var p := center + Vector2(cos(angle) * (radius.x + 22.0), sin(angle) * (radius.y + 20.0))
		if _scatter_blocked(p):
			continue
		var flower := Sprite2D.new()
		flower.texture = VEG_CLOVER
		flower.position = p
		flower.scale = Vector2.ONE * rng.randf_range(0.6, 0.85)
		flower.flip_h = rng.randf() < 0.5
		paving.add_child(flower)
		if is_instance_valid(world_fx):
			world_fx.add_sway(flower, 0.03, rng.randf_range(0.9, 1.4), rng.randf() * TAU)

	# Creekside dressing: reeds and pebbles along the south bank path.
	var bank := Node2D.new()
	bank.name = "CreekDressing"
	vegetation_layer.add_child(bank)
	for x in [360.0, 430.0, 690.0, 880.0, 1040.0, 1240.0, 1330.0, 1600.0]:
		var reed := Sprite2D.new()
		reed.texture = VEG_TUFT_TALL
		reed.position = Vector2(x, 246.0)
		reed.scale = Vector2(1.15, 1.05)
		reed.modulate = Color(0.88, 0.95, 0.82, 0.95)
		bank.add_child(reed)
		if is_instance_valid(world_fx):
			world_fx.add_sway(reed, 0.04, 1.2, rng.randf() * TAU)
		var pebble := Sprite2D.new()
		pebble.texture = VEG_ROCK_SMALL
		pebble.position = Vector2(x + 26.0, 252.0)
		pebble.scale = Vector2.ONE * rng.randf_range(0.35, 0.5)
		bank.add_child(pebble)

	# Riverside fences along the south bank (existing fence_h texture, same
	# scale as the perimeter fences). Runs stop at the river-stairs opening
	# (x893-1027) so the pathway, stairs and landing stay clear; long thin
	# blockers make the solid runs impassable while the opening stays open.
	for fx in [48.0, 160.0, 272.0, 384.0, 496.0, 608.0, 720.0, 832.0, 1088.0, 1200.0, 1312.0, 1424.0, 1536.0, 1648.0, 1760.0, 1872.0]:
		var fence := Sprite2D.new()
		fence.texture = FENCE_H_TEX
		fence.position = Vector2(fx, 246)
		fence.scale = Vector2(0.9, 0.9)
		bank.add_child(fence)
	_add_blocker(Vector2(446, 250), Vector2(892, 18))  # west fence run: x0-892
	_add_blocker(Vector2(1474, 250), Vector2(892, 18))  # east fence run: x1028-1920

	# The former west-bank collection platform (790,246) was replaced by the
	# CreekEnvironment river stairs/landing at the x=960 entrance above.

func _add_building(building_id: String, caption: String, texture: Texture2D, visual_at: Vector2, collision_at: Vector2, collision_size: Vector2, door_at: Vector2) -> void:
	var base_y := collision_at.y + collision_size.y * 0.5
	var anchor := Node2D.new()
	anchor.position = Vector2(visual_at.x, base_y)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = Vector2(0, visual_at.y - base_y)
	anchor.add_child(sprite)
	outdoor_world.add_child(anchor)
	if is_instance_valid(world_fx):
		world_fx.add_contact_shadow(anchor, Vector2(0, 6), Vector2(collision_size.x * 1.5, 54), 0.7)
	_add_blocker(collision_at, collision_size)

	var label := _world_label(caption, visual_at + Vector2(-75, -132))
	world_objects.append({
		"kind": "door",
		"id": building_id,
		"caption": caption,
		"name": caption,
		"position": door_at,
		"visual": anchor,
		"label": label
	})

func _add_tree(texture: Texture2D, base_at: Vector2, scale_value: float) -> void:
	var anchor := Node2D.new()
	anchor.position = base_at
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.scale = Vector2.ONE * scale_value
	sprite.position.y = -float(texture.get_height()) * scale_value * 0.45
	anchor.add_child(sprite)
	outdoor_world.add_child(anchor)
	# Collider proportional to visual trunk + lower canopy (texture width ~200-236, trunk ~14-20 at scale 1.0)
	var tex_w: int = texture.get_width()
	var tex_width: float = float(tex_w)
	var trunk_width_calc: float = tex_width * scale_value * 0.22
	var trunk_width: float = max(40.0, trunk_width_calc)
	var trunk_height: float = 36.0
	_add_blocker(base_at + Vector2(0, -4), Vector2(trunk_width, trunk_height))
	if is_instance_valid(world_fx):
		world_fx.add_sway(sprite, 0.006, 0.75, randf() * TAU)


## Deterministic decorative scatter. Nothing here registers colliders or
## touches gameplay state; it exists purely so the meadow never reads as a
## flat green sheet. Placement avoids paths, beds and building footprints.
func _scatter_vegetation() -> void:
	if not is_instance_valid(vegetation_layer):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 0xC0FFEE
	var placed := 0
	var attempts := 0
	while placed < 420 and attempts < 4000:
		attempts += 1
		var p := Vector2(rng.randf_range(24.0, 1896.0), rng.randf_range(210.0, 1256.0))
		if _scatter_blocked(p):
			continue
		var roll := rng.randf()
		var tex: Texture2D = VEG_TUFT_SMALL
		var sc := rng.randf_range(0.55, 1.05)
		var sway := 0.02
		if roll > 0.86:
			tex = VEG_TUFT_TALL
			sc = rng.randf_range(0.5, 0.9)
			sway = 0.035
		elif roll > 0.78:
			tex = VEG_CLOVER
			sc = rng.randf_range(0.6, 1.0)
		elif roll > 0.72:
			tex = VEG_LEAVES
			sc = rng.randf_range(0.5, 0.9)
		elif roll > 0.69:
			tex = VEG_ROCK_SMALL
			sc = rng.randf_range(0.5, 0.85)
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.position = p
		spr.scale = Vector2.ONE * sc
		spr.flip_h = rng.randf() < 0.5
		spr.modulate = Color(1, 1, 1, rng.randf_range(0.72, 1.0))
		vegetation_layer.add_child(spr)
		if is_instance_valid(world_fx) and tex != VEG_ROCK_SMALL:
			world_fx.add_sway(spr, sway, rng.randf_range(0.7, 1.5), rng.randf() * TAU)
		placed += 1


func _scatter_blocked(p: Vector2) -> bool:
	for rect in NO_SCATTER_RECTS:
		if rect.has_point(p):
			return true
	for segment in NO_SCATTER_PATHS:
		var a: Vector2 = segment[0]
		var b: Vector2 = segment[1]
		if _distance_to_segment(p, a, b) < 52.0:
			return true
	return false


func _distance_to_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var length_sq := ab.length_squared()
	if length_sq < 0.001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / length_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)

func _add_prop_with_collider(texture: Texture2D, base_at: Vector2, scale_value: float, col_size: Vector2) -> void:
	var anchor := Node2D.new()
	anchor.position = base_at
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.scale = Vector2.ONE * scale_value
	sprite.position.y = -float(texture.get_height()) * scale_value * 0.35
	anchor.add_child(sprite)
	outdoor_world.add_child(anchor)
	if is_instance_valid(world_fx):
		world_fx.add_contact_shadow(anchor, Vector2(0, 2), Vector2(col_size.x * 1.7, 26), 0.55)
	_add_blocker(base_at, col_size)

## A removable decorative stone (the round gray rock). Interactable with the
## Garden Shovel: removes it once and grants a fixed coin reward, recorded in
## cleared_stones so the reward can never be claimed twice or respawn.
func _add_stone(at: Vector2, stone_id: String, scale_value: float) -> void:
	var anchor := Node2D.new()
	anchor.name = "Stone_" + stone_id
	anchor.position = at
	var sprite := Sprite2D.new()
	sprite.texture = ROCK_TEX
	sprite.scale = Vector2.ONE * scale_value
	sprite.position.y = -float(ROCK_TEX.get_height()) * scale_value * 0.45
	anchor.add_child(sprite)
	outdoor_world.add_child(anchor)
	if is_instance_valid(world_fx):
		world_fx.add_contact_shadow(anchor, Vector2(0, 4), Vector2(44, 18), 0.45)
	var blocker := _add_blocker(at, Vector2(38, 22))
	var label := _world_label("Gray Stone", at + Vector2(-60, -52))
	world_objects.append({
		"kind": "stone",
		"id": stone_id,
		"name": "Gray Stone",
		"position": at,
		"visual": anchor,
		"label": label,
		"blocker": blocker
	})

func _add_plot(index: int) -> void:
	if index < 0 or index >= PLOT_POSITIONS.size():
		return
	var plot := PLOT_SCENE.instantiate() as Node2D
	plot.position = PLOT_POSITIONS[index]
	plot.z_index = 0
	plot.set("plot_index", index)
	plot.set("is_greenhouse", false)
	# The Water Station sits beside the top-right bed; nudge just that label so
	# the station's sign never covers the bed's text.
	plot.set("label_offset", LABEL_OFFSETS.get(index, Vector2.ZERO))
	outdoor_world.add_child(plot)
	plot_nodes.append(plot)

func _add_interactable(kind: String, object_id: String, at: Vector2, texture: Texture2D, scale_val: float, caption: String) -> void:
	# Base-anchored so the item Y-sorts by its feet (consistent with every
	# other world prop), instead of sorting by the sprite's centre.
	var anchor := Node2D.new()
	anchor.position = at
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.scale = Vector2.ONE * scale_val
	sprite.position.y = -float(texture.get_height()) * scale_val * 0.42
	anchor.add_child(sprite)
	outdoor_world.add_child(anchor)
	if is_instance_valid(world_fx):
		world_fx.add_contact_shadow(anchor, Vector2(0, 0), Vector2(46, 20), 0.42)
	var label := _world_label(caption, at + Vector2(-75, -46))
	world_objects.append({"kind": kind, "id": object_id, "name": caption, "position": at, "visual": anchor, "label": label})

func _find_memory(memory_id: String) -> void:
	var already_found := memory_id in GameState.found_memories
	if not already_found:
		GameState.collect_memory(memory_id)
	hud.show_dialogue("A Garden Keepsake", str(memory_titles.get(memory_id, "A cherished memory from Grandpa's garden.")), "res://assets/characters/grandfather/grandfather.svg")

func _talk_to_npc(npc_id: String) -> void:
	# Daily fallen-leaf chore with Eli takes priority over his other offers.
	if npc_id == "eli":
		if GameState.turn_in_leaf_chore():
			AudioManager.play_sfx("quest")
			hud.show_dialogue("Eli", "Well swept! Those leaves will mulch the orchard nicely. Here are %d coins for your help  -  fresh piles gather overnight, so there's always work tomorrow." % GameState.LEAF_CHORE_REWARD_COINS, "res://assets/characters/villagers/farmer_eli.svg")
			return
		GameState.talk_to("eli")
		if GameState.leaf_chore_claimed_today():
			hud.show_dialogue("Eli", "Thanks again for today's leaves  -  the yard looks tidy. Fresh leaves gather overnight, so check back tomorrow morning.", "res://assets/characters/villagers/farmer_eli.svg")
		elif GameState.leaf_chore_collected_count() > 0:
			hud.show_dialogue("Eli", "You're gathering the fallen leaves  -  %d of %d so far. Bring the rest here when the yard is clear!" % [GameState.leaf_chore_collected_count(), GameState.LEAF_CHORE_PILE_COUNT], "res://assets/characters/villagers/farmer_eli.svg")
		else:
			hud.show_dialogue("Eli", "Morning! Yesterday's leaves cover the farmhouse lawn south of the house. Gather 3 piles by hand and bring them to me  -  I'll pay %d coins for a tidy yard." % GameState.LEAF_CHORE_REWARD_COINS, "res://assets/characters/villagers/farmer_eli.svg")
		return

	# Check villager requests first when eligible
	if npc_id == "mara" and GameState.mission_index >= 7 and "mara" not in GameState.completed_requests:
		if GameState.fulfill_villager_request("mara"):
			AudioManager.play_sfx("quest")
			hud.show_dialogue("Mara", "Fresh strawberries! Thank you so much  -  here is 30 coins for your trouble. The festival baskets will be wonderful!", "res://assets/characters/villagers/mara.svg")
			return
		elif GameState.mission_index >= 7:
			GameState.talk_to("mara")
			hud.show_dialogue("Mara", "Could you bring me 2 strawberries when you harvest some? I'll gladly pay 30 coins and prepare festival baskets!", "res://assets/characters/villagers/mara.svg")
			return

	if npc_id == "tessa" and GameState.mission_index >= 7 and "tessa" not in GameState.completed_requests:
		if GameState.fulfill_villager_request("tessa"):
			AudioManager.play_sfx("quest")
			hud.show_dialogue("Tessa", "What a gorgeous red rose! Here is 35 coins  -  it will be the centerpiece of the flower display.", "res://assets/characters/villagers/tessa_flower_seller.svg")
			return
		elif GameState.mission_index >= 7:
			GameState.talk_to("tessa")
			hud.show_dialogue("Tessa", "I'm looking for 1 fresh rose for a village bouquet. Bring one by whenever you grow it and I'll reward you with 35 coins!", "res://assets/characters/villagers/tessa_flower_seller.svg")
			return

	if npc_id == "eli" and GameState.mission_index >= 7 and "eli" not in GameState.completed_requests:
		if GameState.fulfill_villager_request("eli"):
			AudioManager.play_sfx("quest")
			hud.show_dialogue("Eli", "Hearty potatoes! Just what I needed for the harvest stew. Take these 30 coins!", "res://assets/characters/villagers/farmer_eli.svg")
			return
		elif GameState.mission_index >= 7:
			GameState.talk_to("eli")
			hud.show_dialogue("Eli", "If you grow 2 potatoes, bring them over  -  I'm making stew for the village and will gladly pay 30 coins!", "res://assets/characters/villagers/farmer_eli.svg")
			return

	GameState.talk_to(npc_id)
	var texts := {
		"mara": "Welcome! Step inside the Village Market anytime to buy seeds or sell your fresh harvest and cooked dishes.",
		"rowan": "The garden keeps our finest memories. Take your time exploring the creek, greenhouse, and farmhouse.",
		"eli": "Collect creek water in your bucket, then pour it into the Water Station beside the garden. Draw from the station with your Watering Can. Watered crops grow overnight when you sleep.",
		"tessa": "Come visit my Flower Shop in the southwest courtyard! Sunflowers and roses bring warmth to every corner."
	}
	if str(GameState.current_mission().get("id", "")) == "m24_market_boom" and npc_id == "rowan":
		texts["rowan"] = "Look at the glowing lanterns and flowers! The Grand Garden Festival has begun  -  claim your final mission reward!"
	var portraits := {
		"mara": "res://assets/characters/villagers/mara.svg",
		"rowan": "res://assets/characters/villagers/elder_rowan.svg",
		"eli": "res://assets/characters/villagers/farmer_eli.svg",
		"tessa": "res://assets/characters/villagers/tessa_flower_seller.svg"
	}
	hud.show_dialogue(str(npc_id).capitalize(), str(texts.get(npc_id, "The villager smiles warmly.")), str(portraits.get(npc_id, "")))

# --- Building Enter / Exit Transitions ---

func _on_location_change_requested(target_location: String) -> void:
	if target_location == "garden":
		exit_to_garden()
	elif INTERIOR_SCENES.has(target_location):
		enter_building(target_location)

func enter_building(building_id: String) -> void:
	if is_transitioning or not INTERIOR_SCENES.has(building_id):
		return
	if GameState.current_location == "garden":
		GameState.outdoor_position = player.global_position
	is_transitioning = true
	AudioManager.play_sfx("door")
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, 0.18)
	await tween.finished
	_enter_building_immediate(building_id, Vector2.ZERO)
	var tween_in := create_tween()
	tween_in.tween_property(fade_rect, "color:a", 0.0, 0.18)
	await tween_in.finished
	is_transitioning = false

func _enter_building_immediate(building_id: String, override_pos: Vector2) -> void:
	if player.get_parent() == outdoor_world:
		player.reparent(self)
	if outdoor_world.get_parent() == self:
		remove_child(outdoor_world)
	if is_instance_valid(active_interior):
		active_interior.queue_free()
		active_interior = null

	var scene := load(INTERIOR_SCENES[building_id]) as PackedScene
	active_interior = scene.instantiate() as InteriorRoom
	add_child(active_interior)
	move_child(active_interior, 0)
	player.reparent(active_interior)

	GameState.current_location = building_id
	var target_pos := override_pos if override_pos != Vector2.ZERO else active_interior.spawn_position
	player.global_position = target_pos
	GameState.player_position = target_pos
	_apply_room_camera_bounds(active_interior.room_size)
	GameState.mark_building_visited(building_id)
	AudioManager.play_music("interior")
	GameState.save_game()
	_refresh_world()

func exit_to_garden() -> void:
	if is_transitioning or GameState.current_location == "garden":
		return
	is_transitioning = true
	AudioManager.play_sfx("door")
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, 0.18)
	await tween.finished
	_exit_to_garden_immediate()
	var tween_in := create_tween()
	tween_in.tween_property(fade_rect, "color:a", 0.0, 0.18)
	await tween_in.finished
	is_transitioning = false

func _exit_to_garden_immediate() -> void:
	if is_instance_valid(active_interior):
		if player.get_parent() == active_interior:
			player.reparent(self)
		active_interior.queue_free()
		active_interior = null
	if outdoor_world.get_parent() != self:
		add_child(outdoor_world)
		move_child(outdoor_world, 0)
	if player.get_parent() != outdoor_world:
		player.reparent(outdoor_world)
	GameState.current_location = "garden"
	player.global_position = GameState.outdoor_position
	GameState.player_position = GameState.outdoor_position
	player.set_camera_bounds(Rect2i(0, 0, 1920, 1280))
	AudioManager.play_music("festival" if GameState.chapter_index >= 7 else "garden")
	GameState.save_game()
	_refresh_world()

func _apply_room_camera_bounds(room_size: Vector2) -> void:
	var left := mini(0, int((room_size.x - 1280.0) * 0.5))
	var right := maxi(int(room_size.x), int((room_size.x + 1280.0) * 0.5))
	var top := mini(0, int((room_size.y - 720.0) * 0.5))
	var bottom := maxi(int(room_size.y), int((room_size.y + 720.0) * 0.5))
	player.set_camera_bounds(Rect2i(left, top, right - left, bottom - top))

func _sleep() -> void:
	GameState.advance_day()
	regrow_weeds_on_new_day()
	GameState.save_game()

func _on_chapter_changed(index: int) -> void:
	if GameState.current_location == "garden":
		AudioManager.play_music("festival" if index >= 7 else "garden")

func _return_to_menu() -> void:
	GameState.set_player_position(player.global_position)
	GameState.save_game()
	get_tree().change_scene_to_file(MENU_SCENE)

func _exit_tree() -> void:
	if is_instance_valid(outdoor_world) and outdoor_world.get_parent() == null:
		outdoor_world.free()
