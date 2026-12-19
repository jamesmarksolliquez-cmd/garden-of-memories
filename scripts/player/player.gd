extends CharacterBody2D

const WALK_SPEED := 155.0
const MOVE_ACCELERATION := 1150.0
const MOVE_DECELERATION := 1500.0
const WALK_CYCLE_DISTANCE := 76.0
const REFILL_DURATION := 2.5
const RIG_BASE_SCALE := 0.58

const PART_TEXTURES := {
	"front": {
		"torso": preload("res://assets/characters/player/parts/torso_front.svg"),
		"head": preload("res://assets/characters/player/parts/head_front.svg"),
		"hat": preload("res://assets/characters/player/parts/hat_front.svg"),
		"leg": preload("res://assets/characters/player/parts/leg_front.svg"),
		"arm": preload("res://assets/characters/player/parts/arm_front.svg")
	},
	"back": {
		"torso": preload("res://assets/characters/player/parts/torso_back.svg"),
		"head": preload("res://assets/characters/player/parts/head_back.svg"),
		"hat": preload("res://assets/characters/player/parts/hat_back.svg"),
		"leg": preload("res://assets/characters/player/parts/leg_back.svg"),
		"arm": preload("res://assets/characters/player/parts/arm_back.svg")
	},
	"side": {
		"torso": preload("res://assets/characters/player/parts/torso_side.svg"),
		"head": preload("res://assets/characters/player/parts/head_side.svg"),
		"hat": preload("res://assets/characters/player/parts/hat_side.svg"),
		"leg": preload("res://assets/characters/player/parts/leg_side.svg"),
		"arm": preload("res://assets/characters/player/parts/arm_side.svg")
	}
}

const ACTION_PROP_TEXTURES := {
	"shovel": preload("res://assets/characters/player/parts/prop_shovel.svg"),
	"rake": preload("res://assets/characters/player/parts/prop_rake.svg"),
	"plant": preload("res://assets/characters/player/parts/prop_trowel.svg"),
	"water": preload("res://assets/characters/player/parts/prop_watering_can.svg"),
	"pour": preload("res://assets/characters/player/parts/prop_water_bucket_empty.svg"),
	"fertilize": preload("res://assets/characters/player/parts/prop_fertilizer_bag.svg"),
	"pot": preload("res://assets/characters/player/parts/prop_plant_pot.svg"),
	"pickup": preload("res://assets/characters/player/parts/prop_keepsake.svg"),
	"wheelbarrow": preload("res://assets/characters/player/parts/prop_wheelbarrow.svg")
}

const BASKET_EMPTY_TEX: Texture2D = preload("res://assets/characters/player/parts/prop_harvest_basket.svg")
const BASKET_FULL_TEX: Texture2D = preload("res://assets/characters/player/parts/prop_harvest_basket_full.svg")
const BUCKET_EMPTY_TEX: Texture2D = preload("res://assets/characters/player/bucket_empty.svg")
const BUCKET_HALF_TEX: Texture2D = preload("res://assets/characters/player/bucket_half.svg")
const BUCKET_FULL_TEX: Texture2D = preload("res://assets/characters/player/bucket_full.svg")
const PROP_BUCKET_EMPTY_TEX: Texture2D = preload("res://assets/characters/player/parts/prop_water_bucket_empty.svg")
const PROP_BUCKET_HALF_TEX: Texture2D = preload("res://assets/characters/player/parts/prop_water_bucket_half.svg")
const PROP_BUCKET_FULL_TEX: Texture2D = preload("res://assets/characters/player/parts/prop_water_bucket_full.svg")
const PROP_WHEELBARROW_TEX: Texture2D = preload("res://assets/characters/player/parts/prop_wheelbarrow.svg")

const HELD_TOOL_TEXTURES := {
	"watering_can": preload("res://assets/characters/player/parts/prop_watering_can.svg"),
	"garden_shovel": preload("res://assets/characters/player/parts/prop_shovel.svg"),
	"hand_trowel": preload("res://assets/characters/player/parts/prop_trowel.svg"),
	"garden_rake": preload("res://assets/characters/player/parts/prop_rake.svg"),
	"fertilizer": preload("res://assets/characters/player/parts/prop_fertilizer_bag.svg"),
	"plant_pot": preload("res://assets/characters/player/parts/prop_plant_pot.svg"),
	"wheelbarrow": PROP_WHEELBARROW_TEX,
	"water_bucket": PROP_BUCKET_EMPTY_TEX
}

