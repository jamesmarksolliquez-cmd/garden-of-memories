extends Node

signal state_changed
signal notice(message: String)
signal chapter_changed(chapter_index: int)
signal story_finished
signal level_up(level: int)
signal mission_ready_to_claim(mission: Dictionary)
signal mission_claimed(mission: Dictionary)
signal location_change_requested(target_location: String)

const CROP_DATA_PATH := "res://data/crops/crops.json"
const STORY_DATA_PATH := "res://data/quests/story_chapters.json"
const MISSION_DATA_PATH := "res://data/quests/missions.json"
const RECIPE_DATA_PATH := "res://data/items/recipes.json"

const BASE_PLOT_COUNT := 8
const EXPANDED_PLOT_COUNT := 4
const GREENHOUSE_PLOT_COUNT := 4
const MAX_WATER := 10
const WATER_STATION_CAPACITY := 50
const STARTING_COINS := 0
const GREENHOUSE_RESTORE_COST := 220
const GARDEN_EXPANSION_COST := 180
const WEED_REWARD_MIN := 2
const WEED_REWARD_MAX := 4
const SPECIAL_WEED_REWARD_MIN := 5
const SPECIAL_WEED_REWARD_MAX := 8
const STONE_REWARD_COINS := 10

const SHOP_ITEMS := {
	"memory_lantern": {"name": "Memory Lantern", "cost": 45, "description": "Warm garden lantern that lights paths at dusk."},
	"fertilizer": {"name": "Compost Fertilizer", "cost": 22, "description": "Adds one day of growth to a planted crop. Each bag is used once."},
	"watering_can": {"name": "Watering Can", "cost": 5, "description": "Water individual crops. Refill it at the Garden Water Station using water carried in your bucket."},
	"water_bucket": {"name": "Water Bucket", "cost": 10, "description": "Carry up to 10 units of creek water to the Garden Water Station."},
	"garden_shovel": {"name": "Garden Shovel", "cost": 30, "description": "Clear wild weeds for coins and dig newly opened garden soil."},
	"hand_trowel": {"name": "Hand Trowel", "cost": 15, "description": "Plant selected seeds in prepared garden beds."},
	"garden_rake": {"name": "Garden Rake", "cost": 30, "description": "Rake and refresh soil after a crop has been harvested."},
	"garden_gloves": {"name": "Gardening Gloves", "cost": 25, "description": "Cosmetic garden gloves. Wear them from the Wardrobe; they do not occupy a tool slot."},
	"plant_pot": {"name": "Terracotta Plant Pot", "cost": 10, "description": "Place a pot on an empty bed. Only small crops (carrots, lettuce, berries, tomatoes...) thrive in pots, and they grow a little slower."},
	"harvest_basket": {"name": "Harvest Basket", "cost": 20, "description": "Collect a mature crop safely into your inventory. Carries up to 10 kg of produce."},
	"basket_upgrade_1": {"name": "Reinforced Basket", "cost": 80, "description": "Sturdier weave: carry up to 16 kg of harvested produce."},
	"basket_upgrade_2": {"name": "Large Harvest Basket", "cost": 180, "description": "A big market basket: carry up to 24 kg of harvested produce."},
	"basket_upgrade_3": {"name": "Professional Harvest Carrier", "cost": 350, "description": "Pro-grade carrier with straps: carry up to 34 kg of harvested produce."},
	"wheelbarrow": {"name": "Garden Wheelbarrow", "cost": 140, "description": "Gather ripe crops from nearby beds in one trip."},
	"garden_storage_box": {"name": "Portable Garden Storage Box", "cost": 85, "description": "Open your farmhouse storage from the Inventory anywhere. Keep the box in your kit."}
}

const GARDEN_TOOL_IDS := ["watering_can", "water_bucket", "garden_shovel", "hand_trowel", "garden_rake", "harvest_basket", "wheelbarrow"]
const EQUIPPABLE_TOOL_IDS := ["watering_can", "water_bucket", "garden_shovel", "hand_trowel", "garden_rake", "harvest_basket", "wheelbarrow", "plant_pot", "fertilizer"]
const QUICK_TOOLBAR_SLOTS := ["water_bucket", "watering_can", "garden_shovel", "hand_trowel", "garden_rake", "fertilizer", "harvest_basket"]
const STARTER_EQUIPMENT := {"watering_can": 1, "water_bucket": 1, "hand_trowel": 1, "harvest_basket": 1}
const DEFAULT_UNLOCKED_TOOLS := ["plant_pot", "fertilizer", "memory_lantern", "garden_gloves"]
const PROGRESSION_TOOLS := ["hand_trowel", "watering_can", "water_bucket", "harvest_basket", "garden_shovel", "garden_rake", "wheelbarrow", "garden_storage_box"]
# Basket carrying tiers (kg of harvested produce). Tier 0 is the free starter
# basket; upgrades are bought in order at the Market. Owning the Wheelbarrow
# multiplies the effective capacity (no separate inventory).
const BASKET_CAPACITIES_KG := [10.0, 16.0, 24.0, 34.0]
const WHEELBARROW_CAPACITY_MULTIPLIER := 2.5
# Daily village chore: gather fallen leaves for Eli (first-coins income).
const LEAF_CHORE_PILE_COUNT := 3
const LEAF_CHORE_REWARD_COINS := 15

const OUTFITS := {
	"sage": {"name": "Classic Sage", "tint": Color(1.0, 1.0, 1.0, 1.0)},
	"sunflower": {"name": "Sunny Straw", "tint": Color(1.08, 1.02, 0.86, 1.0)},
	"berry": {"name": "Berry Rose", "tint": Color(1.08, 0.90, 0.95, 1.0)},
	"sky": {"name": "Sky Denim", "tint": Color(0.88, 0.97, 1.08, 1.0)}
}

const LEGACY_ITEM_MAP := {
	"seed_carrot": "carrot_seed",
	"seed_tomato": "tomato_seed",
	"seed_potato": "potato_seed",
	"seed_strawberry": "strawberry_seed",
	"seed_sunflower": "sunflower_seed",
	"seed_rose": "rose_seed"
}

var crop_catalog: Dictionary = {}
var story_data: Dictionary = {}
var missions_data: Array = []
var recipes_data: Array = []

var coins := STARTING_COINS
var day := 1
var level := 1
var xp := 0
var chapter_index := 0
var mission_index := 0
var mission_progress: Array = []
var claimed_missions: Array[String] = []
var _notified_claim_ids: Array[String] = []

var inventory: Dictionary = {}
var storage: Dictionary = {}
var plots: Array[Dictionary] = []
var greenhouse_plots: Array[Dictionary] = []

var completed_chapters: Array[int] = []
var unlocked_memories: Array[String] = []
var unlocked_crops: Array[String] = ["carrot"]
var unlocked_tools: Array[String] = ["watering_can", "water_bucket", "hand_trowel", "harvest_basket", "plant_pot", "fertilizer", "memory_lantern", "garden_gloves"]
var decorations: Array[String] = []
var cleared_weeds: Array[String] = []
var active_weeds: Array[Dictionary] = []
var cleared_stones: Array[String] = []
var found_memories: Array[String] = []
var visited_buildings: Array[String] = []
var explored_landmarks: Array[String] = []
var talked_villagers: Array[String] = []
var completed_requests: Array[String] = []

var selected_seed := "carrot_seed"
var selected_tool := "hand_trowel"
var selected_outfit := "sage"
var garden_gloves_worn := false
var watering_can_water := MAX_WATER
var bucket_water := 0
var water_station_water := 0
var basket_tier := 0
var leaf_chore_day := -1
var leaf_chore_picked: Array[int] = []
var leaf_chore_claimed_day := -1

var current_location := "garden"
var outdoor_position := Vector2(320, 525)
var player_position := Vector2(320, 525)

var story_complete := false
var free_gardening := false
var is_new_game_launch := false
var garden_expanded := false
var greenhouse_restored := false
var decorations_unlocked := false
var festival_unlocked := false
var shed_pouch_collected := false

var daily_watered := 0
var daily_reward_day := 0
var wildflower_harvest_day := 0
var mara_request_done := false

var settings := {
	"music_volume": 0.75,
	"sfx_volume": 0.85,
	"master_volume": 0.8,
	"muted": false,
	"fullscreen": false,
	"display_mode": "windowed",
	"resolution": "1280x720",
	"vsync": true
}
var autosave_timer: Timer

func _ready() -> void:
	autosave_timer = Timer.new()
	autosave_timer.one_shot = true
	autosave_timer.wait_time = 0.8
	add_child(autosave_timer)
	autosave_timer.timeout.connect(save_game)
	state_changed.connect(_queue_autosave)
	crop_catalog = _load_json(CROP_DATA_PATH)
	story_data = _load_json(STORY_DATA_PATH)
	missions_data = _load_json(MISSION_DATA_PATH).get("missions", [])
	recipes_data = _load_json(RECIPE_DATA_PATH).get("recipes", [])
	var saved := SaveSystem.read_save()
	if not saved.is_empty():
		_apply_snapshot(saved)
	else:
		_reset_plots()
		_reset_greenhouse_plots()
		_reset_mission_progress()

func _queue_autosave() -> void:
	if is_instance_valid(autosave_timer):
		autosave_timer.start()

func _load_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Required game data could not be read: " + path)
		return {}
	var value: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if value is Dictionary:
		return value
	push_error("Game data is not valid JSON: " + path)
	return {}

func _reset_plots() -> void:
	plots.clear()
	for i in range(BASE_PLOT_COUNT + (EXPANDED_PLOT_COUNT if garden_expanded else 0)):
		var is_new_expansion_bed := garden_expanded and i >= BASE_PLOT_COUNT
		plots.append({"crop": "", "growth": 0, "watered": false, "prepared": not is_new_expansion_bed, "fresh_soil": is_new_expansion_bed, "potted": false})

