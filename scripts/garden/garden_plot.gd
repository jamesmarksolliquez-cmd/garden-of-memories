extends Node2D
## A single garden bed.
##
## Draws the soil state plus the crop's growth stage. Every crop now has its
## own mature-plant art (assets/crops/stages/<crop>_stage_4.svg) so ripe beds
## are visually distinct instead of being recoloured copies.

@export var plot_index := 0
@export var is_greenhouse := false
## Permanent label number. 0 means "derive from plot_index" (outdoor beds).
@export var bed_number := 0
## Optional nudge for the three-line label, used only where a world prop
## (the Water Station) would otherwise sit on top of it.
@export var label_offset := Vector2.ZERO

const SOIL_DRY: Texture2D = preload("res://assets/environment/soil/soil_plot.svg")
const SOIL_WATERED: Texture2D = preload("res://assets/environment/soil/soil_plot_watered.svg")
const SOIL_FRESH: Texture2D = preload("res://assets/environment/soil/soil_plot_fresh.svg")

const STAGE_1_SEED: Texture2D = preload("res://assets/crops/stages/stage_1_seed.svg")
const STAGE_2_SPROUT: Texture2D = preload("res://assets/crops/stages/stage_2_sprout.svg")
const STAGE_3_GROWING: Texture2D = preload("res://assets/crops/stages/stage_3_growing.svg")
const STAGE_4_VEG: Texture2D = preload("res://assets/crops/stages/stage_4_mature_veg.svg")

const CROP_PATHS := {
	"carrot": "res://assets/crops/carrots/carrot.svg",
	"tomato": "res://assets/crops/tomatoes/tomato.svg",
	"potato": "res://assets/crops/potatoes/potato.svg",
	"strawberry": "res://assets/crops/strawberries/strawberry.svg",
	"sunflower": "res://assets/crops/flowers/sunflower.svg",
	"rose": "res://assets/crops/flowers/rose.svg"
}

## Every crop in the catalogue has art now, so a plot is drawable whenever
## the catalogue knows the id — not only for the original six hand-listed
## crops (that list used to blank out newer crops such as potato variants).
func _has_crop_art(crop_id: String) -> bool:
	if crop_id.is_empty():
		return false
	return GameState.crop_catalog.has(crop_id) or CROP_PATHS.has(crop_id)

const STAGE4_CACHE: Dictionary = {}

var _pulse_clock := 0.0
var _is_ready := false
var _stage4_cache: Dictionary = {}
var _ready_glow: Sprite2D = null
var bed_label: BedLabel

@onready var crop_sprite: Sprite2D = $Crop
@onready var soil_sprite: Sprite2D = $Soil
@onready var pot_sprite: Sprite2D = $PlantPot
@onready var compacted_soil: Sprite2D = $SoilCompact

func _ready() -> void:
	GameState.state_changed.connect(refresh)
	_ensure_glow()
	_ensure_bed_label()
	refresh()

## One shared three-line label (crop / status / bed number) for every bed.
func _ensure_bed_label() -> void:
	if is_instance_valid(bed_label):
		return
	# Retire the old single-line labels from the scene if they are present.
	for legacy_name in ["PlantName", "WaterMark"]:
		var legacy := get_node_or_null(legacy_name)
		if is_instance_valid(legacy):
			legacy.queue_free()
	bed_label = BedLabel.new()
	bed_label.name = "BedLabel"
	bed_label.block_offset = label_offset
	# Labels live on the absolute (z_as_relative = false) world-label layer so a
	# crop, player or prop can never render on top of the text.
	bed_label.z_as_relative = false
	bed_label.z_index = 120
	add_child(bed_label)

func _ensure_glow() -> void:
	if is_instance_valid(_ready_glow):
		return
	_ready_glow = Sprite2D.new()
	_ready_glow.texture = preload("res://assets/environment/decorations/shadow_soft.svg")
	_ready_glow.scale = Vector2(0.9, 0.62)
	_ready_glow.modulate = Color(1.0, 0.94, 0.62, 0.0)
	_ready_glow.position = Vector2(0, -10)
	_ready_glow.z_index = -1
	add_child(_ready_glow)
	move_child(_ready_glow, 1)