const TOOL_ATTACH_CONFIG := {
	"watering_can": {"front": Vector2(6, 2), "side": Vector2(8, 0), "back": Vector2(4, 0), "rot_f": 0.15, "rot_s": 0.08, "scale": 0.72},
	"garden_shovel": {"front": Vector2(3, -3), "side": Vector2(5, -4), "back": Vector2(3, -4), "rot_f": -0.25, "rot_s": -0.45, "scale": 0.82},
	"hand_trowel": {"front": Vector2(2, 2), "side": Vector2(4, 1), "back": Vector2(2, 1), "rot_f": -0.15, "rot_s": -0.30, "scale": 0.70},
	"garden_rake": {"front": Vector2(3, -4), "side": Vector2(5, -5), "back": Vector2(3, -4), "rot_f": -0.22, "rot_s": -0.40, "scale": 0.84},
	"fertilizer": {"front": Vector2(2, 3), "side": Vector2(4, 2), "back": Vector2(2, 2), "rot_f": 0.08, "rot_s": 0.12, "scale": 0.72},
	"plant_pot": {"front": Vector2(-4, 4), "side": Vector2(6, 2), "back": Vector2(0, 2), "rot_f": 0.0, "rot_s": 0.05, "scale": 0.72},
	"water_bucket": {"front": Vector2(3, 5), "side": Vector2(4, 5), "back": Vector2(3, 4), "rot_f": 0.04, "rot_s": 0.0, "scale": 0.72},
	"wheelbarrow": {"front": Vector2(-18, 12), "side": Vector2(22, 10), "back": Vector2(-18, 8), "rot_f": 0.0, "rot_s": 0.0, "scale": 0.88}
}

const ACTION_DURATIONS := {
	"shovel": 0.55,
	"rake": 0.58,
	"plant": 0.52,
	"water": 0.60,
	"pour": 0.60,
	"fertilize": 0.55,
	"refill": 0.62,
	"harvest": 0.52,
	"harvest_veg": 0.54,
	"harvest_fruit": 0.50,
	"pot": 0.50,
	"wheelbarrow": 0.58,
	"pickup": 0.50,
	"talk": 0.55
}

var step_clock := 0.0
var idle_clock := 0.0
var walk_blend := 0.0
var walk_direction := Vector2.DOWN
var facing_name := "front"

# Touch control input (set externally by GardenGame)
var touch_move_direction: Vector2 = Vector2.ZERO

var action_timer := 0.0
var action_duration := 0.52
var action_elapsed := 0.0
var active_action := ""
var is_creek_refilling := false
var movement_locked := false
# Forces the next animation build to render the current pose regardless of
# action timing, so a brand-new action is always visible for one full frame.
var _pose_dirty := false
var basket_carry_timer := 0.0
var _last_equipped_tool := ""
var _tool_switch_pop := 1.0

@onready var shadow: Sprite2D = $Shadow
@onready var visual_rig: Node2D = $VisualRig
@onready var body_pivot: Node2D = $VisualRig/BodyPivot
@onready var far_arm_pivot: Node2D = $VisualRig/BodyPivot/FarArmPivot
@onready var far_arm_sprite: Sprite2D = $VisualRig/BodyPivot/FarArmPivot/ArmSprite
@onready var near_arm_pivot: Node2D = $VisualRig/BodyPivot/NearArmPivot
@onready var near_arm_sprite: Sprite2D = $VisualRig/BodyPivot/NearArmPivot/ArmSprite
@onready var hand_socket: Node2D = $VisualRig/BodyPivot/NearArmPivot/HandSocket
@onready var action_prop: Sprite2D = $VisualRig/BodyPivot/NearArmPivot/HandSocket/ActionProp
@onready var far_leg_pivot: Node2D = $VisualRig/BodyPivot/FarLegPivot
@onready var far_leg_sprite: Sprite2D = $VisualRig/BodyPivot/FarLegPivot/LegSprite
@onready var near_leg_pivot: Node2D = $VisualRig/BodyPivot/NearLegPivot
@onready var near_leg_sprite: Sprite2D = $VisualRig/BodyPivot/NearLegPivot/LegSprite
@onready var torso_sprite: Sprite2D = $VisualRig/BodyPivot/TorsoSprite
@onready var head_pivot: Node2D = $VisualRig/BodyPivot/HeadPivot
@onready var head_sprite: Sprite2D = $VisualRig/BodyPivot/HeadPivot/HeadSprite
@onready var hat_sprite: Sprite2D = $VisualRig/BodyPivot/HeadPivot/HatSprite
@onready var basket_carry: Sprite2D = $VisualRig/BodyPivot/BasketCarry
@onready var refill_bucket: Sprite2D = $RefillBucket
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	GameState.state_changed.connect(_apply_outfit)
	_last_equipped_tool = GameState.selected_tool
	_apply_outfit()
	_apply_view_pose()