func _reset_greenhouse_plots() -> void:
	greenhouse_plots.clear()
	for i in range(GREENHOUSE_PLOT_COUNT):
		greenhouse_plots.append({"crop": "", "growth": 0, "watered": false, "prepared": true, "potted": false})

func _reset_mission_progress() -> void:
	mission_progress.clear()
	for mission in missions_data:
		var counts: Array[int] = []
		for _obj in mission.get("objectives", []):
			counts.append(0)
		mission_progress.append(counts)

func start_new_game() -> void:
	var retained_settings := settings.duplicate(true)
	coins = STARTING_COINS
	day = 1
	level = 1
	xp = 0
	chapter_index = 0
	mission_index = 0
	claimed_missions.clear()
	_notified_claim_ids.clear()
	# Zero-start progression: a new game begins with no coins, no seeds and
	# NO equipment. The starter kit (trowel/can/bucket/basket) is granted by
	# the Mission 2 claim after the first seed purchase; the can starts empty
	# and is filled through the creek -> bucket -> station chain.
	# Existing saves are never touched by this (load path is separate).
	inventory = {}
	storage.clear()
	completed_chapters.clear()
	unlocked_memories.clear()
	unlocked_crops = ["carrot"]
	unlocked_tools.clear()
	for t in DEFAULT_UNLOCKED_TOOLS:
		unlocked_tools.append(t)
	decorations.clear()
	cleared_weeds.clear()
	active_weeds.clear()
	cleared_stones.clear()
	found_memories.clear()
	visited_buildings.clear()
	explored_landmarks.clear()
	talked_villagers.clear()
	completed_requests.clear()
	selected_seed = "carrot_seed"
	selected_tool = "none"
	selected_outfit = "sage"
	garden_gloves_worn = false
	watering_can_water = 0
	bucket_water = 0
	water_station_water = 0
	current_location = "garden"
	outdoor_position = Vector2(320, 525)
	player_position = Vector2(320, 525)
	story_complete = false
	free_gardening = false
	garden_expanded = false
	greenhouse_restored = false
	decorations_unlocked = false
	festival_unlocked = false
	shed_pouch_collected = false
	daily_watered = 0
	daily_reward_day = 0
	wildflower_harvest_day = 0
	basket_tier = 0
	leaf_chore_day = 1
	leaf_chore_picked = []
	leaf_chore_claimed_day = -1
	mara_request_done = false
	settings = {"music_volume": 0.75, "sfx_volume": 0.85, "fullscreen": false, "display_mode": "windowed", "resolution": "1280x720", "vsync": true}
	settings.merge(retained_settings, true)
	_reset_plots()
	_reset_greenhouse_plots()
	_reset_mission_progress()
	_apply_settings()
	is_new_game_launch = true
	save_game()
	chapter_changed.emit(chapter_index)
	state_changed.emit()
	notice.emit("Grandpa's garden is waiting for you.")

func continue_game() -> bool:
	var saved := SaveSystem.read_save()
	if saved.is_empty():
		return false
	_apply_snapshot(saved)
	is_new_game_launch = false
	state_changed.emit()
	return true

func save_game() -> bool:
	return SaveSystem.write_save(to_snapshot())

func to_snapshot() -> Dictionary:
	return {
		"_save_version": 2,
		"coins": coins,
		"day": day,
		"level": level,
		"xp": xp,
		"chapter_index": chapter_index,
		"mission_index": mission_index,
		"mission_progress": mission_progress,
		"claimed_missions": claimed_missions,
		"inventory": inventory,
		"storage": storage,
		"plots": plots,
		"greenhouse_plots": greenhouse_plots,
		"completed_chapters": completed_chapters,
		"unlocked_memories": unlocked_memories,
		"unlocked_crops": unlocked_crops,
		"unlocked_tools": unlocked_tools,
		"decorations": decorations,
		"cleared_weeds": cleared_weeds,
		"active_weeds": active_weeds,
		"cleared_stones": cleared_stones,
		"found_memories": found_memories,
		"visited_buildings": visited_buildings,
		"explored_landmarks": explored_landmarks,
		"talked_villagers": talked_villagers,
		"completed_requests": completed_requests,
		"daily_watered": daily_watered,
		"daily_reward_day": daily_reward_day,
		"wildflower_harvest_day": wildflower_harvest_day,
		"mara_request_done": mara_request_done,
		"selected_seed": selected_seed,
		"selected_tool": selected_tool,
		"selected_outfit": selected_outfit,
		"garden_gloves_worn": garden_gloves_worn,
		"watering_can_water": watering_can_water,
		"bucket_water": bucket_water,
		"water_station_water": water_station_water,
		"current_location": current_location,
		"outdoor_position": [outdoor_position.x, outdoor_position.y],
		"player_position": [player_position.x, player_position.y],
		"story_complete": story_complete,
		"free_gardening": free_gardening,
		"garden_expanded": garden_expanded,
		"greenhouse_restored": greenhouse_restored,
		"decorations_unlocked": decorations_unlocked,
		"festival_unlocked": festival_unlocked,
		"shed_pouch_collected": shed_pouch_collected,
		"basket_tier": basket_tier,
		"leaf_chore_day": leaf_chore_day,
		"leaf_chore_picked": leaf_chore_picked,
		"leaf_chore_claimed_day": leaf_chore_claimed_day,
		"settings": settings
	}