func _process(delta: float) -> void:
	if not is_instance_valid(crop_sprite) or crop_sprite.texture == null:
		if is_instance_valid(_ready_glow):
			_ready_glow.modulate.a = 0.0
		return
	_pulse_clock += delta * (3.4 if _is_ready else 2.0)
	var bob := sin(_pulse_clock) * (2.6 if _is_ready else 1.2)
	crop_sprite.position.y = _crop_base_y + bob
	if is_instance_valid(_ready_glow):
		var target := 0.34 if _is_ready else 0.0
		_ready_glow.modulate.a = move_toward(_ready_glow.modulate.a, target + sin(_pulse_clock * 0.7) * 0.06 * (1.0 if _is_ready else 0.0), delta * 2.4)

var _crop_base_y := -14.0

func _stage4_texture(crop_id: String) -> Texture2D:
	if _stage4_cache.has(crop_id):
		return _stage4_cache[crop_id]
	var path := "res://assets/crops/stages/%s_stage_4.svg" % crop_id
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	if tex == null:
		tex = STAGE_4_VEG
	_stage4_cache[crop_id] = tex
	return tex

## The fixed number shown in "Garden Bed N". It never depends on crop state,
## so planting, watering, fertilizing or harvesting cannot change it.
func _label_number() -> int:
	return bed_number if bed_number > 0 else plot_index + 1

func refresh() -> void:
	var source_plots := GameState.greenhouse_plots if is_greenhouse else GameState.plots
	if plot_index < 0 or plot_index >= source_plots.size():
		crop_sprite.texture = null
		if is_instance_valid(bed_label):
			bed_label.set_bed(_label_number(), {})
		_is_ready = false
		return

	var plot: Dictionary = source_plots[plot_index]
	var crop_id := str(plot.get("crop", ""))
	var watered := bool(plot.get("watered", false))
	var prepared := bool(plot.get("prepared", true))
	var fresh := bool(plot.get("fresh_soil", false))
	pot_sprite.visible = bool(plot.get("potted", false))
	compacted_soil.visible = not prepared and not fresh
	var crop: Dictionary = GameState.crop_catalog.get(crop_id, {})
	var growth_days := maxi(1, int(plot.get("growth_days", int(crop.get("growth_days", 1)))))
	var growth := int(plot.get("growth", 0))
	var ready_to_harvest := not crop_id.is_empty() and growth >= growth_days
	_is_ready = ready_to_harvest

	# The label always shows this bed's real state: name, status, bed number.
	if is_instance_valid(bed_label):
		bed_label.set_bed(_label_number(), plot)

	if not prepared:
		soil_sprite.texture = SOIL_FRESH if fresh else SOIL_DRY
		soil_sprite.modulate = Color(0.86, 0.84, 0.78, 1.0) if not fresh else Color.WHITE
	else:
		soil_sprite.texture = SOIL_WATERED if watered else SOIL_DRY
		soil_sprite.modulate = Color.WHITE

	if not _has_crop_art(crop_id):
		crop_sprite.texture = null
		return

	# Draw the crop stage. The text above the bed is owned by bed_label.

	if ready_to_harvest:
		crop_sprite.texture = _stage4_texture(crop_id)
		crop_sprite.scale = Vector2(0.62, 0.62)
		_crop_base_y = -6.0
		crop_sprite.position.y = _crop_base_y
	else:
		var ratio := float(growth) / float(growth_days)
		if growth == 0:
			crop_sprite.texture = STAGE_1_SEED
			crop_sprite.scale = Vector2(0.55, 0.55)
			_crop_base_y = 0.0
		elif ratio < 0.45:
			crop_sprite.texture = STAGE_2_SPROUT
			crop_sprite.scale = Vector2(0.56, 0.56)
			_crop_base_y = -1.0
		elif ratio < 0.78:
			crop_sprite.texture = STAGE_3_GROWING
			crop_sprite.scale = Vector2(0.58, 0.58)
			_crop_base_y = -3.0
		else:
			crop_sprite.texture = _stage4_texture(crop_id)
			crop_sprite.scale = Vector2(0.58, 0.58)
			_crop_base_y = -5.0
		crop_sprite.position.y = _crop_base_y