func _apply_outfit() -> void:
	if _last_equipped_tool != GameState.selected_tool:
		_last_equipped_tool = GameState.selected_tool
		_tool_switch_pop = 0.65
	var outfit: Dictionary = GameState.OUTFITS.get(GameState.selected_outfit, GameState.OUTFITS["sage"])
	var tint: Color = outfit.get("tint", Color.WHITE)
	if is_instance_valid(torso_sprite):
		torso_sprite.modulate = tint
	if is_instance_valid(hat_sprite):
		hat_sprite.modulate = tint
	var arm_tint := Color("#d8e4bb") if GameState.garden_gloves_worn else tint.lerp(Color.WHITE, 0.35)
	if is_instance_valid(far_arm_sprite):
		far_arm_sprite.modulate = arm_tint
	if is_instance_valid(near_arm_sprite):
		near_arm_sprite.modulate = arm_tint

func set_camera_bounds(bounds: Rect2i) -> void:
	if not is_instance_valid(camera):
		return
	camera.limit_left = bounds.position.x
	camera.limit_top = bounds.position.y
	camera.limit_right = bounds.end.x
	camera.limit_bottom = bounds.end.y

func face_toward(world_pos: Vector2) -> void:
	var delta_pos := world_pos - global_position
	if delta_pos.length_squared() > 4.0:
		walk_direction = delta_pos.normalized()
		_resolve_facing_name(true)
		_apply_view_pose()

func get_facing_name() -> String:
	return facing_name

func is_carrying_basket() -> bool:
	return GameState.selected_tool == "harvest_basket" or basket_carry_timer > 0.0 or active_action in ["harvest", "harvest_veg", "harvest_fruit"]

func get_visual_state() -> Dictionary:
	var held_vis := false
	if is_instance_valid(action_prop) and action_prop.visible:
		held_vis = true
	elif is_instance_valid(basket_carry) and basket_carry.visible:
		held_vis = true
	return {
		"facing": facing_name,
		"rig_scale_x": visual_rig.scale.x if is_instance_valid(visual_rig) else 0.0,
		"walk_blend": walk_blend,
		"step_clock": step_clock,
		"active_action": active_action,
		"carrying_basket": is_carrying_basket(),
		"basket_visible": basket_carry.visible if is_instance_valid(basket_carry) else false,
		"action_prop_visible": action_prop.visible if is_instance_valid(action_prop) else false,
		"held_tool_id": GameState.selected_tool,
		"held_tool_visible": held_vis
	}

func play_action(action_name: String, target_pos: Vector2 = Vector2.INF) -> void:
	if target_pos != Vector2.INF:
		face_toward(target_pos)
	active_action = action_name
	action_duration = float(ACTION_DURATIONS.get(action_name, 0.52))
	action_timer = action_duration
	action_elapsed = 0.0
	_pose_dirty = true
	if action_name in ["harvest", "harvest_veg", "harvest_fruit"]:
		basket_carry_timer = 2.4
	_spawn_action_particles(action_name, target_pos)
	_apply_view_pose()

func begin_creek_refill() -> bool:
	if is_creek_refilling:
		return false
	active_action = "refill"
	is_creek_refilling = true
	action_duration = REFILL_DURATION
	action_timer = REFILL_DURATION
	action_elapsed = 0.0
	movement_locked = true
	velocity = Vector2.ZERO
	walk_direction = Vector2.UP
	_resolve_facing_name(true)
	refill_bucket.texture = BUCKET_EMPTY_TEX
	refill_bucket.position = Vector2(15, -14)
	refill_bucket.visible = true
	_apply_view_pose()
	return true

func finish_creek_refill() -> void:
	if not is_creek_refilling:
		return
	is_creek_refilling = false
	active_action = ""
	action_timer = 0.0
	action_elapsed = 0.0
	movement_locked = false
	refill_bucket.visible = false
	_apply_view_pose()