func _migrate_inventory(raw: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for key in raw.keys():
		var item_id := str(key)
		var mapped := str(LEGACY_ITEM_MAP.get(item_id, item_id))
		var qty := maxi(0, int(raw[key]))
		if qty > 0:
			result[mapped] = int(result.get(mapped, 0)) + qty
	return result

func _apply_snapshot(data: Dictionary) -> void:
	var save_version := int(data.get("_save_version", 1))
	coins = maxi(0, int(data.get("coins", 0)))
	day = maxi(1, int(data.get("day", 1)))
	level = maxi(1, int(data.get("level", 1)))
	xp = maxi(0, int(data.get("xp", 0)))
	chapter_index = clampi(int(data.get("chapter_index", 0)), 0, story_data.get("chapters", []).size())
	inventory = _migrate_inventory(data.get("inventory", {}))
	storage = _migrate_inventory(data.get("storage", {}))
	storage.erase("watering_can")
	garden_expanded = bool(data.get("garden_expanded", false))
	greenhouse_restored = bool(data.get("greenhouse_restored", false))
	decorations_unlocked = bool(data.get("decorations_unlocked", false))
	festival_unlocked = bool(data.get("festival_unlocked", false))
	shed_pouch_collected = bool(data.get("shed_pouch_collected", false))

	var saved_plots: Array = data.get("plots", [])
	_reset_plots()
	for i in range(mini(saved_plots.size(), plots.size())):
		if saved_plots[i] is Dictionary:
			plots[i] = saved_plots[i].duplicate(true)
			plots[i]["prepared"] = bool(plots[i].get("prepared", true))
			plots[i]["fresh_soil"] = bool(plots[i].get("fresh_soil", false))
			plots[i]["potted"] = bool(plots[i].get("potted", false))

	var saved_gh_plots: Array = data.get("greenhouse_plots", [])
	_reset_greenhouse_plots()
	for i in range(mini(saved_gh_plots.size(), greenhouse_plots.size())):
		if saved_gh_plots[i] is Dictionary:
			greenhouse_plots[i] = saved_gh_plots[i].duplicate(true)
			greenhouse_plots[i]["prepared"] = bool(greenhouse_plots[i].get("prepared", true))
			greenhouse_plots[i]["potted"] = bool(greenhouse_plots[i].get("potted", false))

	completed_chapters.clear()
	for value in data.get("completed_chapters", []):
		completed_chapters.append(int(value))
	unlocked_memories.clear()
	for value in data.get("unlocked_memories", []):
		unlocked_memories.append(str(value))
	unlocked_crops.clear()
	for value in data.get("unlocked_crops", ["carrot"]):
		unlocked_crops.append(str(value))
	if unlocked_crops.is_empty():
		unlocked_crops.append("carrot")
	decorations.clear()
	for value in data.get("decorations", []):
		decorations.append(str(value))
	cleared_weeds.clear()
	for value in data.get("cleared_weeds", []):
		cleared_weeds.append(str(value))
	cleared_stones.clear()
	for value in data.get("cleared_stones", []):
		cleared_stones.append(str(value))
	active_weeds.clear()
	for value in data.get("active_weeds", []):
		if value is Dictionary:
			active_weeds.append(value.duplicate(true))
	unlocked_tools.clear()
	if data.has("unlocked_tools") and data.get("unlocked_tools") is Array:
		for value in data.get("unlocked_tools", []):
			unlocked_tools.append(str(value))
	for t in DEFAULT_UNLOCKED_TOOLS:
		if t not in unlocked_tools:
			unlocked_tools.append(t)
	for t in PROGRESSION_TOOLS:
		if int(inventory.get(t, 0)) > 0 and t not in unlocked_tools:
			unlocked_tools.append(t)
	found_memories.clear()
	for value in data.get("found_memories", []):
		found_memories.append(str(value))
	visited_buildings.clear()
	for value in data.get("visited_buildings", []):
		visited_buildings.append(str(value))
	explored_landmarks.clear()
	for value in data.get("explored_landmarks", []):
		explored_landmarks.append(str(value))
	talked_villagers.clear()
	for value in data.get("talked_villagers", []):
		talked_villagers.append(str(value))
	completed_requests.clear()
	for value in data.get("completed_requests", []):
		completed_requests.append(str(value))
	mara_request_done = bool(data.get("mara_request_done", false))
	if mara_request_done and "mara" not in completed_requests:
		completed_requests.append("mara")

	var raw_selected := str(data.get("selected_seed", "carrot_seed"))
	selected_seed = normalize_seed_id(raw_selected)
	selected_outfit = str(data.get("selected_outfit", "sage"))
	if not OUTFITS.has(selected_outfit):
		selected_outfit = "sage"
	garden_gloves_worn = bool(data.get("garden_gloves_worn", false)) and int(inventory.get("garden_gloves", 0)) > 0
	watering_can_water = clampi(int(data.get("watering_can_water", 0)), 0, MAX_WATER)
	bucket_water = clampi(int(data.get("bucket_water", 0)), 0, MAX_WATER)
	water_station_water = clampi(int(data.get("water_station_water", 0)), 0, WATER_STATION_CAPACITY)

	current_location = str(data.get("current_location", "garden"))
	var saved_outdoor: Array = data.get("outdoor_position", [320.0, 525.0])
	if saved_outdoor.size() >= 2:
		outdoor_position = Vector2(clampf(float(saved_outdoor[0]), 32.0, 1888.0), clampf(float(saved_outdoor[1]), 48.0, 1240.0))
	var saved_position: Array = data.get("player_position", [320.0, 525.0])
	if saved_position.size() >= 2:
		player_position = Vector2(clampf(float(saved_position[0]), 32.0, 1888.0), clampf(float(saved_position[1]), 48.0, 1240.0))
	selected_tool = str(data.get("selected_tool", "none"))
	if selected_tool != "none" and (not can_equip_tool(selected_tool) or int(inventory.get(selected_tool, 0)) < 1):
		selected_tool = "none"

	story_complete = bool(data.get("story_complete", false))
	free_gardening = bool(data.get("free_gardening", false))
	# Older builds ended the story at Mission 20. Keep those saves in the
	# expanded mission sequence while retaining their already-unlocked festival.
	if story_complete and mission_index < missions_data.size():
		story_complete = false
	daily_watered = maxi(0, int(data.get("daily_watered", 0)))
	daily_reward_day = maxi(0, int(data.get("daily_reward_day", 0)))
	wildflower_harvest_day = maxi(0, int(data.get("wildflower_harvest_day", 0)))
	# Progression-overhaul fields: defaults keep older saves fully intact.
	basket_tier = clampi(int(data.get("basket_tier", 0)), 0, BASKET_CAPACITIES_KG.size() - 1)
	leaf_chore_day = int(data.get("leaf_chore_day", day))
	leaf_chore_picked = []
	for picked_value in data.get("leaf_chore_picked", []):
		leaf_chore_picked.append(int(picked_value))
	leaf_chore_claimed_day = int(data.get("leaf_chore_claimed_day", -1))

	var saved_settings: Dictionary = data.get("settings", {}).duplicate(true)
	settings = {"music_volume": 0.75, "sfx_volume": 0.85, "fullscreen": false, "display_mode": "windowed", "resolution": "1280x720", "vsync": true}
	settings.merge(saved_settings, true)

	_reset_mission_progress()
	claimed_missions.clear()
	_notified_claim_ids.clear()
	if save_version == 1 and not data.has("mission_index"):
		_migrate_v1_missions()
	else:
		mission_index = clampi(int(data.get("mission_index", 0)), 0, missions_data.size())
		for m_id in data.get("claimed_missions", []):
			claimed_missions.append(str(m_id))
			_notified_claim_ids.append(str(m_id))
		var saved_mp: Array = data.get("mission_progress", [])
		for m_i in range(mini(saved_mp.size(), mission_progress.size())):
			if saved_mp[m_i] is Array:
				for o_i in range(mini(saved_mp[m_i].size(), mission_progress[m_i].size())):
					mission_progress[m_i][o_i] = int(saved_mp[m_i][o_i])
	_apply_settings()

func _migrate_v1_missions() -> void:
	# Preserve progress from older v1 chapter saves safely without losing anything
	var chapter_to_mission := {0: 0, 1: 2, 2: 5, 3: 6, 4: 8, 5: 11, 6: 14, 7: 19, 8: 20}
	mission_index = clampi(int(chapter_to_mission.get(chapter_index, 0)), 0, missions_data.size())
	if story_complete:
		mission_index = mini(20, missions_data.size())
		story_complete = false
		free_gardening = true
	for i in range(mission_index):
		if i < missions_data.size():
			var m: Dictionary = missions_data[i]
			claimed_missions.append(str(m.id))
			_notified_claim_ids.append(str(m.id))
			for o_i in range(mission_progress[i].size()):
				mission_progress[i][o_i] = int(m.objectives[o_i].amount)
	if story_complete:
		mission_index = missions_data.size()
		decorations_unlocked = true
		festival_unlocked = true

# --- Crop & Item Helpers (Stable Identifiers) ---

func normalize_seed_id(seed_or_crop: String) -> String:
	var key := str(LEGACY_ITEM_MAP.get(seed_or_crop, seed_or_crop))
	if crop_catalog.has(key):
		return str(crop_catalog[key].seed_item)
	for crop_id in crop_catalog.keys():
		if str(crop_catalog[crop_id].get("seed_item", "")) == key:
			return key
	return "carrot_seed"

func crop_for_seed_item(seed_item_id: String) -> String:
	var key := str(LEGACY_ITEM_MAP.get(seed_item_id, seed_or_crop_key(seed_item_id)))
	for crop_id in crop_catalog.keys():
		if str(crop_catalog[crop_id].get("seed_item", "")) == key:
			return str(crop_id)
	if crop_catalog.has(seed_item_id):
		return seed_item_id
	return ""

func seed_or_crop_key(val: String) -> String:
	return val

func crop_for_harvest_item(item_id: String) -> String:
	for crop_id in crop_catalog.keys():
		if str(crop_catalog[crop_id].get("harvest_item", "")) == item_id:
			return str(crop_id)
	return ""

func selected_crop_id() -> String:
	var cid := crop_for_seed_item(selected_seed)
	return cid if not cid.is_empty() else "carrot"

func select_seed(seed_or_crop: String) -> bool:
	var requested_id := str(LEGACY_ITEM_MAP.get(seed_or_crop, seed_or_crop))
	if not crop_catalog.has(requested_id) and crop_for_seed_item(requested_id).is_empty():
		notice.emit("That is not a valid seed packet.")
		return false
	var seed_id := normalize_seed_id(seed_or_crop)
	var crop_id := crop_for_seed_item(seed_id)
	if crop_id.is_empty() or int(inventory.get(seed_id, 0)) < 1:
		notice.emit("You need at least one of those seeds to select it.")
		return false
	if crop_id not in unlocked_crops:
		notice.emit("That seed unlocks later in the story.")
		return false
	selected_seed = seed_id
	save_game()
	state_changed.emit()
	return true

func item_display_name(item_id: String) -> String:
	var seed_crop := crop_for_seed_item(item_id)
	if item_id.ends_with("_seed") and not seed_crop.is_empty():
		return str(crop_catalog[seed_crop].name) + " Seeds"
	if SHOP_ITEMS.has(item_id):
		return str(SHOP_ITEMS[item_id].name)
	if item_id == "watering_can":
		return "Watering Can"
	if item_id == "festival_arch":
		return "Grand Festival Arch"
	for r in recipes_data:
		if str(r.id) == item_id:
			return str(r.name)
	if crop_catalog.has(item_id):
		return str(crop_catalog[item_id].name)
	return item_id.replace("_", " ").capitalize()

func item_description(item_id: String) -> String:
	if SHOP_ITEMS.has(item_id):
		return str(SHOP_ITEMS[item_id].description)
	if item_id.ends_with("_seed"):
		return "Plant this seed in a prepared bed to grow %s." % item_display_name(item_id).trim_suffix(" Seeds")
	if not crop_for_harvest_item(item_id).is_empty():
		return "Freshly harvested produce. Sell it at the Market or use it for a village request."
	return "A keepsake from Grandpa's garden."

func is_tool_item(item_id: String) -> bool:
	return item_id in GARDEN_TOOL_IDS

func is_tool_unlocked(item_id: String) -> bool:
	if item_id in PROGRESSION_TOOLS:
		return item_id in unlocked_tools
	return true

func can_equip_tool(item_id: String) -> bool:
	return item_id in EQUIPPABLE_TOOL_IDS

func equip_tool(item_id: String) -> bool:
	if not can_equip_tool(item_id):
		notice.emit("You do not own %s yet." % item_display_name(item_id))
		return false
	if not is_tool_unlocked(item_id):
		notice.emit(tool_unlock_hint(item_id))
		return false
	if int(inventory.get(item_id, 0)) < 1:
		notice.emit("You do not own %s yet." % item_display_name(item_id))
		return false
	selected_tool = item_id
	save_game()
	state_changed.emit()
	notice.emit("%s equipped." % item_display_name(item_id))
	return true

func set_garden_gloves_worn(worn: bool) -> bool:
	if worn and int(inventory.get("garden_gloves", 0)) < 1:
		notice.emit("Buy Gardening Gloves from the Market first.")
		return false
	garden_gloves_worn = worn
	save_game()
	state_changed.emit()
	return true

func get_toolbar_slots() -> Array[String]:
	var slots: Array[String] = []
	for tid in QUICK_TOOLBAR_SLOTS:
		slots.append(tid)
	for extra_id in ["wheelbarrow", "plant_pot"]:
		if int(inventory.get(extra_id, 0)) > 0 and extra_id not in slots:
			slots.append(extra_id)
	return slots

func equip_tool_by_slot(slot_idx: int) -> bool:
	var slots := get_toolbar_slots()
	if slot_idx < 0 or slot_idx >= slots.size():
		return false
	return equip_tool(slots[slot_idx])

func cycle_equipped_tool(step_dir: int) -> bool:
	var owned: Array[String] = []
	for tid in get_toolbar_slots():
		if int(inventory.get(tid, 0)) > 0:
			owned.append(tid)
	if owned.is_empty():
		return false
	var idx := owned.find(selected_tool)
	if idx < 0:
		return equip_tool(owned[0])
	var next_idx := posmod(idx + (1 if step_dir >= 0 else -1), owned.size())
	return equip_tool(owned[next_idx])

func cycle_selected_seed(step_dir: int = 1) -> bool:
	var owned_seeds: Array[String] = []
	for crop_id in unlocked_crops:
		if crop_catalog.has(crop_id):
			var sid := str(crop_catalog[crop_id].seed_item)
			if int(inventory.get(sid, 0)) > 0 and sid not in owned_seeds:
				owned_seeds.append(sid)
	if owned_seeds.is_empty():
		notice.emit("No seeds in inventory.")
		return false
	var idx := owned_seeds.find(selected_seed)
	var next_idx := 0 if idx < 0 else posmod(idx + (1 if step_dir >= 0 else -1), owned_seeds.size())
	return select_seed(owned_seeds[next_idx])

func has_harvested_produce() -> bool:
	for key in inventory.keys():
		if int(inventory[key]) > 0 and not crop_for_harvest_item(str(key)).is_empty():
			return true
	return false

func unequip_tool() -> void:
	selected_tool = "none"
	save_game()
	state_changed.emit()
	notice.emit("Your hands are free. Equip a tool before your next garden task.")

func item_sell_price(item_id: String) -> int:
	var crop_id := crop_for_harvest_item(item_id)
	if not crop_id.is_empty():
		return int(crop_catalog[crop_id].sell_price)
	for r in recipes_data:
		if str(r.id) == item_id:
			return int(r.sell_price)
	return 0

# --- Story Chapters & 40 Missions ---

func current_chapter() -> Dictionary:
	var chapters: Array = story_data.get("chapters", [])
	if chapter_index >= chapters.size():
		return {}
	return chapters[chapter_index]

func chapter_title() -> String:
	if story_complete and chapter_index >= story_data.get("chapters", []).size():
		return "Free Gardening"
	return str(current_chapter().get("title", "Garden of Memories"))

func current_mission() -> Dictionary:
	if mission_index < 0 or mission_index >= missions_data.size():
		return {}
	return missions_data[mission_index]

func is_current_mission_complete() -> bool:
	var m := current_mission()
	if m.is_empty():
		return false
	if str(m.id) in claimed_missions:
		return false
	if mission_index >= mission_progress.size():
		return false
	var objs: Array = m.get("objectives", [])
	var prog: Array = mission_progress[mission_index]
	for i in range(objs.size()):
		if int(prog[i]) < int(objs[i].amount):
			return false
	return true

func mission_objective_lines() -> Array[String]:
	var lines: Array[String] = []
	var m := current_mission()
	if m.is_empty():
		return lines
	var objs: Array = m.get("objectives", [])
	var prog: Array = mission_progress[mission_index] if mission_index < mission_progress.size() else []
	for i in range(objs.size()):
		var done := int(prog[i]) if i < prog.size() else 0
		var total := int(objs[i].amount)
		var mark := "✓" if done >= total else "%d/%d" % [done, total]
		lines.append("%s  %s" % [mark, str(objs[i].label)])
	return lines

func quest_lines() -> Array[String]:
	return mission_objective_lines()

# --- Smart Mission Guide ----------------------------------------------------
# Every mission carries a `guide` block in missions.json:
#   "guide": {"steps": ["...", "..."], "tools": ["hand_trowel", ...],
#             "seeds": ["carrot_seed", ...], "items": ["memory_lantern", ...],
#             "coins": 70}
# The helpers below turn that data (plus the live inventory/coins) into a
# clear, player-facing checklist: what to buy, what is still missing, how much
# it costs, and how the player can earn the difference. This is what keeps a
# mission from ever being "follow the steps but still cannot afford the tool".

func mission_guide(m: Dictionary) -> Dictionary:
	var g: Variant = m.get("guide", {})
	if g is Dictionary:
		return g
	return {}

func mission_guide_steps(m: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for step in mission_guide(m).get("steps", []):
		out.append(str(step))
	return out

## Cost of one shop item (tool/supply) or seed packet, 0 if unknown.
func item_buy_cost(item_id: String) -> int:
	var key := str(LEGACY_ITEM_MAP.get(item_id, item_id))
	var seed_crop := crop_for_seed_item(key)
	if not seed_crop.is_empty():
		return int(crop_catalog[seed_crop].get("seed_cost", 0))
	if SHOP_ITEMS.has(key):
		return int(SHOP_ITEMS[key].get("cost", 0))
	return 0

## Live status of one required purchase for a mission guide.
## Returns {id, name, cost, owned, unlocked, affordable, line, missing}.
func guide_item_status(item_id: String) -> Dictionary:
	var key := str(LEGACY_ITEM_MAP.get(item_id, item_id))
	var seed_crop := crop_for_seed_item(key)
	var is_seed := not seed_crop.is_empty()
	var owned := int(inventory.get(key, 0)) > 0
	var unlocked := true
	if is_seed:
		unlocked = seed_crop in unlocked_crops
	elif is_tool_item(key) or key in PROGRESSION_TOOLS:
		unlocked = is_tool_unlocked(key)
	var cost := item_buy_cost(key)
	var name := item_display_name(key)
	var unlocked_by_this_mission: bool = (not unlocked) and (key in current_mission().get("unlock_tools", []))
	var line := ""
	if owned:
		line = "✓ Owned: %s" % name
	elif unlocked_by_this_mission:
		line = "● After claiming this reward — buy at Market: %s — %d coins (unlocked by this mission's reward)" % [name, cost]
	elif not unlocked:
		line = "✗ Locked: %s — %s" % [name, tool_unlock_hint(key)]
	elif coins >= cost:
		line = "● Buy at Market: %s — %d coins (you have %d ✓)" % [name, cost, coins]
	else:
		line = "● Buy at Market: %s — %d coins (need %d more)" % [name, cost, cost - coins]
	return {
		"id": key,
		"name": name,
		"cost": cost,
		"owned": owned,
		"unlocked": unlocked or unlocked_by_this_mission,
		"unlocked_by_reward": unlocked_by_this_mission,
		"affordable": owned or ((unlocked or unlocked_by_this_mission) and coins >= cost),
		"line": line,
		"missing": 0 if owned else cost
	}

## How the player can earn the shortfall (chore / daily care / harvest sales).
func income_hint_lines(missing_coins: int) -> Array[String]:
	var out: Array[String] = []
	if missing_coins <= 0:
		return out
	var chore_days := int(ceil(float(missing_coins) / float(LEAF_CHORE_REWARD_COINS)))
	out.append("Need %d more coins. Eli's leaf chore pays +%d coins per day → %d day(s) of gathering leaves (3 piles by the farmhouse lawn)." % [missing_coins, LEAF_CHORE_REWARD_COINS, maxi(1, chore_days)])
	out.append("Water 3 crops in one day for a +5 coin daily care bonus, or sell harvested crops to Bram at the Market.")
	return out

## One-line summary for the quest box: what this mission still needs bought.
func mission_guide_headline(m: Dictionary) -> String:
	var required: Array = []
	var g := mission_guide(m)
	for key in ["tools", "items", "seeds"]:
		for item_id in g.get(key, []):
			if str(item_id) not in required:
				required.append(str(item_id))
	if required.is_empty() and int(g.get("coins", 0)) <= 0:
		return ""
	var missing: Array[String] = []
	var locked: Array[String] = []
	var unlocked_by_reward: Array[String] = []
	var total := 0
	for item_id in required:
		var st := guide_item_status(str(item_id))
		if bool(st.owned):
			continue
		if bool(st.get("unlocked_by_reward", false)):
			# A tool this very mission's reward unlocks will be purchasable right
			# after claiming — tell the player its price now (the "buy next" plan).
			unlocked_by_reward.append("%s (%d)" % [st.name, st.cost])
			total += int(st.cost)
			continue
		if not bool(st.unlocked):
			locked.append(str(st.name))
			continue
		missing.append("%s (%d)" % [st.name, st.cost])
		total += int(st.cost)
	var coin_need := int(g.get("coins", 0))
	if coin_need > 0:
		total += coin_need
	if missing.is_empty() and locked.is_empty() and unlocked_by_reward.is_empty() and coin_need <= 0:
		return "✓ You have all the tools and seeds this mission needs."
	var parts: Array[String] = []
	if not missing.is_empty() or not unlocked_by_reward.is_empty() or coin_need > 0:
		var buy_parts: Array[String] = []
		buy_parts.append_array(missing)
		buy_parts.append_array(unlocked_by_reward)
		if coin_need > 0:
			buy_parts.append("save %d coins" % coin_need)
		var head := "Buy first: %s — %d coins total." % [", ".join(buy_parts), total]
		if not unlocked_by_reward.is_empty():
			head += " (unlocked by this mission's reward — buy right after claiming.)"
		if coins < total:
			head += " You have %d coins — %d more needed (do Eli's leaf chore: +%d/day)." % [coins, total - coins, LEAF_CHORE_REWARD_COINS]
		else:
			head += " You have %d coins ✓" % coins
		parts.append(head)
	if not locked.is_empty():
		parts.append("Locked (finish the missions that unlock them first): %s." % ", ".join(locked))
	return " ".join(parts)

## Full guide for the current mission: steps, live buy checklist, income hints.
func mission_guide_lines() -> Array[String]:
	var lines: Array[String] = []
	var m := current_mission()
	if m.is_empty():
		return lines
	var g := mission_guide(m)
	for step in mission_guide_steps(m):
		lines.append("▸ " + step)
	var required: Array = []
	for key in ["tools", "items", "seeds"]:
		for item_id in g.get(key, []):
			if str(item_id) not in required:
				required.append(str(item_id))
	var coin_need := int(g.get("coins", 0))
	if not required.is_empty() or coin_need > 0:
		lines.append("— Shopping checklist —")
		var total_missing := 0
		for item_id in required:
			var st := guide_item_status(str(item_id))
			lines.append(str(st.line))
			if not bool(st.owned):
				total_missing += int(st.cost)
		if coin_need > 0:
			var coin_st := guide_coin_status(m)
			lines.append(str(coin_st.line))
			if not bool(coin_st.ready):
				total_missing += coin_need
		var shortfall := maxi(0, total_missing - coins)
		if shortfall > 0:
			for hint in income_hint_lines(shortfall):
				lines.append("• " + hint)
	var reward_text := str(m.get("unlock_text", ""))
	if not reward_text.is_empty():
		lines.append("— Reward —")
		lines.append("+%d coins, +%d XP. %s" % [int(m.get("reward_coins", 0)), int(m.get("reward_xp", 0)), reward_text])
	return lines

## Live status of a mission's flat coin cost (e.g. 180 for the expansion,
## 220 for the greenhouse). Returns {need, ready, line}.
func guide_coin_status(m: Dictionary) -> Dictionary:
	var need := int(mission_guide(m).get("coins", 0))
	var line := ""
	var ready := true
	if need > 0:
		if coins >= need:
			line = "✓ Save up: %d coins (you have %d ✓)" % [need, coins]
		else:
			line = "● Save up: %d coins (you have %d — %d more needed)" % [need, coins, need - coins]
			ready = false
	return {"need": need, "ready": ready, "line": line}

## Short version for the compact HUD quest card (headline + steps).
func mission_guide_card_lines() -> Array[String]:
	var out: Array[String] = []
	var m := current_mission()
	if m.is_empty():
		return out
	out.append(mission_guide_headline(m))
	for step in mission_guide_steps(m):
		out.append("▸ " + step)
	return out

func record_event(event: String, target: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	var m := current_mission()
	if m.is_empty() or mission_index >= mission_progress.size():
		return
	if str(m.id) in claimed_missions:
		return
	var objs: Array = m.get("objectives", [])
	var prog: Array = mission_progress[mission_index]
	var changed := false
	for i in range(objs.size()):
		var obj: Dictionary = objs[i]
		if str(obj.get("event", "")) != event:
			continue
		if not _target_matches(str(obj.get("target", "")), target):
			continue
		var before := int(prog[i])
		var total := int(obj.get("amount", 1))
		var updated := mini(total, before + amount)
		if updated != before:
			prog[i] = updated
			changed = true
	if changed:
		mission_progress[mission_index] = prog
		_check_mission_completion_notice()
		state_changed.emit()

func _target_matches(req_target: String, actual_target: String) -> bool:
	if req_target == actual_target or req_target == "any":
		return true
	if req_target in ["vegetable", "fruit", "flower"]:
		var cat := str(crop_catalog.get(actual_target, {}).get("category", ""))
		if cat == req_target:
			return true
		if req_target == "vegetable" and actual_target in ["carrot", "tomato", "potato"]:
			return true
		if req_target == "flower" and actual_target in ["sunflower", "rose"]:
			return true
	if req_target == "unique_villager" and not actual_target.is_empty():
		return true
	return false

func _sync_state_milestones_for_active_mission() -> void:
	var m := current_mission()
	if m.is_empty() or mission_index >= mission_progress.size():
		return
	var objs: Array = m.get("objectives", [])
	var prog: Array = mission_progress[mission_index]
	for i in range(objs.size()):
		var ev := str(objs[i].get("event", ""))
		var tgt := str(objs[i].get("target", ""))
		var amt := int(objs[i].get("amount", 1))
		match ev:
			"explore":
				prog[i] = maxi(int(prog[i]), mini(amt, explored_landmarks.size()))
			"clear_weeds":
				prog[i] = maxi(int(prog[i]), mini(amt, cleared_weeds.size()))
			"obtain_seed":
				if tgt == "carrot_seed":
					prog[i] = maxi(int(prog[i]), mini(amt, int(inventory.get("carrot_seed", 0))))
			"visit_building":
				if tgt in visited_buildings:
					prog[i] = amt
			"talk":
				if tgt == "unique_villager":
					prog[i] = maxi(int(prog[i]), mini(amt, talked_villagers.size()))
			"villager_request":
				prog[i] = maxi(int(prog[i]), mini(amt, completed_requests.size()))
			"expand_garden":
				if garden_expanded:
					prog[i] = amt
			"restore_greenhouse":
				if greenhouse_restored:
					prog[i] = amt
			"collect_memory":
				prog[i] = maxi(int(prog[i]), mini(amt, found_memories.size()))
			"place_decoration":
				prog[i] = maxi(int(prog[i]), mini(amt, decorations.size()))
	mission_progress[mission_index] = prog
	_check_mission_completion_notice()

func _check_mission_completion_notice() -> void:
	if is_current_mission_complete():
		var m := current_mission()
		var mid := str(m.id)
		if mid not in _notified_claim_ids:
			_notified_claim_ids.append(mid)
			mission_ready_to_claim.emit(m)
			notice.emit("Mission complete! Open Missions or click Claim Reward.")

func claim_current_mission_reward() -> bool:
	if not is_current_mission_complete():
		return false
	var m := current_mission()
	var mid := str(m.id)
	if mid in claimed_missions:
		return false

	claimed_missions.append(mid)
	coins += int(m.get("reward_coins", 0))
	grant_xp(int(m.get("reward_xp", 0)))

	for crop_id in m.get("unlock_crops", []):
		if str(crop_id) not in unlocked_crops:
			unlocked_crops.append(str(crop_id))
	for tool_id in m.get("unlock_tools", []):
		var tid := str(tool_id)
		if tid not in unlocked_tools:
			unlocked_tools.append(tid)
	if bool(m.get("unlock_decorations", false)):
		decorations_unlocked = true
	if bool(m.get("unlock_festival", false)):
		festival_unlocked = true
		add_item("festival_arch", 1)
		if "festival_arch" not in decorations:
			decorations.append("festival_arch")
	if bool(m.get("complete_story", false)):
		story_complete = true
		free_gardening = true

	var old_chapter := chapter_index
	mission_index += 1

	# Advance chapter when all missions in old_chapter are claimed
	var new_chapter: int = story_data.get("chapters", []).size()
	if mission_index < missions_data.size():
		new_chapter = int(missions_data[mission_index].get("chapter", old_chapter))
	if new_chapter > old_chapter:
		for ch in range(old_chapter, new_chapter):
			if ch not in completed_chapters:
				completed_chapters.append(ch)
			var chapters: Array = story_data.get("chapters", [])
			if ch < chapters.size():
				var mem := str(chapters[ch].get("memory", ""))
				if not mem.is_empty() and mem not in unlocked_memories:
					unlocked_memories.append(mem)
		chapter_index = new_chapter
		chapter_changed.emit(chapter_index)

	# Auto-unlock sunflowers/roses when reaching Mission 9 (index 8) so player is never blocked
	if mission_index >= 8:
		for c in ["sunflower", "rose"]:
			if c not in unlocked_crops:
				unlocked_crops.append(c)

	if story_complete:
		story_finished.emit()
	else:
		_sync_state_milestones_for_active_mission()

	mission_claimed.emit(m)
	save_game()
	state_changed.emit()
	notice.emit("Claimed reward for %s! +%d coins, +%d XP" % [str(m.title), int(m.reward_coins), int(m.reward_xp)])
	return true

func grant_xp(amount: int) -> void:
	xp += maxi(0, amount)
	while xp >= level * 100:
		xp -= level * 100
		level += 1
		level_up.emit(level)
		coins += 10

# --- Inventory & Storage ---

func add_item(item_id: String, amount: int) -> void:
	if amount <= 0 or item_id.is_empty():
		return
	var key := str(LEGACY_ITEM_MAP.get(item_id, item_id))
	inventory[key] = int(inventory.get(key, 0)) + amount
	if not crop_for_seed_item(key).is_empty():
		record_event("obtain_seed", key, amount)
	state_changed.emit()

func remove_item(item_id: String, amount: int) -> bool:
	var key := str(LEGACY_ITEM_MAP.get(item_id, item_id))
	if is_tool_item(key):
		return false
	if amount <= 0 or int(inventory.get(key, 0)) < amount:
		return false
	inventory[key] = int(inventory.get(key, 0)) - amount
	if int(inventory[key]) == 0:
		inventory.erase(key)
		if key == "garden_gloves":
			garden_gloves_worn = false
		if selected_tool == key:
			selected_tool = "none"
	state_changed.emit()
	return true

func store_item_to_chest(item_id: String, amount: int = 1) -> bool:
	if is_tool_item(item_id) or item_id == "garden_storage_box":
		notice.emit("Keep essential gardening tools in your kit.")
		return false
	if not remove_item(item_id, amount):
		notice.emit("You don't have enough of that item.")
		return false
	storage[item_id] = int(storage.get(item_id, 0)) + amount
	if item_id == "garden_gloves":
		garden_gloves_worn = false
	save_game()
	state_changed.emit()
	return true

func retrieve_item_from_chest(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or int(storage.get(item_id, 0)) < amount:
		notice.emit("There isn't enough in the storage chest.")
		return false
	storage[item_id] = int(storage.get(item_id, 0)) - amount
	if int(storage[item_id]) == 0:
		storage.erase(item_id)
	add_item(item_id, amount)
	save_game()
	state_changed.emit()
	return true

# --- Village Chore: Fallen Leaves (first-coins income, once per day) -------

func _sync_leaf_chore_day() -> void:
	if leaf_chore_day != day:
		# Only reset the daily pile collection when the previous day's
		# chore was already turned in (or never started). Unclaimed leaves
		# gathered yesterday still count toward today's turn-in.
		if leaf_chore_claimed_day == leaf_chore_day or leaf_chore_picked.is_empty():
			leaf_chore_picked = []
		leaf_chore_day = day

func leaf_pile_picked(pile_index: int) -> bool:
	_sync_leaf_chore_day()
	return pile_index in leaf_chore_picked

func leaf_chore_collected_count() -> int:
	_sync_leaf_chore_day()
	return leaf_chore_picked.size()

func leaf_chore_claimed_today() -> bool:
	_sync_leaf_chore_day()
	return leaf_chore_claimed_day == day

func collect_leaf_pile(pile_index: int) -> bool:
	_sync_leaf_chore_day()
	if leaf_chore_claimed_day == day:
		notice.emit("Eli has already taken today's leaves. Fresh piles gather overnight — come back tomorrow!")
		return false
	if pile_index in leaf_chore_picked:
		return false
	leaf_chore_picked.append(pile_index)
	notice.emit("Collected fallen leaves (%d/%d). Take them to Eli the farmer." % [leaf_chore_picked.size(), LEAF_CHORE_PILE_COUNT])
	save_game()
	state_changed.emit()
	return true

func leaf_chore_ready_to_turn_in() -> bool:
	_sync_leaf_chore_day()
	return leaf_chore_claimed_day != day and leaf_chore_picked.size() >= LEAF_CHORE_PILE_COUNT

func turn_in_leaf_chore() -> bool:
	_sync_leaf_chore_day()
	if leaf_chore_claimed_day == day or leaf_chore_picked.size() < LEAF_CHORE_PILE_COUNT:
		return false
	leaf_chore_claimed_day = day
	coins += LEAF_CHORE_REWARD_COINS
	grant_xp(5)
	record_event("village_chore", "leaves")
	notice.emit("Eli paid you %d coins for the gathered leaves!" % LEAF_CHORE_REWARD_COINS)
	save_game()
	state_changed.emit()
	return true

# --- Harvest Basket Weight & Capacity ---------------------------------------

func crop_weight_kg(crop_id: String) -> float:
	var crop: Dictionary = crop_catalog.get(crop_id, {})
	return float(crop.get("weight_kg", 0.5))

func basket_base_capacity_kg() -> float:
	return float(BASKET_CAPACITIES_KG[clampi(basket_tier, 0, BASKET_CAPACITIES_KG.size() - 1)])

func basket_capacity_kg() -> float:
	var capacity := basket_base_capacity_kg()
	if int(inventory.get("wheelbarrow", 0)) > 0:
		capacity *= WHEELBARROW_CAPACITY_MULTIPLIER
	return capacity

func carried_weight_kg() -> float:
	var total := 0.0
	for item_id in inventory.keys():
		var crop_id := crop_for_harvest_item(str(item_id))
		if not crop_id.is_empty():
			total += crop_weight_kg(crop_id) * float(int(inventory[item_id]))
	return total

func basket_weight_text() -> String:
	var bonus := " (with Wheelbarrow)" if int(inventory.get("wheelbarrow", 0)) > 0 else ""
	return "Basket: %.1f / %.1f kg%s" % [carried_weight_kg(), basket_capacity_kg(), bonus]

func unlock_mission_number_for_tool(item_id: String) -> int:
	for i in range(missions_data.size()):
		var m: Dictionary = missions_data[i]
		for tool_value in m.get("unlock_tools", []):
			if str(tool_value) == item_id:
				return i + 1
	return 0

func unlock_mission_number_for_crop(crop_id: String) -> int:
	for i in range(missions_data.size()):
		var m: Dictionary = missions_data[i]
		for crop_value in m.get("unlock_crops", []):
			if str(crop_value) == crop_id:
				return i + 1
	return 0

func mission_number_for_expansion() -> int:
	for i in range(missions_data.size()):
		for obj in missions_data[i].get("objectives", []):
			if str(obj.get("event", "")) == "expand_garden":
				return i + 1
	return 0

func tool_unlock_hint(item_id: String) -> String:
	var mission_number := unlock_mission_number_for_tool(item_id)
	var cost := item_buy_cost(item_id)
	var price_text := " (%d coins at the Market)" % cost if cost > 0 else ""
	if mission_number > 0 and mission_number <= missions_data.size():
		return "%s unlocks after Mission %d: %s — then buy it at the Market%s." % [item_display_name(item_id), mission_number, str(missions_data[mission_number - 1].get("title", "")), price_text]
	return "%s unlocks later as you complete missions." % item_display_name(item_id)

# --- Economy & Cooking ---

func buy_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0:
		return false
	# Basket upgrades are sequential tier purchases, not carried items.
	if item_id.begins_with("basket_upgrade_"):
		var tier_needed := int(item_id.trim_prefix("basket_upgrade_"))
		if tier_needed != basket_tier + 1 or tier_needed < 1 or tier_needed > BASKET_CAPACITIES_KG.size() - 1:
			notice.emit("Buy basket upgrades in order: Reinforced, Large, then Professional.")
			return false
		var upgrade_cost := int(SHOP_ITEMS[item_id].cost)
		if coins < upgrade_cost:
			notice.emit("You do not have enough coins for that purchase.")
			return false
		coins -= upgrade_cost
		basket_tier = tier_needed
		grant_xp(2)
		notice.emit("%s bought! You can now carry up to %.0f kg." % [str(SHOP_ITEMS[item_id].name), BASKET_CAPACITIES_KG[basket_tier]])
		save_game()
		state_changed.emit()
		return true
	var key := str(LEGACY_ITEM_MAP.get(item_id, item_id))
	var cost := 0
	var seed_crop := crop_for_seed_item(key)
	if not seed_crop.is_empty():
		if seed_crop not in unlocked_crops:
			notice.emit("That seed unlocks later as you complete missions.")
			return false
		cost = int(crop_catalog[seed_crop].seed_cost)
	elif SHOP_ITEMS.has(key):
		if not is_tool_unlocked(key):
			notice.emit("That tool unlocks later as you complete missions.")
			return false
		if (is_tool_item(key) or key in ["garden_gloves", "garden_storage_box"]) and (int(inventory.get(key, 0)) > 0 or amount > 1):
			notice.emit("Only one %s can be purchased." % item_display_name(key))
			return false
		cost = int(SHOP_ITEMS[key].cost)
	if cost <= 0 or coins < cost * amount:
		notice.emit("You do not have enough coins for that purchase.")
		return false
	coins -= cost * amount
	add_item(key, amount)
	grant_xp(1)
	save_game()
	state_changed.emit()
	return true

func sell_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or int(inventory.get(item_id, 0)) < amount:
		notice.emit("You don't have enough items to sell.")
		return false
	var price := item_sell_price(item_id)
	if price <= 0 or not remove_item(item_id, amount):
		return false
	coins += price * amount
	grant_xp(2 * amount)
	var crop_id := crop_for_harvest_item(item_id)
	if not crop_id.is_empty():
		record_event("sell", crop_id, amount)
	else:
		record_event("sell", item_id, amount)
	record_event("sell_coins", "coins", price * amount)
	save_game()
	state_changed.emit()
	return true

func cook_recipe(recipe_id: String) -> bool:
	var recipe: Dictionary = {}
	for r in recipes_data:
		if str(r.id) == recipe_id:
			recipe = r
			break
	if recipe.is_empty():
		return false
	var ingredients: Dictionary = recipe.get("ingredients", {})
	for ing_id in ingredients.keys():
		if int(inventory.get(str(ing_id), 0)) < int(ingredients[ing_id]):
			notice.emit("You need more %s to cook %s." % [item_display_name(str(ing_id)).to_lower(), str(recipe.name)])
			return false
	for ing_id in ingredients.keys():
		remove_item(str(ing_id), int(ingredients[ing_id]))
	add_item(recipe_id, 1)
	grant_xp(int(recipe.get("xp", 10)))
	notice.emit("Cooked %s! Sell it at the Market for %d coins." % [str(recipe.name), int(recipe.sell_price)])
	save_game()
	return true

# --- Gardening: Planting, Watering, Creek Refill, Harvesting ---

func refill_watering_can() -> bool:
	if selected_tool != "watering_can" or int(inventory.get("watering_can", 0)) < 1:
		notice.emit("Equip your Watering Can to draw water from this station.")
		return false
	if watering_can_water >= MAX_WATER:
		notice.emit("Your Watering Can is already full.")
		return false
	if water_station_water <= 0:
		notice.emit("The water station is empty. Fill your bucket at the creek and pour it here first.")
		return false
	var transferred := mini(MAX_WATER - watering_can_water, water_station_water)
	watering_can_water += transferred
	water_station_water -= transferred
	save_game()
	state_changed.emit()
	notice.emit("Watering Can refilled (%d/%d). Station water: %d/%d." % [watering_can_water, MAX_WATER, water_station_water, WATER_STATION_CAPACITY])
	return true

func collect_creek_water() -> bool:
	if selected_tool != "water_bucket" or int(inventory.get("water_bucket", 0)) < 1:
		notice.emit("Equip your Water Bucket to collect water from the creek.")
		return false
	if bucket_water >= MAX_WATER:
		notice.emit("Your Water Bucket is already full. Take it to the Garden Water Station.")
		return false
	bucket_water = MAX_WATER
	record_event("refill_creek", "creek")
	save_game()
	state_changed.emit()
	notice.emit("Water Bucket filled (%d/%d). Carry it to the Garden Water Station." % [bucket_water, MAX_WATER])
	return true

func transfer_bucket_to_station() -> bool:
	if selected_tool != "water_bucket" or int(inventory.get("water_bucket", 0)) < 1:
		notice.emit("Equip your Water Bucket to pour water into this station.")
		return false
	if bucket_water <= 0:
		notice.emit("Your Water Bucket is empty! Collect water from the creek first.")
		return false
	if water_station_water >= WATER_STATION_CAPACITY:
		notice.emit("The water station is full. Draw water with your Watering Can first.")
		return false
	var transferred := mini(WATER_STATION_CAPACITY - water_station_water, bucket_water)
	water_station_water += transferred
	bucket_water -= transferred
	save_game()
	state_changed.emit()
	notice.emit("Transferred %d water to the station (%d/%d)." % [transferred, water_station_water, WATER_STATION_CAPACITY])
	return true

func prepare_plot(index: int, is_greenhouse: bool = false) -> bool:
	var target_plots := greenhouse_plots if is_greenhouse else plots
	if index < 0 or index >= target_plots.size():
		return false
	var plot := target_plots[index]
	if not str(plot.get("crop", "")).is_empty():
		notice.emit("Harvest the crop before preparing this bed.")
		return false
	if bool(plot.get("prepared", true)):
		notice.emit("This bed is already prepared and ready for seeds.")
		return false
	var fresh_soil := bool(plot.get("fresh_soil", false))
	if fresh_soil and selected_tool != "garden_shovel":
		notice.emit("Use the Garden Shovel to dig this newly opened bed.")
		return false
	if not fresh_soil and selected_tool != "garden_rake":
		notice.emit("The Garden Rake is for refreshing soil after a harvest.")
		return false
	if int(inventory.get(selected_tool, 0)) < 1:
		notice.emit("You do not own the selected gardening tool.")
		return false
	plot["prepared"] = true
	plot["fresh_soil"] = false
	target_plots[index] = plot
	grant_xp(1)
	save_game()
	state_changed.emit()
	notice.emit("The garden bed is loosened and ready for planting.")
	return true

func place_plant_pot(index: int, is_greenhouse: bool = false) -> bool:
	var target_plots := greenhouse_plots if is_greenhouse else plots
	if index < 0 or index >= target_plots.size():
		return false
	var plot := target_plots[index]
	if selected_tool != "plant_pot":
		notice.emit("Equip a Terracotta Plant Pot to place one on this bed.")
		return false
	if not str(plot.get("crop", "")).is_empty():
		notice.emit("Place a pot before planting in this bed.")
		return false
	if not bool(plot.get("prepared", true)):
		notice.emit("Prepare this bed with the Garden Rake or Shovel before placing a pot.")
		return false
	if bool(plot.get("potted", false)):
		notice.emit("This bed already has a plant pot.")
		return false
	if not remove_item("plant_pot", 1):
		notice.emit("Buy a Terracotta Plant Pot from the Storage Shed first.")
		return false
	plot["potted"] = true
	target_plots[index] = plot
	save_game()
	state_changed.emit()
	notice.emit("A terracotta pot is ready for planting.")
	return true

func plant_plot(index: int, crop_or_seed: String = "", is_greenhouse: bool = false) -> bool:
	var target_plots := greenhouse_plots if is_greenhouse else plots
	if index < 0 or index >= target_plots.size():
		return false
	if is_greenhouse and not greenhouse_restored:
		notice.emit("Restore the Greenhouse first before planting inside.")
		return false
	if selected_tool != "hand_trowel" or int(inventory.get("hand_trowel", 0)) < 1:
		notice.emit("Equip the Hand Trowel to plant seeds.")
		return false
	var chosen := crop_or_seed if not crop_or_seed.is_empty() else selected_seed
	var seed_id := normalize_seed_id(chosen)
	var crop_id := crop_for_seed_item(seed_id)
	if crop_id.is_empty() or not crop_catalog.has(crop_id):
		notice.emit("Select a valid seed from your inventory.")
		return false
	var plot := target_plots[index]
	if not str(plot.get("crop", "")).is_empty():
		notice.emit("This garden bed is already occupied.")
		return false
	if not bool(plot.get("prepared", true)):
		notice.emit("Loosen this bed with the Garden Rake or Shovel before planting.")
		return false
	if int(inventory.get(seed_id, 0)) < 1:
		notice.emit("You don't have this seed.")
		return false
	if crop_id not in unlocked_crops:
		notice.emit("That seed unlocks later in the story.")
		return false
	# Pot vs ground: terracotta pots only suit small crops. Large crops
	# (trees of the garden — watermelon, pumpkin, pineapple, corn...) need
	# a real garden bed and the pot says so clearly.
	if bool(plot.get("potted", false)) and not bool(crop_catalog[crop_id].get("pot_suitable", false)):
		notice.emit("%s needs a garden bed — it is too large for a terracotta pot. Pots suit small crops like carrots, lettuce, berries, and tomatoes." % str(crop_catalog[crop_id].name))
		return false
	if not remove_item(seed_id, 1):
		notice.emit("You don't have this seed.")
		return false
	var crop: Dictionary = crop_catalog[crop_id]
	var is_potted := bool(plot.get("potted", false))
	# Potted crops grow one day slower than bed-grown crops.
	var effective_growth_days := int(crop.growth_days) + (1 if is_potted else 0)
	target_plots[index] = {"crop": crop_id, "growth": 0, "growth_days": effective_growth_days, "watered": false, "prepared": true, "fresh_soil": false, "potted": is_potted}
	grant_xp(4)
	record_event("plant", crop_id)
	if is_potted:
		record_event("plant_pot", crop_id)
	save_game()
	state_changed.emit()
	if is_potted:
		notice.emit("%s planted in the pot! (Potted crops grow a little slower.)" % str(crop.name))
	else:
		notice.emit("%s planted!" % str(crop.name))
	return true

func water_plot(index: int, is_greenhouse: bool = false) -> bool:
	var target_plots := greenhouse_plots if is_greenhouse else plots
	if index < 0 or index >= target_plots.size():
		return false
	var plot := target_plots[index]
	if str(plot.get("crop", "")).is_empty():
		return false
	# A crop at harvest readiness refuses water: the bed only frees up
	# once it is harvested and replanted.
	var ready_crop_id := str(plot.get("crop", ""))
	var ready_crop_data: Dictionary = crop_catalog.get(ready_crop_id, {})
	var ready_days_needed := int(plot.get("growth_days", int(ready_crop_data.get("growth_days", 1))))
	if int(plot.get("growth", 0)) >= ready_days_needed:
		notice.emit("This crop is ready to harvest!")
		return false
	if int(inventory.get("watering_can", 0)) < 1:
		notice.emit("You need a watering can.")
		return false
	if selected_tool != "watering_can":
		notice.emit("Equip the Watering Can to water crops.")
		return false
	if watering_can_water <= 0:
		notice.emit("Your Watering Can is empty. Collect creek water in the bucket and transfer it at a water barrel.")
		return false
	if bool(plot.get("watered", false)):
		notice.emit("This garden bed is already watered today.")
		return false
	watering_can_water -= 1
	plot["watered"] = true
	target_plots[index] = plot
	daily_watered += 1
	if daily_watered >= 3 and daily_reward_day != day:
		daily_reward_day = day
		coins += 5
		notice.emit("Daily care bonus: +5 coins for watering 3 crops!")
	grant_xp(2)
	record_event("water", str(plot.get("crop", "")))
	save_game()
	state_changed.emit()
	if watering_can_water == 0:
		notice.emit("Watering Can empty. Collect creek water with your bucket and pour it into a water station.")
	else:
		notice.emit("Watered %s! (%d/%d water left)" % [str(crop_catalog.get(str(plot.crop), {}).get("name", "crop")).to_lower(), watering_can_water, MAX_WATER])
	return true

func harvest_plot(index: int, is_greenhouse: bool = false) -> bool:
	var target_plots := greenhouse_plots if is_greenhouse else plots
	if index < 0 or index >= target_plots.size():
		return false
	var plot := target_plots[index]
	var crop_id := str(plot.get("crop", ""))
	if crop_id.is_empty() or not crop_catalog.has(crop_id):
		return false
	if selected_tool not in ["harvest_basket", "wheelbarrow"]:
		notice.emit("Equip your Harvest Basket to collect ripe crops.")
		return false
	if int(inventory.get("harvest_basket", 0)) < 1:
		notice.emit("You need a Harvest Basket to collect crops.")
		return false
	var crop: Dictionary = crop_catalog[crop_id]
	var needed_days := int(plot.get("growth_days", int(crop.growth_days)))
	if int(plot.get("growth", 0)) < needed_days:
		notice.emit("Your crops are not ready to harvest.")
		return false
	# Yield: open beds give a double handful of large crops; pots always
	# yield a single item. Capacity is checked BEFORE anything changes,
	# so a rejected harvest leaves the crop untouched in its bed.
	var yield_count := 1
	if not bool(plot.get("potted", false)) and crop_weight_kg(crop_id) >= 2.0:
		yield_count = 2
	if carried_weight_kg() + crop_weight_kg(crop_id) * float(yield_count) > basket_capacity_kg() + 0.001:
		notice.emit("Your basket is full (%s). Sell produce at the Market to free space — the crop stays in the bed." % basket_weight_text())
		return false
	add_item(str(crop.harvest_item), yield_count)
	target_plots[index] = {"crop": "", "growth": 0, "watered": false, "prepared": false, "fresh_soil": false, "potted": bool(plot.get("potted", false))}
	grant_xp(int(crop.xp))
	record_event("harvest", crop_id)
	save_game()
	state_changed.emit()
	notice.emit("Harvested %s! %s" % [str(crop.name), basket_weight_text()])
	return true

func apply_fertilizer_to_plot(index: int, is_greenhouse: bool = false) -> bool:
	var target_plots := greenhouse_plots if is_greenhouse else plots
	if index < 0 or index >= target_plots.size():
		return false
	var plot := target_plots[index]
	if selected_tool != "fertilizer":
		notice.emit("Select a Compost Fertilizer bag to apply it.")
		return false
	var crop_id := str(plot.get("crop", ""))
	if crop_id.is_empty():
		notice.emit("Plant a seed before applying fertilizer.")
		return false
	var max_days := int(plot.get("growth_days", crop_catalog.get(crop_id, {}).get("growth_days", 1)))
	if int(plot.get("growth", 0)) >= max_days:
		notice.emit("This crop is already ready to harvest!")
		return false
	if not remove_item("fertilizer", 1):
		notice.emit("Buy fertilizer from the Market or Storage Shed first.")
		return false
	plot["growth"] = mini(max_days, int(plot.get("growth", 0)) + 1)
	# Remember when this bed was actually fertilized so the bed label can show
	# "FERTILIZED" for a short while. Not a new gameplay rule - fertilizer
	# still grants exactly one growth step, as before.
	plot["fertilized_at"] = Time.get_ticks_msec() * 0.001
	target_plots[index] = plot
	record_event("fertilize", crop_id)
	save_game()
	state_changed.emit()
	notice.emit("Fertilizer enriched the soil! Crop grew faster.")
	return true

func advance_day() -> void:
	day += 1
	_sync_leaf_chore_day()
	daily_watered = 0
	for i in range(plots.size()):
		var plot := plots[i]
		if not str(plot.get("crop", "")).is_empty() and bool(plot.get("watered", false)):
			var max_g := int(plot.get("growth_days", crop_catalog.get(str(plot.crop), {}).get("growth_days", 1)))
			plot["growth"] = mini(int(plot.get("growth", 0)) + 1, max_g)
		plot["watered"] = false
		plots[i] = plot
	for i in range(greenhouse_plots.size()):
		var gplot := greenhouse_plots[i]
		if not str(gplot.get("crop", "")).is_empty() and bool(gplot.get("watered", false)):
			var max_gg := int(gplot.get("growth_days", crop_catalog.get(str(gplot.crop), {}).get("growth_days", 1)))
			gplot["growth"] = mini(int(gplot.get("growth", 0)) + 2, max_gg)
		gplot["watered"] = false
		greenhouse_plots[i] = gplot
	state_changed.emit()
	save_game()
	notice.emit("A new morning arrives. Day %d." % day)

# --- Exploration, World Actions & Villager Requests ---

func mark_landmark_explored(landmark_id: String) -> void:
	if landmark_id in explored_landmarks:
		return
	explored_landmarks.append(landmark_id)
	grant_xp(3)
	record_event("explore", "landmark")
	state_changed.emit()

func mark_building_visited(building_id: String) -> void:
	if building_id not in visited_buildings:
		visited_buildings.append(building_id)
		grant_xp(4)
	record_event("visit_building", building_id)
	state_changed.emit()

func clear_weed(weed_id: String, is_special: bool = false) -> bool:
	if weed_id in cleared_weeds:
		return false
	if selected_tool != "garden_shovel" or int(inventory.get("garden_shovel", 0)) < 1:
		notice.emit("Equip the Garden Shovel to clear this weed patch.")
		return false
	var dyn_idx := -1
	var special_flag := is_special
	for i in range(active_weeds.size()):
		if str(active_weeds[i].get("id", "")) == weed_id:
			dyn_idx = i
			special_flag = bool(active_weeds[i].get("special", is_special))
			break
	if dyn_idx >= 0:
		active_weeds.remove_at(dyn_idx)
	else:
		cleared_weeds.append(weed_id)
	var reward := randi_range(SPECIAL_WEED_REWARD_MIN, SPECIAL_WEED_REWARD_MAX) if special_flag else randi_range(WEED_REWARD_MIN, WEED_REWARD_MAX)
	coins += reward
	grant_xp(3)
	record_event("clear_weeds", "weed")
	save_game()
	state_changed.emit()
	notice.emit("Cleared %s! +%d coins" % ["special weed" if special_flag else "weed patch", reward])
	return true

func clear_stone(stone_id: String) -> bool:
	if stone_id in cleared_stones:
		return false
	if selected_tool != "garden_shovel" or int(inventory.get("garden_shovel", 0)) < 1:
		notice.emit("Equip the Garden Shovel to remove this stone.")
		return false
	cleared_stones.append(stone_id)
	coins += STONE_REWARD_COINS
	grant_xp(4)
	record_event("clear_stone", stone_id)
	save_game()
	state_changed.emit()
	notice.emit("Stone removed! +%d coins" % STONE_REWARD_COINS)
	return true

func gather_wildflower() -> bool:
	if wildflower_harvest_day == day:
		notice.emit("The wildflowers will bloom again tomorrow.")
		return false
	wildflower_harvest_day = day
	add_item("rose", 1)
	grant_xp(3)
	record_event("gather", "rose")
	save_game()
	state_changed.emit()
	notice.emit("Gathered a wild rose! You can sell it at the Market.")
	return true

func collect_memory(memory_id: String) -> bool:
	if memory_id in found_memories:
		return false
	found_memories.append(memory_id)
	grant_xp(5)
	record_event("collect_memory", "memory")
	save_game()
	state_changed.emit()
	notice.emit("A keepsake memory was added to Grandpa's Journal!")
	return true

func collect_shed_seed_pouch() -> bool:
	if shed_pouch_collected:
		notice.emit("Grandpa's spare seed shelf is already gathered.")
		return false
	shed_pouch_collected = true
	add_item("carrot_seed", 3)
	save_game()
	notice.emit("Found Grandpa's starter pouch: +3 Carrot Seeds!")
	return true

func place_decoration(site_id: String) -> bool:
	if site_id in decorations:
		notice.emit("A lantern already glows here.")
		return false
	if not remove_item("memory_lantern", 1):
		notice.emit("Buy a Memory Lantern from the Market or Flower Shop first.")
		return false
	decorations.append(site_id)
	record_event("place_decoration", "memory_lantern")
	grant_xp(4)
	save_game()
	state_changed.emit()
	notice.emit("A warm memory lantern now lights the garden!")
	return true

func restore_greenhouse() -> bool:
	if greenhouse_restored:
		notice.emit("The Greenhouse is already restored.")
		return false
	if coins < GREENHOUSE_RESTORE_COST:
		notice.emit("Restoring the Greenhouse costs %d coins." % GREENHOUSE_RESTORE_COST)
		return false
	coins -= GREENHOUSE_RESTORE_COST
	greenhouse_restored = true
	grant_xp(25)
	record_event("restore_greenhouse", "greenhouse")
	save_game()
	state_changed.emit()
	notice.emit("Greenhouse restored! Indoor beds grow crops twice as fast.")
	return true

func expand_garden() -> bool:
	if garden_expanded:
		notice.emit("The expanded garden beds are already open.")
		return false
	if coins < GARDEN_EXPANSION_COST:
		notice.emit("The garden expansion costs %d coins." % GARDEN_EXPANSION_COST)
		return false
	coins -= GARDEN_EXPANSION_COST
	garden_expanded = true
	for i in range(EXPANDED_PLOT_COUNT):
		plots.append({"crop": "", "growth": 0, "watered": false, "prepared": false, "fresh_soil": true, "potted": false})
	grant_xp(20)
	record_event("expand_garden", "garden")
	save_game()
	state_changed.emit()
	notice.emit("Four new lower beds are open. Dig each fresh bed with the Garden Shovel before planting!")
	return true

func talk_to(npc_id: String) -> void:
	if npc_id not in talked_villagers:
		talked_villagers.append(npc_id)
		record_event("talk", "unique_villager")
	else:
		record_event("talk", npc_id)
	if str(current_mission().get("id", "")) == "m24_market_boom" and npc_id == "rowan":
		record_event("festival", "rowan")
	grant_xp(2)
	state_changed.emit()

func fulfill_villager_request(npc_id: String) -> bool:
	if npc_id in completed_requests:
		return false
	match npc_id:
		"mara":
			if int(inventory.get("strawberry", 0)) < 2:
				return false
			remove_item("strawberry", 2)
			mara_request_done = true
			coins += 30
			grant_xp(30)
		"tessa":
			if int(inventory.get("rose", 0)) < 1:
				return false
			remove_item("rose", 1)
			coins += 35
			grant_xp(28)
		"eli":
			if int(inventory.get("potato", 0)) < 2:
				return false
			remove_item("potato", 2)
			coins += 30
			grant_xp(25)
		_:
			return false
	completed_requests.append(npc_id)
	record_event("villager_request", npc_id)
	save_game()
	state_changed.emit()
	return true

func fulfill_mara_request() -> bool:
	return fulfill_villager_request("mara")

# --- Location & Display Settings ---

func request_location_change(target_location: String) -> void:
	location_change_requested.emit(target_location)

func set_player_position(value: Vector2) -> void:
	player_position = value
	if current_location == "garden":
		outdoor_position = value

func set_outfit(outfit_id: String) -> void:
	if OUTFITS.has(outfit_id):
		selected_outfit = outfit_id
		save_game()
		state_changed.emit()

func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	_apply_settings()
	save_game()
	state_changed.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not inventory.is_empty():
		save_game()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.alt_pressed and event.keycode == KEY_ENTER:
		var next_mode := "windowed" if str(settings.get("display_mode", "windowed")) != "windowed" else "fullscreen"
		apply_display_settings(next_mode, str(settings.get("resolution", "1280x720")), bool(settings.get("vsync", true)))
		get_viewport().set_input_as_handled()

func apply_display_settings(mode: String, resolution: String, vsync: bool) -> void:
	var allowed_modes := ["windowed", "fullscreen", "borderless"]
	settings["display_mode"] = mode if mode in allowed_modes else "windowed"
	settings["fullscreen"] = settings["display_mode"] != "windowed"
	settings["resolution"] = resolution if resolution in ["1280x720", "1366x768", "1600x900", "1920x1080"] else "1280x720"
	settings["vsync"] = vsync
	_apply_settings()
	save_game()
	state_changed.emit()

func _apply_settings() -> void:
	var display_mode := str(settings.get("display_mode", "fullscreen" if bool(settings.get("fullscreen", false)) else "windowed"))
	var parts := str(settings.get("resolution", "1280x720")).split("x")
	match display_mode:
		"fullscreen":
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		"borderless":
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_:
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			if parts.size() == 2:
				DisplayServer.window_set_size(Vector2i(int(parts[0]), int(parts[1])))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(settings.get("vsync", true)) else DisplayServer.VSYNC_DISABLED)
	_apply_audio_settings()

func _apply_audio_settings() -> void:
	var master_index := AudioServer.get_bus_index("Master")
	if master_index >= 0:
		var master_volume := clampf(float(settings.get("master_volume", 0.8)), 0.0, 1.0)
		_apply_bus_level(master_index, master_volume, bool(settings.get("muted", false)))
	for pair in [["Music", "music_volume"], ["SFX", "sfx_volume"]]:
		var bus_index := AudioServer.get_bus_index(str(pair[0]))
		if bus_index >= 0:
			var volume := clampf(float(settings.get(pair[1], 0.8)), 0.0, 1.0)
			_apply_bus_level(bus_index, volume, false)

func _apply_bus_level(bus_index: int, volume: float, force_mute: bool) -> void:
	AudioServer.set_bus_mute(bus_index, force_mute or volume <= 0.001)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(volume, 0.001)))
