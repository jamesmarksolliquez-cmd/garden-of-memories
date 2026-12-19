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
	Vector2(610, 520), Vector2(760, 520), Vector2(910, 520), Vector2(1060, 520),
	Vector2(610, 655), Vector2(760, 655), Vector2(910, 655), Vector2(1060, 655),
	Vector2(610, 790), Vector2(760, 790), Vector2(910, 790), Vector2(1060, 790)
]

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
const BARROW_PROP_TEX: Texture2D = preload("res://assets/environment/decorations/wheelbarrow_prop.svg")
const FENCE_V_TEX: Texture2D = preload("res://assets/environment/fences/fence_v.svg")

# Areas where grass/flowers must never sprout.
const NO_SCATTER_RECTS := [
	Rect2(520, 440, 620, 440),   # central planting court
	Rect2(180, 300, 300, 230),   # farmhouse footprint + porch
	Rect2(170, 650, 210, 200),   # flower shop footprint
	Rect2(1250, 200, 240, 230),  # greenhouse footprint
	Rect2(1530, 400, 190, 200),  # storage shed footprint
	Rect2(1420, 690, 230, 220),  # market footprint
	Rect2(1130, 620, 200, 180),  # gathering plaza
]

# Paths (segment pairs) — vegetation keeps a margin from them.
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
	{"id": "creek_bank", "name": "Northern Creek", "pos": Vector2(820, 255)},
	{"id": "garden_court", "name": "Central Planting Beds", "pos": Vector2(835, 590)},
	{"id": "flower_court", "name": "Flower Court", "pos": Vector2(290, 940)},
	{"id": "gathering_plaza", "name": "Village Gathering Plaza", "pos": Vector2(1220, 710)}
]

var outdoor_world: Node2D
var active_interior: InteriorRoom
var creek_ripples: Sprite2D
var festival_arch_sprite: Sprite2D
var world_fx: Node2D
var vegetation_layer: Node2D
var _scatter_blockers: Array[Rect2] = []

var plot_nodes: Array[Node2D] = []
var world_objects: Array[Dictionary] = []
var npc_visuals: Array[Dictionary] = []

var player: CharacterBody2D
var hud: CanvasLayer
var fade_layer: CanvasLayer
var fade_rect: ColorRect

var nearest_object: Dictionary = {}
var memory_titles := {
	"photograph": "A faded photograph of Grandpa and neighbors",
	"pressed_rose": "A pressed red rose",
	"wooden_bird": "A carved wooden bird",
	"grandpa_trowel": "Grandpa's old trowel"
}

func _ready() -> void:
	y_sort_enabled = true
	player = $Player
	player.z_index = 0

	outdoor_world = Node2D.new()
	outdoor_world.name = "OutdoorWorld"
	outdoor_world.y_sort_enabled = true
	add_child(outdoor_world)
	player.reparent(outdoor_world)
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

	if GameState.current_location != "garden" and INTERIOR_SCENES.has(GameState.current_location):
		_enter_building_immediate(GameState.current_location, GameState.player_position)
	else:
		GameState.current_location = "garden"
		player.global_position = GameState.player_position
		player.set_camera_bounds(Rect2i(0, 0, 1920, 1280))
		AudioManager.play_music("festival" if GameState.chapter_index >= 7 else "garden")

	_refresh_world()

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

func _process(delta: float) -> void:
	anim_clock += delta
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