func _spawn_action_particles(action_name: String, target_pos: Vector2 = Vector2.INF) -> void:
	var burst := CPUParticles2D.new()
	burst.one_shot = true
	burst.explosiveness = 0.85
	burst.amount = 10
	burst.lifetime = 0.48
	var offset := walk_direction.normalized() * 18.0
	if target_pos != Vector2.INF:
		var to_target := (target_pos - global_position)
		if to_target.length() > 1.0:
			offset = to_target.normalized() * minf(24.0, to_target.length() * 0.45)
	burst.position = offset + Vector2(0, -14)
	burst.direction = Vector2(offset.x * 0.04, -1.0).normalized()
	burst.spread = 65.0 if action_name == "water" else 105.0
	burst.initial_velocity_min = 28.0
	burst.initial_velocity_max = 62.0
	burst.gravity = Vector2(0, 140)
	burst.scale_amount_min = 2.4
	burst.scale_amount_max = 4.4
	match action_name:
		"water", "refill":
			burst.color = Color("#74d2e6")
			burst.position = offset + Vector2(0, -20)
			burst.direction = Vector2(walk_direction.x * 0.4, 0.85).normalized()
		"plant", "pot", "shovel", "rake":
			burst.color = Color("#8f6743")
		"harvest", "harvest_veg", "harvest_fruit", "wheelbarrow", "pickup":
			burst.color = Color("#f5cf63")
		"fertilize":
			burst.color = Color("#9ad06a")
		"talk":
			burst.color = Color("#ffe599")
			burst.amount = 6
			burst.position = Vector2(0, -44)
		_:
			burst.color = Color("#a8d68d")
	add_child(burst)
	burst.emitting = true
	get_tree().create_timer(0.65).timeout.connect(func() -> void:
		if is_instance_valid(burst):
			burst.queue_free())

func _physics_process(delta: float) -> void:
	idle_clock += delta
	if _tool_switch_pop < 1.0:
		_tool_switch_pop = move_toward(_tool_switch_pop, 1.0, delta * 5.0)
	if basket_carry_timer > 0.0:
		basket_carry_timer = maxf(0.0, basket_carry_timer - delta)

	if action_timer > 0.0:
		action_timer -= delta
		action_elapsed += delta
		if action_timer <= 0.0 and not is_creek_refilling:
			active_action = ""
			action_elapsed = 0.0
	if _pose_dirty:
		# The first frame of a new action is shown at its opening pose even when
		# a long frame already overshot the action's duration.
		action_elapsed = 0.0
		action_timer = maxf(action_timer, 0.0001)

	if movement_locked:
		velocity = Vector2.ZERO
		walk_blend = move_toward(walk_blend, 0.0, delta * 10.0)
		_animate_rig()
		return

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := input_dir.normalized() if input_dir.length_squared() > 0.001 else Vector2.ZERO
	# Combine keyboard and touch input
	if touch_move_direction.length_squared() > 0.001:
		direction = touch_move_direction.normalized()
	var target_velocity := direction * WALK_SPEED
	var rate := MOVE_ACCELERATION if direction != Vector2.ZERO else MOVE_DECELERATION
	velocity = velocity.move_toward(target_velocity, rate * delta)

	if direction != Vector2.ZERO:
		walk_direction = direction
		_resolve_facing_name(false)
		# Allow walking away smoothly after initial interaction beat
		if active_action != "" and not is_creek_refilling and action_elapsed >= 0.24:
			active_action = ""
			action_timer = 0.0

	move_and_slide()

	var actual_velocity := get_real_velocity()
	var speed := actual_velocity.length()
	var moving := speed > 14.0
	if moving:
		step_clock = wrapf(step_clock + speed * delta * TAU / WALK_CYCLE_DISTANCE, 0.0, TAU)
		walk_blend = move_toward(walk_blend, 1.0, delta * 10.0)
	else:
		walk_blend = move_toward(walk_blend, 0.0, delta * 9.0)
		if walk_blend <= 0.02:
			step_clock = 0.0

	_animate_rig()

func _resolve_facing_name(force_immediate: bool) -> void:
	var ax := absf(walk_direction.x)
	var ay := absf(walk_direction.y)
	var bias := 0.0 if force_immediate else 0.12
	var was_side := facing_name in ["left", "right"]
	var choose_side := ax > 0.05 and (ax >= ay - (bias if was_side else -bias * 0.5))
	if force_immediate:
		choose_side = ax > 0.05 and ax >= ay
	if choose_side:
		facing_name = "left" if walk_direction.x < 0.0 else "right"
	elif walk_direction.y < 0.0:
		facing_name = "back"
	else:
		facing_name = "front"

func _apply_view_pose() -> void:
	var view := "side" if facing_name in ["left", "right"] else facing_name
	var textures: Dictionary = PART_TEXTURES[view]
	torso_sprite.texture = textures["torso"]
	head_sprite.texture = textures["head"]
	hat_sprite.texture = textures["hat"]
	far_leg_sprite.texture = textures["leg"]
	near_leg_sprite.texture = textures["leg"]
	far_arm_sprite.texture = textures["arm"]
	near_arm_sprite.texture = textures["arm"]

	if facing_name == "left":
		visual_rig.scale = Vector2(-RIG_BASE_SCALE, RIG_BASE_SCALE)
	else:
		visual_rig.scale = Vector2(RIG_BASE_SCALE, RIG_BASE_SCALE)

	# Configure part anchors and depth order per view
	if view == "side":
		far_arm_pivot.position = Vector2(-2, -47)
		near_arm_pivot.position = Vector2(2, -47)
		far_leg_pivot.position = Vector2(-2, -22)
		near_leg_pivot.position = Vector2(2, -22)
		far_arm_sprite.modulate = far_arm_sprite.modulate.lerp(Color(0.84, 0.84, 0.86), 0.35)
		far_leg_sprite.modulate = Color(0.85, 0.85, 0.87, 1.0)
		_set_body_draw_order([far_arm_pivot, far_leg_pivot, near_leg_pivot, torso_sprite, head_pivot, basket_carry, near_arm_pivot])
		basket_carry.position = Vector2(18, -28)
		basket_carry.scale = Vector2(0.72, 0.72)
	elif view == "back":
		far_arm_pivot.position = Vector2(-20, -48)
		near_arm_pivot.position = Vector2(20, -48)
		far_leg_pivot.position = Vector2(-8, -22)
		near_leg_pivot.position = Vector2(8, -22)
		far_leg_sprite.modulate = Color.WHITE
		_apply_outfit()
		_set_body_draw_order([basket_carry, far_leg_pivot, near_leg_pivot, torso_sprite, far_arm_pivot, near_arm_pivot, head_pivot])
		basket_carry.position = Vector2(0, -28)
		basket_carry.scale = Vector2(0.74, 0.74)
	else:
		far_arm_pivot.position = Vector2(-20, -48)
		near_arm_pivot.position = Vector2(20, -48)
		far_leg_pivot.position = Vector2(-8, -22)
		near_leg_pivot.position = Vector2(8, -22)
		far_leg_sprite.modulate = Color.WHITE
		_apply_outfit()
		_set_body_draw_order([far_leg_pivot, near_leg_pivot, torso_sprite, far_arm_pivot, head_pivot, near_arm_pivot, basket_carry])
		basket_carry.position = Vector2(0, -28)
		basket_carry.scale = Vector2(0.78, 0.78)

	var carry := is_carrying_basket() and active_action in ["", "harvest", "harvest_veg", "harvest_fruit"]
	# The Wheelbarrow is carried in the same cradle as the harvest basket, so
	# it must count as a visibly held tool for the active pose.
	var carrying_wheelbarrow := GameState.selected_tool == "wheelbarrow" and int(GameState.inventory.get("wheelbarrow", 0)) > 0
	basket_carry.visible = carry
	if carry:
		var has_crops := GameState.has_harvested_produce() or basket_carry_timer > 0.0 or active_action in ["harvest", "harvest_veg", "harvest_fruit"]
		basket_carry.texture = BASKET_FULL_TEX if has_crops else BASKET_EMPTY_TEX

func _set_body_draw_order(parts: Array) -> void:
	# Keep every player part on the same Z plane so the world can Y-sort the
	# complete character against trees, furniture, roofs, and other scenery.
	for part in parts:
		if part is CanvasItem:
			(part as CanvasItem).z_index = 0
	for index in range(parts.size()):
		if body_pivot.get_child(index) != parts[index]:
			body_pivot.move_child(parts[index], index)

func _animate_rig() -> void:
	_apply_view_pose()

	# Baseline idle breathing
	var breath := sin(idle_clock * 2.6) * 0.85
	var arm_idle := sin(idle_clock * 2.6 - 0.5) * 0.025
	var body_y := breath
	var body_rot := 0.0
	var head_rot := sin(idle_clock * 1.3) * 0.014
	var far_leg_rot := 0.0
	var near_leg_rot := 0.0
	var far_leg_y := -22.0
	var near_leg_y := -22.0
	var far_leg_sy := 1.0
	var near_leg_sy := 1.0
	var far_arm_rot := arm_idle
	var near_arm_rot := -arm_idle
	var far_arm_y := -48.0
	var near_arm_y := -48.0
	var prop_rot := 0.0

	var is_side := facing_name in ["left", "right"]
	if is_side:
		far_arm_y = -47.0
		near_arm_y = -47.0

	# Blended walking kinematics driven by actual distance traveled
	if walk_blend > 0.005:
		var stride := sin(step_clock)
		var double_beat := absf(cos(step_clock))
		body_y = lerpf(body_y, -double_beat * 2.1, walk_blend)
		if is_side:
			var lift_near := maxf(0.0, cos(step_clock))
			var lift_far := maxf(0.0, -cos(step_clock))
			near_leg_rot = stride * 0.42 * walk_blend
			far_leg_rot = -stride * 0.42 * walk_blend
			near_leg_y = -22.0 - lift_near * 3.4 * walk_blend
			far_leg_y = -22.0 - lift_far * 3.4 * walk_blend
			near_arm_rot = -stride * 0.35 * walk_blend
			far_arm_rot = stride * 0.35 * walk_blend
			body_rot = 0.045 * walk_blend
			head_rot = -0.025 * walk_blend + sin(step_clock * 2.0) * 0.015 * walk_blend
		else:
			var lift_r := maxf(0.0, stride)
			var lift_l := maxf(0.0, -stride)
			near_leg_y = -22.0 - lift_r * 4.4 * walk_blend
			far_leg_y = -22.0 - lift_l * 4.4 * walk_blend
			near_leg_sy = 1.0 - maxf(0.0, -stride) * 0.08 * walk_blend
			far_leg_sy = 1.0 - maxf(0.0, stride) * 0.08 * walk_blend
			near_arm_rot = stride * 0.22 * walk_blend
			far_arm_rot = stride * 0.22 * walk_blend
			near_arm_y = -48.0 - stride * 1.8 * walk_blend
			far_arm_y = -48.0 + stride * 1.8 * walk_blend
			body_rot = stride * 0.026 * walk_blend
			head_rot = -stride * 0.015 * walk_blend

	# Carrying harvest basket arm cradle pose
	if is_carrying_basket() and active_action == "":
		if is_side:
			near_arm_rot = lerpf(near_arm_rot, -0.58, 0.85)
			far_arm_rot = lerpf(far_arm_rot, -0.45, 0.85)
		else:
			near_arm_rot = 0.36
			far_arm_rot = -0.36
		basket_carry.position.y = -27.5 + sin(step_clock * 2.0) * 1.2 * walk_blend

	# Action prop & persistent held tool visibility + choreography
	var view := "side" if is_side else facing_name
	var equipped := GameState.selected_tool
	var has_equipped := equipped != "none" and equipped != "harvest_basket" and int(GameState.inventory.get(equipped, 0)) > 0
	action_prop.visible = false
	if is_creek_refilling:
		_animate_creek_refill_pose(body_y, body_rot, head_rot, near_arm_rot, far_arm_rot, near_leg_sy, far_leg_sy)
		return

	if active_action == "" and has_equipped and HELD_TOOL_TEXTURES.has(equipped):
		var cfg: Dictionary = TOOL_ATTACH_CONFIG.get(equipped, {})
		var tex: Texture2D = HELD_TOOL_TEXTURES[equipped]
		if equipped == "water_bucket":
			tex = PROP_BUCKET_EMPTY_TEX
			if GameState.bucket_water >= GameState.MAX_WATER:
				tex = PROP_BUCKET_FULL_TEX
			elif GameState.bucket_water > 0:
				tex = PROP_BUCKET_HALF_TEX
		action_prop.texture = tex
		action_prop.position = cfg.get(view, Vector2(4, 2))
		var base_s := float(cfg.get("scale", 0.74)) * _tool_switch_pop
		action_prop.scale = Vector2(base_s, base_s)
		prop_rot = float(cfg.get("rot_s" if is_side else "rot_f", 0.0))
		if equipped == "wheelbarrow":
			near_arm_rot = -0.62 if is_side else 0.28
			far_arm_rot = -0.58 if is_side else -0.28
		elif equipped == "plant_pot":
			near_arm_rot = -0.45 if is_side else 0.30
			far_arm_rot = -0.45 if is_side else -0.30
		action_prop.visible = true
	else:
		action_prop.position = Vector2.ZERO
		action_prop.scale = Vector2(0.78 * _tool_switch_pop, 0.78 * _tool_switch_pop)

	if active_action != "" and action_duration > 0.0:
		var t := clampf(action_elapsed / action_duration, 0.0, 1.0)
		var ease_io := sin(t * PI)
		if ACTION_PROP_TEXTURES.has(active_action):
			action_prop.texture = ACTION_PROP_TEXTURES[active_action]
			action_prop.visible = true
			# The bucket stays in hand for the whole pour beat, matching the
			# held Water Bucket and never flashing back to another tool.
			if active_action == "pour":
				var pour_cfg: Dictionary = TOOL_ATTACH_CONFIG.get("water_bucket", {})
				action_prop.position = pour_cfg.get(view, Vector2(3, 5))
				action_prop.scale = Vector2(0.72 * _tool_switch_pop, 0.72 * _tool_switch_pop)
		elif has_equipped and HELD_TOOL_TEXTURES.has(equipped) and active_action not in ["talk", "pickup", "harvest", "harvest_veg", "harvest_fruit"]:
			action_prop.texture = HELD_TOOL_TEXTURES[equipped]
			action_prop.visible = true

		match active_action:
			"shovel":
				# Wind-up -> thrust into soil -> lift
				var swing := -1.15 * sin(minf(t * 2.5, 1.0) * PI * 0.5) if t < 0.35 else lerpf(-1.15, 0.85, smoothstep(0.35, 0.65, t))
				if t > 0.65:
					swing = lerpf(0.85, 0.0, smoothstep(0.65, 1.0, t))
				near_arm_rot = swing if is_side else -absf(swing) * 0.75
				far_arm_rot = swing * 0.7 if is_side else absf(swing) * 0.55
				body_rot = (0.18 if is_side else 0.08) * smoothstep(0.3, 0.65, t) * (1.0 - smoothstep(0.75, 1.0, t))
				body_y += 4.5 * smoothstep(0.35, 0.65, t) * (1.0 - smoothstep(0.7, 1.0, t))
				prop_rot = 0.25 if t > 0.35 else -0.35
			"rake":
				var stroke := sin(t * TAU * 2.0)
				near_arm_rot = (-0.55 + stroke * 0.45) if is_side else (stroke * 0.38)
				far_arm_rot = (-0.45 + stroke * 0.40) if is_side else (-stroke * 0.32)
				body_rot = (0.14 if is_side else 0.04 * stroke) * ease_io
				body_y += 2.5 * ease_io
			"plant":
				# Crouch and tuck seed gently into soil
				body_y += 9.5 * ease_io
				near_leg_sy = 1.0 - 0.16 * ease_io
				far_leg_sy = 1.0 - 0.16 * ease_io
				near_leg_y += 3.0 * ease_io
				far_leg_y += 3.0 * ease_io
				body_rot = (0.16 if is_side else 0.0) * ease_io
				var pat := sin(t * PI * 3.0) * 0.22
				near_arm_rot = (-0.75 + pat) if is_side else (0.35 + pat)
				far_arm_rot = -0.35 * ease_io if is_side else -0.25 * ease_io
			"water":
				# Lean gently and tilt watering can forward to pour
				body_rot = (0.10 if is_side else 0.0) * ease_io
				near_arm_rot = (-0.95 if is_side else -0.65) * ease_io
				prop_rot = 0.58 * ease_io
				body_y += 2.0 * ease_io
			"fertilize":
				# Wrist-shake nutrient sprinkle
				var shake := sin(t * PI * 6.0) * 0.32
				near_arm_rot = (-0.85 + shake) if is_side else (-0.55 + shake)
				prop_rot = shake * 0.8
				body_y += 2.0 * ease_io
			"refill":
				# Show the tool being used at the station: the can draws water,
				# while the bucket pours its carried load into the barrel.
				if equipped == "water_bucket":
					action_prop.texture = PROP_BUCKET_EMPTY_TEX
					if GameState.bucket_water >= GameState.MAX_WATER:
						action_prop.texture = PROP_BUCKET_FULL_TEX
					elif GameState.bucket_water > 0:
						action_prop.texture = PROP_BUCKET_HALF_TEX
				else:
					action_prop.texture = HELD_TOOL_TEXTURES.get(equipped, HELD_TOOL_TEXTURES["watering_can"])
				action_prop.visible = true
				body_y += 6.5 * sin(t * PI)
				near_arm_rot = -0.8 * sin(t * PI)
			"harvest", "harvest_veg":
				# Crouch to grip and pull vegetable up into basket
				var pull := smoothstep(0.40, 0.72, t)
				var crouch := sin(minf(t * 1.4, 1.0) * PI)
				body_y += 8.5 * crouch - 3.5 * pull * (1.0 - t)
				near_leg_sy = 1.0 - 0.14 * crouch
				far_leg_sy = 1.0 - 0.14 * crouch
				near_arm_rot = (-0.75 * crouch + 0.35 * pull) if is_side else (0.45 * crouch)
				far_arm_rot = (-0.65 * crouch) if is_side else (-0.45 * crouch)
			"harvest_fruit":
				# Reach forward/up and pluck fruit smoothly into basket
				var pluck := sin(t * PI)
				near_arm_rot = (-1.35 * pluck) if is_side else (-0.95 * pluck)
				far_arm_rot = (-0.45 * pluck) if is_side else (-0.35 * pluck)
				body_rot = (0.08 if is_side else 0.0) * pluck
				head_rot = -0.06 * pluck
			"pot":
				body_y += 7.0 * ease_io
				near_arm_rot = -0.65 * ease_io if is_side else 0.35 * ease_io
				far_arm_rot = -0.65 * ease_io if is_side else -0.35 * ease_io
			"wheelbarrow":
				action_prop.position = TOOL_ATTACH_CONFIG["wheelbarrow"].get(view, Vector2(-18, 10))
				body_rot = (0.14 if is_side else 0.0) * ease_io
				near_arm_rot = -0.75 * ease_io
				far_arm_rot = -0.75 * ease_io
			"pickup":
				# Bend knees to pick up object, then raise gently
				body_y += 9.0 * sin(t * PI)
				near_leg_sy = 1.0 - 0.15 * sin(t * PI)
				far_leg_sy = 1.0 - 0.15 * sin(t * PI)
				near_arm_rot = (-0.85 * sin(t * PI)) if is_side else (0.4 * sin(t * PI))
				action_prop.visible = t >= 0.38
			"talk":
				# Friendly wave & warm nod toward NPC
				var wave := sin(t * PI * 4.0) * 0.30
				near_arm_rot = (-2.15 + wave) if is_side else (-2.35 + wave)
				head_rot = sin(t * PI * 2.0) * 0.07
				body_y -= 1.2 * ease_io

	# Apply final transforms smoothly
	body_pivot.position = Vector2(0, body_y)
	body_pivot.rotation = body_rot
	head_pivot.rotation = head_rot
	far_leg_pivot.position.y = far_leg_y
	near_leg_pivot.position.y = near_leg_y
	far_leg_pivot.rotation = far_leg_rot
	near_leg_pivot.rotation = near_leg_rot
	far_leg_pivot.scale = Vector2(1.0, far_leg_sy)
	near_leg_pivot.scale = Vector2(1.0, near_leg_sy)
	far_arm_pivot.position.y = far_arm_y
	near_arm_pivot.position.y = near_arm_y
	far_arm_pivot.rotation = far_arm_rot
	near_arm_pivot.rotation = near_arm_rot
	action_prop.rotation = prop_rot
	# The opening pose has been rendered; normal timing resumes next frame.
	_pose_dirty = false

	if is_instance_valid(shadow):
		var shadow_scale := clampf(1.0 - body_y * 0.012, 0.82, 1.12)
		shadow.scale = Vector2(RIG_BASE_SCALE * shadow_scale, RIG_BASE_SCALE * shadow_scale)

func _animate_creek_refill_pose(body_y: float, _body_rot: float, _head_rot: float, _near_arm_rot: float, _far_arm_rot: float, _near_leg_sy: float, _far_leg_sy: float) -> void:
	var dip := smoothstep(0.15, 0.75, action_elapsed)
	var lift := smoothstep(1.65, 2.25, action_elapsed)
	var crouch := dip * (1.0 - lift * 0.85)
	body_pivot.position = Vector2(0, body_y + 8.5 * crouch)
	body_pivot.rotation = 0.0
	head_pivot.rotation = 0.06 * crouch
	far_leg_pivot.scale = Vector2(1.0, 1.0 - 0.16 * crouch)
	near_leg_pivot.scale = Vector2(1.0, 1.0 - 0.16 * crouch)
	near_arm_pivot.rotation = -0.65 * crouch
	far_arm_pivot.rotation = 0.65 * crouch

	refill_bucket.position = Vector2(15, lerpf(-14.0, -28.0, dip) + 15.0 * lift)
	if action_elapsed >= 1.55:
		refill_bucket.texture = BUCKET_FULL_TEX
	elif action_elapsed >= 1.15:
		refill_bucket.texture = BUCKET_HALF_TEX
	else:
		refill_bucket.texture = BUCKET_EMPTY_TEX
