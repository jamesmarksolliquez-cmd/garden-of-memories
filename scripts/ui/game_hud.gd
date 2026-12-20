extends CanvasLayer

signal menu_requested
signal sleep_requested
signal interact_requested

const INK := Color("#2e4437")
const LEAF := Color("#4c7557")
const CREAM := Color("#f8f2e2")
const DARK_GREEN := Color("#4b634b")
const GOLD := Color("#c88628")

var quest_box: VBoxContainer
var top_labels: Dictionary = {}
var missions_top_btn: Button
var hint_label: Label
var toast_label: Label
var toast_time := 0.0
var shade: ColorRect
var modal_root: Control
var modal: PanelContainer
var modal_title: Label
var modal_body: VBoxContainer
var modal_scroll: ScrollContainer
var category_nav: HBoxContainer
var shop_balance_label: Label
var touch_pad: Control
var equip_bar_panel: PanelContainer
var equip_slots_row: HBoxContainer
var equip_name_label: Label
var recommended_tool_id := ""
var active_panel_id := ""
var shop_category := "tools"
var inventory_category := "tools"
var hint_is_indoor := false
var _category_icon_cache: Dictionary = {}

var pending_display_mode := "windowed"
var pending_resolution := "1280x720"
var pending_vsync := true

# --- Mobile responsive scaling ---
var ui_scale: float = 1.0
var is_mobile_ui: bool = false

func _ready() -> void:
	_build_hud()
	get_viewport().size_changed.connect(_on_viewport_resized)
	GameState.state_changed.connect(_refresh)
	GameState.notice.connect(_show_toast)
	GameState.chapter_changed.connect(_on_chapter_changed)
	GameState.story_finished.connect(_on_story_finished)
	GameState.level_up.connect(_on_level_up)
	GameState.mission_ready_to_claim.connect(_on_mission_ready)
	_refresh()

	# --- Mobile responsive UI scaling ---
	var vs: Vector2 = get_viewport().size
	is_mobile_ui = vs.x <= 960 or vs.y <= 600
	if is_mobile_ui:
		ui_scale = 0.85
		_apply_mobile_ui_scaling()

func _process(delta: float) -> void:
	if toast_time > 0.0:
		toast_time -= delta
		if toast_time <= 0.0:
			toast_label.hide()

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 0)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(layout)

	layout.add_child(_build_top_bar())
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(spacer)
	layout.add_child(_build_equip_bar())
	layout.add_child(_build_toolbar())

	_build_quest_card(root)
	_build_hint(root)
	_build_modal(root)
	_build_touch_controls(root)

func _build_top_bar() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = 54
	panel.add_theme_stylebox_override("panel", _style(Color("#f7f1df"), 0, 10))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)

	row.add_child(_label("GARDEN OF MEMORIES", 16, INK))
	top_labels["level"] = _label("Lv 1", 14, LEAF)
	row.add_child(top_labels["level"])
	var xp := ProgressBar.new()
	xp.custom_minimum_size = Vector2(90, 12)
	xp.max_value = 100
	xp.show_percentage = false
	top_labels["xp"] = xp
	row.add_child(xp)

	top_labels["seed"] = _label("Seed: Carrot", 13, DARK_GREEN)
	row.add_child(top_labels["seed"])
	top_labels["tool"] = _label("Tool: Hand Trowel", 13, Color("#76583d"))
	row.add_child(top_labels["tool"])
	top_labels["water"] = _label("Can: 10/10", 13, Color("#2f6e80"))
	row.add_child(top_labels["water"])

	var fill := Control.new()
	fill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(fill)

	top_labels["coins"] = _label("35 coins", 15, INK)
	row.add_child(top_labels["coins"])
	top_labels["day"] = _label("Day 1", 14, INK)
	row.add_child(top_labels["day"])
	missions_top_btn = _button("Missions", open_missions, Color("#6b8c6b"), 90)
	row.add_child(missions_top_btn)
	row.add_child(_button("Journal", open_journal, Color("#82936c"), 80))
	row.add_child(_button("Settings", open_settings, Color("#a77d4c"), 86))
	return panel

func _build_equip_bar() -> Control:
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	equip_bar_panel = PanelContainer.new()
	equip_bar_panel.add_theme_stylebox_override("panel", _bordered_style(Color(0.97, 0.94, 0.86, 0.95), Color("#cbb993"), 14, 6))
	holder.add_child(equip_bar_panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	equip_bar_panel.add_child(col)

	equip_name_label = _label("Hand Trowel  ·  Tap or press 1-9 to switch tools", 12, INK)
	equip_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(equip_name_label)

	equip_slots_row = HBoxContainer.new()
	equip_slots_row.alignment = BoxContainer.ALIGNMENT_CENTER
	equip_slots_row.add_theme_constant_override("separation", 6)
	col.add_child(equip_slots_row)
	return holder

func _rebuild_equip_bar() -> void:
	if not is_instance_valid(equip_slots_row):
		return
	for child in equip_slots_row.get_children():
		equip_slots_row.remove_child(child)
		child.queue_free()

	var slots := GameState.get_toolbar_slots()
	for i in range(slots.size()):
		var tool_id := slots[i]
		var owned := int(GameState.inventory.get(tool_id, 0))
		var is_owned := owned > 0
		var is_selected := GameState.selected_tool == tool_id and is_owned
		var is_rec := recommended_tool_id == tool_id and is_owned and not is_selected
		var is_locked := not is_owned and not GameState.is_tool_unlocked(tool_id)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(52, 50)
		btn.disabled = not is_owned
		if is_owned:
			btn.tooltip_text = "%s (%d)" % [GameState.item_display_name(tool_id), owned]
		elif is_locked:
			btn.tooltip_text = "%s (LOCKED — %s)" % [GameState.item_display_name(tool_id), GameState.tool_unlock_hint(tool_id)]
		else:
			btn.tooltip_text = "%s (Available to purchase at the Village Market)" % GameState.item_display_name(tool_id)
		var bg := Color("#dff0d5") if is_selected else (Color("#f7eed4") if is_rec else (Color("#f1e9d5") if is_owned else Color("#dad5c7")))
		var border := Color("#3e6e49") if is_selected else (Color("#3b8599") if is_rec else (Color("#c5b48f") if is_owned else Color("#b5afa0")))
		var normal_sb := _bordered_style(bg, border, 10, 4)
		if is_selected or is_rec:
			normal_sb.set_border_width_all(3)
		btn.add_theme_stylebox_override("normal", normal_sb)
		var hover_sb := normal_sb.duplicate() as StyleBoxFlat
		hover_sb.bg_color = bg.lightened(0.08)
		btn.add_theme_stylebox_override("hover", hover_sb)
		btn.add_theme_stylebox_override("disabled", _bordered_style(Color(0.84, 0.82, 0.77, 0.72), Color("#b5afa0"), 10, 4))
		if is_owned:
			btn.pressed.connect(func() -> void:
				if GameState.equip_tool(tool_id):
					AudioManager.play_sfx("interact"))

		var icon_path := _item_icon_path(tool_id)
		if not icon_path.is_empty():
			var icon := TextureRect.new()
			icon.texture = load(icon_path)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.custom_minimum_size = Vector2(30, 30)
			icon.position = Vector2(11, 10)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon.modulate = Color.WHITE if is_owned else Color(0.65, 0.65, 0.65, 0.5)
			btn.add_child(icon)

		if i < 9:
			var key_lbl := _label(str(i + 1), 10, INK if is_owned else Color("#7a7a70"))
			key_lbl.position = Vector2(5, 2)
			key_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(key_lbl)

		var badge_text := ""
		if not is_owned:
			badge_text = "LOCKED" if is_locked else "BUY"
		elif tool_id == "watering_can":
			badge_text = "%d/%d" % [GameState.watering_can_water, GameState.MAX_WATER]
		elif tool_id == "water_bucket":
			badge_text = "%d/%d" % [GameState.bucket_water, GameState.MAX_WATER]
		elif tool_id in ["fertilizer", "plant_pot"]:
			badge_text = "×%d" % owned
		if not badge_text.is_empty():
			var badge := _label(badge_text, 10, Color("#245a6b") if tool_id in ["watering_can", "water_bucket"] else INK)
			badge.position = Vector2(4, 34)
			badge.custom_minimum_size = Vector2(44, 14)
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(badge)

		equip_slots_row.add_child(btn)

	# Seed quick-switch chip beside equipment slots
	var seed_id := GameState.selected_seed
	var seed_count := int(GameState.inventory.get(seed_id, 0))
	var seed_btn := Button.new()
	seed_btn.custom_minimum_size = Vector2(64, 50)
	seed_btn.tooltip_text = "Switch Seed (Q or Tap)"
	seed_btn.add_theme_stylebox_override("normal", _bordered_style(Color("#f4ebd2"), Color("#8e7248"), 10, 4))
	seed_btn.pressed.connect(func() -> void:
		if GameState.cycle_selected_seed(1):
			AudioManager.play_sfx("interact"))
	var seed_icon := TextureRect.new()
	var s_path := _item_icon_path(seed_id)
	if not s_path.is_empty():
		seed_icon.texture = load(s_path)
	seed_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seed_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seed_icon.custom_minimum_size = Vector2(28, 28)
	seed_icon.position = Vector2(18, 5)
	seed_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seed_btn.add_child(seed_icon)
	var q_lbl := _label("Q", 10, LEAF)
	q_lbl.position = Vector2(5, 2)
	q_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seed_btn.add_child(q_lbl)
	var sc_lbl := _label("×%d" % seed_count, 10, INK)
	sc_lbl.position = Vector2(4, 34)
	sc_lbl.custom_minimum_size = Vector2(56, 14)
	sc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seed_btn.add_child(sc_lbl)
	equip_slots_row.add_child(seed_btn)

	if is_instance_valid(equip_name_label):
		var tool_name := "Hands Free" if GameState.selected_tool == "none" else GameState.item_display_name(GameState.selected_tool)
		var rec_hint := ""
		if not recommended_tool_id.is_empty() and recommended_tool_id != GameState.selected_tool and int(GameState.inventory.get(recommended_tool_id, 0)) > 0:
			rec_hint = "  ·  Suggested: %s" % GameState.item_display_name(recommended_tool_id)
		equip_name_label.text = "%s%s" % [tool_name, rec_hint]

func set_recommended_tool(tool_id: String) -> void:
	if recommended_tool_id == tool_id:
		return
	recommended_tool_id = tool_id
	_rebuild_equip_bar()

func _build_toolbar() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = 46
	panel.add_theme_stylebox_override("panel", _style(Color("#f7f1df"), 0, 6))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	row.add_child(_button("Inventory", open_inventory, Color("#5f8760"), 100))
	row.add_child(_button("Missions", open_missions, Color("#6b8b6e"), 92))
	row.add_child(_button("Map", open_map, Color("#748d80"), 72))
	row.add_child(_button("Save", _save_now, Color("#8c7660"), 72))
	row.add_child(_button("Sleep", open_sleep_confirm, Color("#667d91"), 72))
	row.add_child(_button("Menu", menu_requested.emit, Color("#6c7665"), 72))
	return panel

func _build_quest_card(root: Control) -> void:
	var card := PanelContainer.new()
	card.position = Vector2(14, 66)
	card.custom_minimum_size = Vector2(256, 10)
	card.add_theme_stylebox_override("panel", _style(Color(0.97, 0.94, 0.86, 0.94), 14, 12))
	root.add_child(card)
	quest_box = VBoxContainer.new()
	quest_box.add_theme_constant_override("separation", 5)
	card.add_child(quest_box)

func _build_hint(root: Control) -> void:
	# Compact bottom-centre prompt: keeps the play area clear (no empty
	# panel in the corner when nothing is nearby).
	hint_label = _label("WASD / arrows to walk · E or Click to interact", 14, INK)
	hint_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	hint_label.offset_left = -230
	hint_label.offset_right = 230
	hint_label.offset_top = -196
	hint_label.offset_bottom = -160
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	hint_label.clip_text = true
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_label.add_theme_stylebox_override("normal", _style(Color(0.97, 0.94, 0.86, 0.9), 11, 6))
	root.add_child(hint_label)

	toast_label = _label("", 14, CREAM)
	toast_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	toast_label.position = Vector2(-270, -198)
	toast_label.custom_minimum_size = Vector2(540, 32)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_stylebox_override("normal", _style(Color("#31483b"), 12, 8))
	toast_label.hide()
	root.add_child(toast_label)

func _build_touch_controls(root: Control) -> void:
	touch_pad = Control.new()
	touch_pad.custom_minimum_size = Vector2(164, 164)
	# Touch controls are handled by GardenGame's joystick system;
	# this HUD pad stays hidden to avoid duplicate/overlapping controls.
	touch_pad.visible = false
	root.add_child(touch_pad)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 5)
	touch_pad.add_child(grid)
	grid.add_child(_touch_cell("", ""))
	grid.add_child(_touch_cell("↑", "move_up"))
	grid.add_child(_touch_cell("", ""))
	grid.add_child(_touch_cell("←", "move_left"))
	grid.add_child(_touch_cell("↓", "move_down"))
	grid.add_child(_touch_cell("→", "move_right"))
	var interact := _touch_cell("E", "interact")
	interact.position = Vector2(172, 94)
	interact.custom_minimum_size = Vector2(54, 54)
	touch_pad.add_child(interact)
	_layout_touch_pad(root)

	root.resized.connect(_layout_touch_pad.bind(root))

func _touch_cell(caption: String, action: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(46, 46)
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_stylebox_override("normal", _style(Color(0.3, 0.43, 0.34, 0.82), 12, 4))
	if action.is_empty():
		button.disabled = true
	elif action == "interact":
		button.button_down.connect(func() -> void: interact_requested.emit())
	else:
		button.button_down.connect(func() -> void: Input.action_press(action))
		button.button_up.connect(func() -> void: Input.action_release(action))
	return button

func _layout_touch_pad(root: Control) -> void:
	if is_instance_valid(touch_pad):
		touch_pad.position = Vector2(16, root.size.y - 188)

func _build_modal(root: Control) -> void:
	shade = ColorRect.new()
	shade.color = Color(0.10, 0.16, 0.12, 0.58)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.hide()
	root.add_child(shade)

	modal_root = Control.new()
	modal_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(modal_root)

	modal = PanelContainer.new()
	modal.custom_minimum_size = Vector2(680, 490)
	modal.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	modal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	modal.add_theme_stylebox_override("panel", _style(CREAM, 20, 20))
	modal_root.add_child(modal)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	modal.add_child(column)

	var heading := HBoxContainer.new()
	modal_title = _label("Garden", 24, INK)
	modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(modal_title)
	heading.add_child(_button("Close", _close_modal, Color("#77866d"), 84))
	column.add_child(heading)
	column.add_child(HSeparator.new())
	category_nav = HBoxContainer.new()
	category_nav.add_theme_constant_override("separation", 8)
	category_nav.visible = false
	column.add_child(category_nav)
	shop_balance_label = _label("", 12, GOLD)
	shop_balance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	shop_balance_label.visible = false
	column.add_child(shop_balance_label)

	modal_scroll = ScrollContainer.new()
	modal_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	modal_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(modal_scroll)

	modal_body = VBoxContainer.new()
	modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_body.add_theme_constant_override("separation", 9)
	modal_scroll.add_child(modal_body)
	_fit_store_modal()

func _fit_store_modal() -> void:
	if not is_instance_valid(modal):
		return
	var window_size: Vector2 = get_window().size
	var design_size := Vector2(
		float(ProjectSettings.get_setting("display/window/size/viewport_width")),
		float(ProjectSettings.get_setting("display/window/size/viewport_height"))
	)
	var scale_factor := maxf(0.1, minf(window_size.x / design_size.x, window_size.y / design_size.y))
	var width: float = minf(940.0, maxf(240.0, window_size.x - 24.0))
	var max_height: float = 720.0 if window_size.x < 600.0 else 540.0
	var height: float = minf(max_height, maxf(250.0, window_size.y - 24.0))
	var layout_size := Vector2(width, height)
	modal.custom_minimum_size = layout_size
	modal.size = layout_size
	modal.pivot_offset = layout_size * 0.5
	modal.scale = Vector2.ONE / scale_factor
	var layout_view_size: Vector2 = get_viewport().get_visible_rect().size
	modal.position = (layout_view_size - layout_size) * 0.5
	var margin := 12 if window_size.x < 520.0 else 16
	modal.add_theme_stylebox_override("panel", _style(CREAM, 18, margin))

## Sizes a non-store modal (e.g. the mission-complete screen) to a comfortable
## width while never exceeding the visible viewport — long guide text and the
## NEXT shopping preview wrap inside instead of overflowing the screen.
func _fit_wide_modal(desired_width: float, desired_height: float) -> void:
	if not is_instance_valid(modal):
		return
	var view := get_viewport().get_visible_rect().size
	var width: float = minf(desired_width, maxf(280.0, view.x - 48.0))
	var height: float = minf(desired_height, maxf(260.0, view.y - 48.0))
	modal.custom_minimum_size = Vector2(width, height)
	modal.size = Vector2(width, height)
	modal.pivot_offset = Vector2.ZERO
	modal.scale = Vector2.ONE
	modal.position = (view - modal.size) * 0.5

func _on_viewport_resized() -> void:
	if not is_instance_valid(modal) or not is_instance_valid(shade) or not shade.visible:
		return
	if active_panel_id not in ["inventory", "shop"]:
		return
	var saved_scroll := modal_scroll.scroll_vertical
	_fit_store_modal()
	if active_panel_id == "shop":
		open_shop()
	else:
		open_inventory()
	modal_scroll.scroll_vertical = saved_scroll

func _apply_mobile_ui_scaling() -> void:
	# Scale fonts and button sizes for mobile touch friendliness
	if not is_instance_valid(quest_box):
		return
	# Make mission labels larger on mobile
	for child in quest_box.get_children():
		if child is Label:
			var sz: float = child.get_theme_font_size_override("font_size")
			if sz > 0:
				child.add_theme_font_size_override("font_size", int(sz * 1.15))

func _refresh() -> void:
	if not is_instance_valid(quest_box):
		return
	for child in quest_box.get_children():
		quest_box.remove_child(child)
		child.queue_free()

	var m := GameState.current_mission()
	var ready_claim := GameState.is_current_mission_complete()
	if m.is_empty():
		quest_box.add_child(_label("FREE GARDENING", 11, LEAF))
		quest_box.add_child(_label("All 40 Missions Complete!", 15, INK))
		quest_box.add_child(_label("Keep growing & exploring at your own pace.", 12, DARK_GREEN))
	else:
		var num := mini(GameState.mission_index + 1, GameState.missions_data.size())
		quest_box.add_child(_label("MISSION %d / %d" % [num, GameState.missions_data.size()], 11, GOLD if ready_claim else LEAF))
		var m_title := _label(str(m.title), 16, INK)
		m_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		quest_box.add_child(m_title)
		for line in GameState.mission_objective_lines():
			var obj := _label(line, 12, DARK_GREEN)
			obj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			quest_box.add_child(obj)
		# Smart guide headline: what to buy first / how many coins are missing.
		var guide_head := GameState.mission_guide_headline(m)
		if not guide_head.is_empty():
			var gh := _label(guide_head, 11, Color("#8a5a1c") if "need" in guide_head.to_lower() or "more needed" in guide_head.to_lower() else Color("#4c7557"))
			gh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			quest_box.add_child(gh)
		if ready_claim:
			var claim_btn := _button("CLAIM REWARD", _claim_current_mission, GOLD, 180)
			quest_box.add_child(claim_btn)

	quest_box.add_child(_label("Daily watering: %d/3" % mini(GameState.daily_watered, 3), 11, Color("#687d63")))
	quest_box.add_child(_label(GameState.basket_weight_text(), 11, Color("#687d63")))

	top_labels["level"].text = "Lv %d" % GameState.level
	top_labels["xp"].max_value = GameState.level * 100
	top_labels["xp"].value = GameState.xp
	var seed_name := str(GameState.crop_catalog.get(GameState.selected_crop_id(), {}).get("name", "Carrot"))
	top_labels["seed"].text = "Seed: %s" % seed_name
	top_labels["tool"].text = "Tool: %s" % GameState.item_display_name(GameState.selected_tool)
	top_labels["water"].text = "Can: %d/%d" % [GameState.watering_can_water, GameState.MAX_WATER]
	top_labels["coins"].text = "%d coins" % GameState.coins
	top_labels["day"].text = "Day %d" % GameState.day

	if is_instance_valid(missions_top_btn):
		missions_top_btn.text = "Claim!" if ready_claim else "Missions"

	_rebuild_equip_bar()

	if is_instance_valid(modal) and shade.visible:
		match active_panel_id:
			"inventory": open_inventory()
			"shop": open_shop()
			"flower_shop": open_flower_shop()
			"tool_rack": open_tool_rack()
			"missions": open_missions()
			"journal": open_journal()
			"storage": open_storage()
			"kitchen": open_kitchen()
			"wardrobe": open_wardrobe()

func set_interaction_hint(value: String) -> void:
	if not is_instance_valid(hint_label):
		return
	var indoor := GameState.current_location != "garden"
	if indoor != hint_is_indoor:
		hint_is_indoor = indoor
		if indoor:
			hint_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			hint_label.custom_minimum_size = Vector2(260, 42)
			hint_label.offset_left = -278
			hint_label.offset_right = -18
			hint_label.offset_top = 64
			hint_label.offset_bottom = 106
			hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		else:
			hint_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
			hint_label.offset_left = -230
			hint_label.offset_right = 230
			hint_label.offset_top = -196
			hint_label.offset_bottom = -160
			hint_label.custom_minimum_size = Vector2(0, 0)
			hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			hint_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	hint_label.text = value
	# Stay readable while something is actionable; fade right back out when
	# the player is only wandering so the world art is never covered.
	hint_label.modulate.a = 1.0 if not value.begins_with("WASD") else 0.0

func is_modal_open() -> bool:
	return is_instance_valid(shade) and shade.visible

func _on_chapter_changed(index: int) -> void:
	if GameState.is_new_game_launch or GameState.story_complete:
		return
	AudioManager.play_sfx("quest")
	var chapters: Array = GameState.story_data.get("chapters", [])
	if index < chapters.size():
		var chapter: Dictionary = chapters[index]
		show_dialogue("Chapter %d · %s" % [index + 1, str(chapter.title)], str(chapter.intro), "res://assets/characters/grandfather/grandfather.svg")

func _on_mission_ready(mission: Dictionary) -> void:
	AudioManager.play_sfx("quest")
	# Non-blocking on purpose: the reward is announced and stays claimable from
	# the Missions panel / HUD. Popping the reward screen here interrupted the
	# player mid-chore (for example right after filling a bucket at the creek).
	_show_toast("Mission complete: %s — Claim Reward in Missions!" % str(mission.get("title", "")))

func _on_story_finished() -> void:
	show_ending()

func _on_level_up(new_level: int) -> void:
	AudioManager.play_sfx("level_up")
	_show_toast("Level %d reached! Bonus +10 coins." % new_level)

func _show_toast(message: String) -> void:
	if not is_instance_valid(toast_label):
		return
	toast_label.text = message
	toast_label.show()
	toast_time = 3.5

func _save_now() -> void:
	_show_toast("Garden saved!" if GameState.save_game() else "Could not write save file.")

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if is_instance_valid(shade) and shade.visible:
		return
	var keycode := (event as InputEventKey).keycode
	if keycode < KEY_1 or keycode > KEY_9:
		return
	var slot_index := int(keycode) - int(KEY_1)
	if GameState.equip_tool_by_slot(slot_index):
		AudioManager.play_sfx("interact")
		get_viewport().set_input_as_handled()

func _open_panel(title: String, panel_id: String = "") -> void:
	active_panel_id = panel_id
	modal_title.text = title
	shop_balance_label.visible = panel_id == "shop"
	if panel_id in ["inventory", "shop"]:
		_fit_store_modal()
	else:
		modal.custom_minimum_size = Vector2(680, 490)
		modal.size = Vector2(680, 490)
		modal.pivot_offset = Vector2.ZERO
		modal.scale = Vector2.ONE
		modal.position = (get_viewport().get_visible_rect().size - modal.size) * 0.5
		modal.add_theme_stylebox_override("panel", _style(CREAM, 20, 20))
	category_nav.visible = panel_id in ["inventory", "shop"]
	if category_nav.visible:
		_build_category_tabs(panel_id == "shop")
	for child in modal_body.get_children():
		modal_body.remove_child(child)
		child.queue_free()
	shade.show()

func _build_category_tabs(is_shop: bool) -> void:
	for child in category_nav.get_children():
		category_nav.remove_child(child)
		child.queue_free()
	var selected := shop_category if is_shop else inventory_category
	var compact_tabs: bool = get_window().size.x < 560
	category_nav.add_theme_constant_override("separation", 6 if compact_tabs else 8)
	var categories := [
		{"id": "tools", "label": "Gardening Tools", "icon": "res://assets/ui/icons/watering_can.svg"},
		{"id": "supplies", "label": "Seeds & Supplies", "icon": "res://assets/crops/seeds/carrot_seed.svg"},
		{"id": "harvest", "label": "Sell Harvest" if is_shop else "Harvest", "icon": "res://assets/ui/icons/harvest_basket.svg"}
	]
	for category in categories:
		var active := str(category.id) == selected
		var button := _button(str(category.label), _select_category.bind(is_shop, str(category.id)), LEAF if active else Color("#8a967c"), 0)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 36
		if not compact_tabs:
			button.icon = _compact_category_icon(str(category.icon))
		else:
			button.tooltip_text = str(category.label)
		button.add_theme_font_size_override("font_size", 10 if compact_tabs else 11)
		category_nav.add_child(button)

func _select_category(is_shop: bool, category_id: String) -> void:
	if is_shop:
		shop_category = category_id
		open_shop()
	else:
		inventory_category = category_id
		open_inventory()
	modal_scroll.scroll_vertical = 0

func _close_modal() -> void:
	active_panel_id = ""
	shade.hide()

# --- Inventory & Seed Selection (Phase 9) ---

func open_inventory() -> void:
	_open_panel("Inventory", "inventory")
	var tool_name := "Hands Free" if GameState.selected_tool == "none" else GameState.item_display_name(GameState.selected_tool)
	var status := PanelContainer.new()
	status.add_theme_stylebox_override("panel", _style(Color("#e6eddc"), 8, 6))
	var status_label := _label("Tool: %s   ·   Seed: %s   ·   %s" % [tool_name, GameState.item_display_name(GameState.selected_seed), GameState.basket_weight_text()], 12, LEAF)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_child(status_label)
	modal_body.add_child(status)

	var keys := GameState.inventory.keys()
	keys.sort()
	var item_grid := _create_item_grid()
	var shown_count := 0
	for raw_key in keys:
		var item_id := str(raw_key)
		var count := int(GameState.inventory[item_id])
		if count <= 0 or _inventory_category_for_item(item_id) != inventory_category:
			continue
		var is_selected_seed := item_id == GameState.selected_seed
		var is_selected_tool := item_id == GameState.selected_tool

		var is_active_item := is_selected_seed or is_selected_tool
		var card := PanelContainer.new()
		var bg_col := Color("#e2edd9") if is_active_item else Color("#efe7d2")
		var border_col := Color("#4c7557") if is_active_item else Color("#cfc2a4")
		var card_style := _bordered_style(bg_col, border_col, 8, 6)
		card_style.set_border_width_all(3 if is_active_item else 1)
		card.add_theme_stylebox_override("panel", card_style)
		card.tooltip_text = GameState.item_description(item_id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)

		var icon_path := _item_icon_path(item_id)
		if icon_path.is_empty():
			icon_path = "res://assets/ui/icons/memory_leaf.svg"
		var icon := TextureRect.new()
		icon.texture = load(icon_path)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(32, 32)
		row.add_child(icon)

		var text_stack := VBoxContainer.new()
		text_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_stack.add_theme_constant_override("separation", 1)
		row.add_child(text_stack)
		var title_text := GameState.item_display_name(item_id)
		if item_id == "watering_can":
			title_text = "Watering Can"
		var lbl := _label(title_text, 13, INK)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_stack.add_child(lbl)
		var meta_text := "×%d" % count
		if is_selected_tool:
			meta_text += "   ·   EQUIPPED"
		if item_id == "watering_can":
			meta_text += "   ·   %d/%d water" % [GameState.watering_can_water, GameState.MAX_WATER]
		elif item_id == "water_bucket":
			meta_text += "   ·   %d/%d water" % [GameState.bucket_water, GameState.MAX_WATER]
		elif item_id == "garden_storage_box":
			meta_text += "   ·   Portable storage"
		elif item_id == "memory_lantern":
			meta_text += "   ·   Place at lantern spot"
		elif item_id == "fertilizer":
			meta_text += "   ·   Crop growth"
		elif GameState.is_tool_item(item_id) and not GameState.can_equip_tool(item_id):
			meta_text += "   ·   Used at the creek"
		elif GameState.item_sell_price(item_id) > 0:
			meta_text += "   ·   %d coins each" % GameState.item_sell_price(item_id)
		var meta := _label(meta_text, 10, DARK_GREEN)
		meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_stack.add_child(meta)

		if item_id.ends_with("_seed") and not GameState.crop_for_seed_item(item_id).is_empty():
			if is_selected_seed:
				row.add_child(_label("Selected", 11, LEAF))
			else:
				row.add_child(_compact_button("Select", _select_seed.bind(item_id), LEAF, 68))
		elif GameState.can_equip_tool(item_id):
			var is_equipped := GameState.selected_tool == item_id
			var equip_action: Callable = _equip_tool.bind(item_id)
			if is_equipped:
				equip_action = _unequip_tool
			var equip_button := _compact_button("Unequip" if is_equipped else "Equip", equip_action, Color("#77866d") if is_equipped else LEAF, 76)
			row.add_child(equip_button)
		elif item_id == "garden_gloves":
			var gloves_button := _compact_button("Remove" if GameState.garden_gloves_worn else "Wear", func() -> void:
				if GameState.set_garden_gloves_worn(not GameState.garden_gloves_worn):
					open_inventory()
			, LEAF, 76)
			row.add_child(gloves_button)
		elif item_id == "garden_storage_box":
			row.add_child(_compact_button("Open", open_storage, Color("#a77d4c"), 68))
		elif GameState.item_sell_price(item_id) > 0:
			row.add_child(_compact_button("Sell 1", _sell_one.bind(item_id), Color("#a77d4c"), 60))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_grid.add_child(card)
		shown_count += 1

	# Unowned equipment is shown honestly: LOCKED with its mission
	# requirement, or AVAILABLE TO PURCHASE with its Market price.
	var unowned_ids: Array = []
	if inventory_category == "tools":
		unowned_ids = GameState.GARDEN_TOOL_IDS.duplicate()
	elif inventory_category == "supplies":
		unowned_ids = ["plant_pot", "fertilizer"]
	for raw_tool_id in unowned_ids:
		var tool_id := str(raw_tool_id)
		if int(GameState.inventory.get(tool_id, 0)) > 0:
			continue
		var locked := not GameState.is_tool_unlocked(tool_id)
		var locked_card := PanelContainer.new()
		locked_card.add_theme_stylebox_override("panel", _bordered_style(Color("#e8e2d2"), Color("#b5afa0"), 8, 6))
		var locked_row := HBoxContainer.new()
		locked_row.add_theme_constant_override("separation", 8)
		locked_card.add_child(locked_row)
		var locked_icon_path := _item_icon_path(tool_id)
		if locked_icon_path.is_empty():
			locked_icon_path = "res://assets/ui/icons/memory_leaf.svg"
		var locked_icon := TextureRect.new()
		locked_icon.texture = load(locked_icon_path)
		locked_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		locked_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		locked_icon.custom_minimum_size = Vector2(32, 32)
		locked_icon.modulate = Color(0.65, 0.65, 0.65, 0.5)
		locked_row.add_child(locked_icon)
		var locked_stack := VBoxContainer.new()
		locked_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		locked_stack.add_theme_constant_override("separation", 1)
		locked_row.add_child(locked_stack)
		locked_stack.add_child(_label(GameState.item_display_name(tool_id), 13, Color("#77766e")))
		var locked_meta := "LOCKED · " + GameState.tool_unlock_hint(tool_id) if locked else "Available to purchase at the Village Market · %d coins" % int(GameState.SHOP_ITEMS[tool_id].get("cost", 0))
		var locked_meta_lbl := _label(locked_meta, 10, Color("#85877b"))
		locked_meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		locked_stack.add_child(locked_meta_lbl)
		locked_row.add_child(_label("LOCKED" if locked else "BUY", 11, Color("#85877b")))
		locked_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_grid.add_child(locked_card)
	modal_body.add_child(item_grid)
	if shown_count == 0:
		var empty_message := "No gardening tools yet." if inventory_category == "tools" else ("No seeds or supplies in your inventory yet." if inventory_category == "supplies" else "No harvested products yet. Harvest a ripe crop to fill this basket.")
		modal_body.add_child(_label(empty_message, 15, INK))

func _inventory_category_for_item(item_id: String) -> String:
	if GameState.item_sell_price(item_id) > 0:
		return "harvest"
	if GameState.is_tool_item(item_id) and item_id not in ["plant_pot", "fertilizer"]:
		return "tools"
	if GameState.can_equip_tool(item_id) and item_id not in ["plant_pot", "fertilizer"]:
		return "tools"
	return "supplies"

func _select_seed(seed_item_id: String) -> void:
	if GameState.select_seed(seed_item_id):
		inventory_category = "supplies"
		AudioManager.play_sfx("interact")
		_show_toast("%s selected! Approach an empty bed and press E." % GameState.item_display_name(seed_item_id))
		open_inventory()

func _equip_tool(item_id: String) -> void:
	if GameState.equip_tool(item_id):
		AudioManager.play_sfx("interact")
		open_inventory()

func _unequip_tool() -> void:
	GameState.unequip_tool()
	AudioManager.play_sfx("interact")
	open_inventory()

func _sell_one(item_id: String) -> void:
	if GameState.sell_item(item_id, 1):
		AudioManager.play_sfx("purchase")
		_show_toast("Sold %s for %d coins!" % [GameState.item_display_name(item_id), GameState.item_sell_price(item_id)])
	if shade.visible:
		if active_panel_id == "shop":
			open_shop()
		else:
			open_inventory()

# --- Missions & Claim Reward Screen (Phases 12 & 13) ---

func show_mission_complete_modal(mission: Dictionary) -> void:
	_open_panel("MISSION COMPLETE!", "mission_reward")
	# The mission-complete modal is wider than the default 680px panel so the
	# longer description / unlock text / NEXT shopping preview wrap inside it
	# instead of overflowing the screen.
	_fit_wide_modal(860.0, 540.0)
	var header := _label(str(mission.get("title", "Mission Complete")), 22, LEAF)
	modal_body.add_child(header)
	var desc := _label(str(mission.get("description", "")), 14, INK)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal_body.add_child(desc)

	var reward_box := PanelContainer.new()
	reward_box.add_theme_stylebox_override("panel", _bordered_style(Color("#f2ead3"), GOLD, 12, 14))
	var rcol := VBoxContainer.new()
	rcol.add_theme_constant_override("separation", 6)
	reward_box.add_child(rcol)
	rcol.add_child(_label("Rewards:", 16, INK))
	rcol.add_child(_label("+%d Coins" % int(mission.get("reward_coins", 0)), 17, Color("#9c651c")))
	rcol.add_child(_label("+%d XP" % int(mission.get("reward_xp", 0)), 17, LEAF))
	var unlock_txt := str(mission.get("unlock_text", ""))
	if not unlock_txt.is_empty():
		var unlock_lbl := _label("Unlock: " + unlock_txt, 14, DARK_GREEN)
		unlock_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rcol.add_child(unlock_lbl)
	modal_body.add_child(reward_box)

	# Preview the NEXT mission's shopping list so the player knows what to buy
	# (and how much it costs) the moment this reward is claimed.
	var next_idx := GameState.mission_index + 1
	if next_idx < GameState.missions_data.size() and str(GameState.missions_data[GameState.mission_index].get("id", "")) == str(mission.get("id", "")):
		var next_m: Dictionary = GameState.missions_data[next_idx]
		var next_tools: Array = GameState.mission_guide(next_m).get("tools", [])
		if not next_tools.is_empty():
			var next_box := PanelContainer.new()
			next_box.add_theme_stylebox_override("panel", _bordered_style(Color("#eef3e4"), Color("#9bb389"), 10, 10))
			var ncol := VBoxContainer.new()
			next_box.add_child(ncol)
			var next_head := _label("NEXT: %s — what to buy first" % str(next_m.get("title", "")), 13, LEAF)
			next_head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ncol.add_child(next_head)
			for t in next_tools:
				var st := GameState.guide_item_status(str(t))
				var line := str(st.line)
				if not bool(st.owned):
					var after_claim := GameState.coins + int(mission.get("reward_coins", 0))
					var unlocked_list: Array = mission.get("unlock_tools", [])
					var unlocked_for_next: bool = bool(st.unlocked) or str(t) in unlocked_list
					if unlocked_for_next:
						if after_claim >= int(st.cost):
							line = "● Buy at Market: %s — %d coins (covered by this reward ✓)" % [st.name, st.cost]
						else:
							line = "● Buy at Market: %s — %d coins (need %d more after this reward)" % [st.name, st.cost, int(st.cost) - after_claim]
				var tl := _label(line, 12, DARK_GREEN)
				tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				ncol.add_child(tl)
			modal_body.add_child(next_box)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_child(_button("CLAIM REWARD", _claim_and_close, GOLD, 200))
	modal_body.add_child(btn_row)

func _claim_current_mission() -> void:
	var m := GameState.current_mission()
	if not m.is_empty() and GameState.is_current_mission_complete():
		show_mission_complete_modal(m)

func _claim_and_close() -> void:
	var was_final := GameState.mission_index == GameState.missions_data.size() - 1
	if GameState.claim_current_mission_reward():
		AudioManager.play_sfx("reward")
		if not was_final:
			_close_modal()

func open_missions() -> void:
	_open_panel("40 Garden Missions", "missions")
	if GameState.is_current_mission_complete():
		var m := GameState.current_mission()
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _bordered_style(Color("#f5ead0"), GOLD, 12, 12))
		var row := HBoxContainer.new()
		card.add_child(row)
		var info := _label("MISSION COMPLETE! %s (+%d Coins, +%d XP)" % [str(m.title), int(m.reward_coins), int(m.reward_xp)], 14, INK)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		row.add_child(_button("CLAIM REWARD", _claim_and_close, GOLD, 140))
		modal_body.add_child(card)

	for i in range(GameState.missions_data.size()):
		var m: Dictionary = GameState.missions_data[i]
		var mid := str(m.id)
		var claimed := mid in GameState.claimed_missions
		var is_active := i == GameState.mission_index
		var status_text := "Claimed ✓" if claimed else ("Ready to Claim!" if (is_active and GameState.is_current_mission_complete()) else ("Active" if is_active else "Locked"))
		var col := LEAF if claimed else (GOLD if is_active else Color("#80887b"))
		var row_lbl := _label("%02d. %s  —  %s  (+%dg, +%d XP)" % [i + 1, str(m.title), status_text, int(m.reward_coins), int(m.reward_xp)], 13, col)
		row_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		modal_body.add_child(row_lbl)
		if is_active:
			for line in GameState.mission_objective_lines():
				modal_body.add_child(_label("    " + line, 12, DARK_GREEN))
			_add_mission_guide_card(m)

## Full step-by-step guide for the active mission: how to do it, what to buy
## at the Market (with live owned/price/coins status), and how to earn any
## shortfall. This is the in-game "smart mission" guide.
func _add_mission_guide_card(m: Dictionary) -> void:
	var guide_lines := GameState.mission_guide_lines()
	if guide_lines.is_empty():
		return
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _bordered_style(Color("#eef3e4"), Color("#9bb389"), 10, 10))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	card.add_child(col)
	col.add_child(_label("MISSION GUIDE — how to complete & what to buy", 12, LEAF))
	var headline := GameState.mission_guide_headline(m)
	if not headline.is_empty():
		var hl := _label(headline, 12, GOLD)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(hl)
	for line in guide_lines:
		var is_header := str(line).begins_with("—")
		var lbl := _label(str(line), 12, Color("#2f4a36") if not is_header else Color("#8a5a1c"))
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(lbl)
	modal_body.add_child(card)

# --- Market Shop, Flower Shop, Expansion ---

func open_shop() -> void:
	_open_panel("Market Shop", "shop")
	shop_balance_label.text = "Coins: %d" % GameState.coins
	match shop_category:
		"tools":
			var tool_grid := _create_item_grid()
			modal_body.add_child(tool_grid)
			var tool_ids := GameState.SHOP_ITEMS.keys()
			tool_ids.sort()
			for item_id in tool_ids:
				if not GameState.is_tool_item(str(item_id)):
					continue
				var item: Dictionary = GameState.SHOP_ITEMS[item_id]
				var unlocked := GameState.is_tool_unlocked(str(item_id))
				var detail := str(item.description) if unlocked else GameState.tool_unlock_hint(str(item_id))
				_add_shop_buy_card(str(item_id), str(item.name), int(item.cost), detail, not unlocked, tool_grid)
		"supplies":
			var supplies_grid := _create_item_grid()
			modal_body.add_child(supplies_grid)
			var crop_ids := GameState.crop_catalog.keys()
			crop_ids.sort()
			for crop_id in crop_ids:
				var crop: Dictionary = GameState.crop_catalog[crop_id]
				var seed_id := str(crop.seed_item)
				var unlocked := str(crop_id) in GameState.unlocked_crops
				var detail := "%s · %d days to grow" % [str(crop.category).capitalize(), int(crop.growth_days)]
				if not unlocked:
					detail = "Locked · claim the mission reward to unlock this seed."
				_add_shop_buy_card(seed_id, str(crop.name) + " Seeds", int(crop.seed_cost), detail, not unlocked, supplies_grid)
			var supply_ids := GameState.SHOP_ITEMS.keys()
			supply_ids.sort()
			for item_id in supply_ids:
				if GameState.is_tool_item(str(item_id)):
					continue
				var item: Dictionary = GameState.SHOP_ITEMS[item_id]
				var unlocked := GameState.is_tool_unlocked(str(item_id))
				var detail := str(item.description) if unlocked else GameState.tool_unlock_hint(str(item_id))
				_add_shop_buy_card(str(item_id), str(item.name), int(item.cost), detail, not unlocked, supplies_grid)
			if not GameState.garden_expanded:
				var expansion := _button("Restore 4 Lower Beds · %d coins" % GameState.GARDEN_EXPANSION_COST, _expand_garden, Color("#748d80"), 250)
				expansion.disabled = GameState.coins < GameState.GARDEN_EXPANSION_COST
				modal_body.add_child(expansion)
		"harvest":
			var harvest_grid := _create_item_grid()
			modal_body.add_child(harvest_grid)
			var item_ids := GameState.inventory.keys()
			item_ids.sort()
			var sellable_count := 0
			for item_id in item_ids:
				var count := int(GameState.inventory[item_id])
				if count <= 0 or GameState.item_sell_price(str(item_id)) <= 0:
					continue
				_add_shop_sell_card(str(item_id), count, harvest_grid)
				sellable_count += 1
			if sellable_count == 0:
				modal_body.add_child(_label("Your harvest basket is empty. Ripe crops and prepared goods will appear here.", 14, DARK_GREEN))

func open_crop_buyer() -> void:
	_open_panel("Bram's Crop Stand · Sell Harvest", "crop_buyer")
	shop_balance_label.visible = true
	shop_balance_label.text = "Coins: %d" % GameState.coins
	modal_body.add_child(_label("Bram: \"Fresh fruits, crisp vegetables, and bright blooms—I pay fair market prices!\"", 13, DARK_GREEN))
	var harvest_grid := _create_item_grid()
	modal_body.add_child(harvest_grid)
	var item_ids := GameState.inventory.keys()
	item_ids.sort()
	var sellable_count := 0
	for item_id in item_ids:
		var count := int(GameState.inventory[item_id])
		if count <= 0 or GameState.item_sell_price(str(item_id)) <= 0:
			continue
		_add_shop_sell_card(str(item_id), count, harvest_grid, true)
		sellable_count += 1
	if sellable_count == 0:
		modal_body.add_child(_label("Your harvest basket is empty. Bring harvested crops here to sell for coins.", 14, DARK_GREEN))

func _create_item_grid() -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 2 if get_window().size.x >= 760 else 1
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	return grid

func _add_shop_buy_card(item_id: String, title_text: String, price: int, detail_text: String, locked: bool = false, target: Control = null) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bg_color := Color("#eee8d9") if locked else Color("#efe7d2")
	var border_color := Color("#b8b09f") if locked else Color("#cfc2a4")
	card.add_theme_stylebox_override("panel", _bordered_style(bg_color, border_color, 8, 6))
	card.tooltip_text = detail_text
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 2)
	card.add_child(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
	var icon_path := _item_icon_path(item_id)
	if icon_path.is_empty():
		icon_path = "res://assets/ui/icons/memory_leaf.svg"
	var icon := TextureRect.new()
	icon.texture = load(icon_path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(32, 32)
	row.add_child(icon)
	var owned := int(GameState.inventory.get(item_id, 0))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 1)
	var title := _label(title_text, 13, Color("#77766e") if locked else INK)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(title)
	var status := "Owned %d · %d coins" % [owned, price]
	if locked:
		status += " · Locked"
	var meta := _label(status, 10, Color("#85877b") if locked else DARK_GREEN)
	meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(meta)
	row.add_child(info)
	var already_owned := GameState.is_tool_item(item_id) and owned > 0
	var button_text := "Locked" if locked else ("Owned" if already_owned else "Buy")
	var buy := _compact_button(button_text, _buy_item.bind(item_id, "shop"), Color("#8a8d7b") if locked else LEAF, 58 if locked else 62)
	buy.tooltip_text = detail_text
	buy.disabled = locked or already_owned or GameState.coins < price
	row.add_child(buy)
	var destination: Control = modal_body if target == null else target
	destination.add_child(card)

func _add_shop_sell_card(item_id: String, count: int, target: Control, include_sell_all: bool = false) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _bordered_style(Color("#efe7d2"), Color("#cfc2a4"), 8, 6))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	card.add_child(row)
	var icon_path := _item_icon_path(item_id)
	if icon_path.is_empty():
		icon_path = "res://assets/ui/icons/memory_leaf.svg"
	var icon := TextureRect.new()
	icon.texture = load(icon_path)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(32, 32)
	row.add_child(icon)
	var price := GameState.item_sell_price(item_id)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 1)
	var title := _label("%s ×%d" % [GameState.item_display_name(item_id), count], 13, INK)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(title)
	info.add_child(_label("%d coins each" % price, 10, DARK_GREEN))
	row.add_child(info)
	var quantity := SpinBox.new()
	quantity.min_value = 1
	quantity.max_value = count
	quantity.value = 1
	quantity.step = 1
	quantity.custom_minimum_size = Vector2(62, 32)
	var amount_input := quantity.get_line_edit()
	amount_input.custom_minimum_size.y = 30
	amount_input.add_theme_stylebox_override("normal", _bordered_style(Color("#f8f2e2"), Color("#cbb993"), 6, 2))
	amount_input.add_theme_stylebox_override("focus", _bordered_style(Color("#fff9ea"), LEAF, 6, 2))
	amount_input.add_theme_color_override("font_color", INK)
	amount_input.add_theme_color_override("caret_color", LEAF)
	row.add_child(quantity)
	row.add_child(_compact_button("Sell", _sell_quantity.bind(item_id, quantity), Color("#a77d4c"), 58))
	if include_sell_all and count > 1:
		row.add_child(_compact_button("All", _sell_all.bind(item_id, count), LEAF, 42))
	target.add_child(card)

func _sell_quantity(item_id: String, quantity: SpinBox) -> void:
	var amount := int(quantity.value) if is_instance_valid(quantity) else 0
	if GameState.sell_item(item_id, amount):
		AudioManager.play_sfx("purchase")
		_show_toast("Sold %d %s for %d coins!" % [amount, GameState.item_display_name(item_id), GameState.item_sell_price(item_id) * amount])
	if active_panel_id == "crop_buyer":
		open_crop_buyer()
	else:
		open_shop()

func _sell_all(item_id: String, count: int) -> void:
	if GameState.sell_item(item_id, count):
		AudioManager.play_sfx("purchase")
		_show_toast("Sold %d %s for %d coins!" % [count, GameState.item_display_name(item_id), GameState.item_sell_price(item_id) * count])
	if active_panel_id == "crop_buyer":
		open_crop_buyer()
	else:
		open_shop()

func open_flower_shop() -> void:
	_open_panel("Tessa's Flower Shop", "flower_shop")
	modal_body.add_child(_label("Coins: %d  |  Bring vibrant blooms and warm lantern light to the garden!" % GameState.coins, 14, DARK_GREEN))
	for crop_id in ["sunflower", "rose"]:
		var crop: Dictionary = GameState.crop_catalog[crop_id]
		var unlocked: bool = str(crop_id) in GameState.unlocked_crops
		var row := HBoxContainer.new()
		var flower_unlock_n := GameState.unlock_mission_number_for_crop(crop_id)
		var flower_lock_text := "(Unlocks in Mission %d)" % flower_unlock_n if flower_unlock_n > 0 else "(Locked)"
		var lbl := _label("%s Seeds · %d coins %s" % [str(crop.name), int(crop.seed_cost), "" if unlocked else flower_lock_text], 14, INK if unlocked else Color("#8d8c80"))
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var btn := _button("Buy 1", _buy_item.bind(str(crop.seed_item), "flower_shop"), LEAF, 82)
		btn.disabled = not unlocked
		row.add_child(btn)
		modal_body.add_child(row)
	var lrow := HBoxContainer.new()
	var lantern_cost := int(GameState.SHOP_ITEMS["memory_lantern"].cost)
	var llbl := _label("Memory Lantern · %d coins" % lantern_cost, 14, INK)
	llbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lrow.add_child(llbl)
	lrow.add_child(_button("Buy 1", _buy_item.bind("memory_lantern", "flower_shop"), Color("#a77d4c"), 82))
	modal_body.add_child(lrow)

func open_expansion_board() -> void:
	_open_panel("Garden Restoration Board", "expansion")
	if GameState.garden_expanded:
		modal_body.add_child(_label("Four lower beds are open. Use the Garden Shovel to dig each new bed before planting.", 15, LEAF))
	else:
		modal_body.add_child(_label("Restore the lower meadow and open 4 new beds for %d coins. Dig each bed with the Garden Shovel before planting." % GameState.GARDEN_EXPANSION_COST, 14, INK))
		modal_body.add_child(_button("Unlock 4 Extra Beds (%d coins)" % GameState.GARDEN_EXPANSION_COST, _expand_garden, LEAF, 260))

func open_greenhouse_bench() -> void:
	_open_panel("Greenhouse Potting Bench", "gh_bench")
	if GameState.greenhouse_restored:
		modal_body.add_child(_label("The Greenhouse is restored! All 4 indoor beds grow watered crops twice as fast each night.", 14, LEAF))
		modal_body.add_child(_label("Pour creek water from your Water Bucket into this station, then refill the Watering Can from its stored supply.", 13, DARK_GREEN))
	else:
		modal_body.add_child(_label("Grandpa's old glasshouse is dusty, and the indoor planting tables need fresh soil.", 14, INK))
		modal_body.add_child(_label("Restoring the Greenhouse unlocks 4 fast-growing indoor beds for %d coins." % GameState.GREENHOUSE_RESTORE_COST, 14, DARK_GREEN))
		modal_body.add_child(_button("Restore Greenhouse (%d coins)" % GameState.GREENHOUSE_RESTORE_COST, func() -> void:
			if GameState.restore_greenhouse():
				AudioManager.play_sfx("reward")
				open_greenhouse_bench()
		, LEAF, 270))

func _buy_item(item_id: String, refresh_id: String) -> void:
	if GameState.buy_item(item_id, 1):
		AudioManager.play_sfx("purchase")
		_show_toast("Purchased %s!" % GameState.item_display_name(item_id))
	if refresh_id == "flower_shop":
		open_flower_shop()
	elif refresh_id == "tool_rack":
		open_tool_rack()
	else:
		open_shop()

func _expand_garden() -> void:
	if GameState.expand_garden():
		AudioManager.play_sfx("reward")
		open_expansion_board()

# --- Farmhouse Functional Furniture (Sleep, Storage, Kitchen, Wardrobe, Guide) ---

func open_sleep_confirm() -> void:
	_open_panel("Rest for the Night", "sleep")
	modal_body.add_child(_label("Sleep until the next day?", 18, INK))
	modal_body.add_child(_label("Watered outdoor crops will grow 1 stage, and watered Greenhouse crops will grow 2 stages.", 14, DARK_GREEN))
	var row := HBoxContainer.new()
	row.add_child(_button("Sleep Until Morning", func() -> void:
		_close_modal()
		sleep_requested.emit()
	, Color("#567085"), 180))
	row.add_child(_button("Stay Awake", _close_modal, Color("#8c7660"), 120))
	modal_body.add_child(row)

func open_storage() -> void:
	_open_panel("Storage Chest", "storage")
	modal_body.add_child(_label("Store extra seeds, crops, or cooked goods safely.", 14, DARK_GREEN))
	modal_body.add_child(_label("In Your Basket:", 15, INK))
	var inv_keys := GameState.inventory.keys()
	inv_keys.sort()
	var any_storable := false
	for raw_id in inv_keys:
		var item_id := str(raw_id)
		if GameState.is_tool_item(item_id):
			continue
		any_storable = true
		var row := HBoxContainer.new()
		var lbl := _label("%s  ×%d" % [GameState.item_display_name(item_id), int(GameState.inventory[item_id])], 14, INK)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		row.add_child(_button("Store 1", func() -> void:
			if GameState.store_item_to_chest(item_id, 1):
				AudioManager.play_sfx("interact")
				open_storage()
		, LEAF, 90))
		modal_body.add_child(row)
	if not any_storable:
		modal_body.add_child(_label("Nothing to store right now.", 13, Color("#7b806e")))

	modal_body.add_child(HSeparator.new())
	modal_body.add_child(_label("Inside Storage Chest:", 15, INK))
	if GameState.storage.is_empty():
		modal_body.add_child(_label("The storage chest is empty.", 13, Color("#7b806e")))
	else:
		var st_keys := GameState.storage.keys()
		st_keys.sort()
		for raw_id in st_keys:
			var item_id := str(raw_id)
			var row := HBoxContainer.new()
			var lbl := _label("%s  ×%d" % [GameState.item_display_name(item_id), int(GameState.storage[item_id])], 14, INK)
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl)
			row.add_child(_button("Take 1", func() -> void:
				if GameState.retrieve_item_from_chest(item_id, 1):
					AudioManager.play_sfx("interact")
					open_storage()
			, Color("#a77d4c"), 90))
			modal_body.add_child(row)

func open_kitchen() -> void:
	_open_panel("Cozy Farmhouse Kitchen", "kitchen")
	modal_body.add_child(_label("Cook fresh recipes from your harvest and sell them at the Market for extra coins!", 14, DARK_GREEN))
	for recipe in GameState.recipes_data:
		var r: Dictionary = recipe
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _bordered_style(Color("#efe7d2"), Color("#cbbd9d"), 10, 8))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)
		var icon := TextureRect.new()
		icon.texture = load(str(r.icon))
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(36, 36)
		row.add_child(icon)
		var ing_parts: Array[String] = []
		var can_cook := true
		for ing_id in r.ingredients.keys():
			var need := int(r.ingredients[ing_id])
			var have := int(GameState.inventory.get(str(ing_id), 0))
			if have < need:
				can_cook = false
			ing_parts.append("%s %d/%d" % [GameState.item_display_name(str(ing_id)), have, need])
		var info := _label("%s (%s) · Sells %dg" % [str(r.name), ", ".join(ing_parts), int(r.sell_price)], 13, INK)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(info)
		var cook_btn := _button("Cook", func() -> void:
			if GameState.cook_recipe(str(r.id)):
				AudioManager.play_sfx("cook")
				open_kitchen()
		, LEAF, 78)
		cook_btn.disabled = not can_cook
		row.add_child(cook_btn)
		modal_body.add_child(card)

func open_wardrobe() -> void:
	_open_panel("Gardener Wardrobe", "wardrobe")
	modal_body.add_child(_label("Choose your favorite countryside gardening outfit:", 14, DARK_GREEN))
	for outfit_id in GameState.OUTFITS.keys():
		var info: Dictionary = GameState.OUTFITS[outfit_id]
		var is_eq: bool = GameState.selected_outfit == str(outfit_id)
		var row := HBoxContainer.new()
		var lbl := _label(str(info.name) + ("  (Equipped)" if is_eq else ""), 15, LEAF if is_eq else INK)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var btn := _button("Wear" if not is_eq else "Wearing", func() -> void:
			GameState.set_outfit(str(outfit_id))
			AudioManager.play_sfx("interact")
			open_wardrobe()
		, LEAF, 100)
		btn.disabled = is_eq
		row.add_child(btn)
		modal_body.add_child(row)
	var owns_gloves := int(GameState.inventory.get("garden_gloves", 0)) > 0
	modal_body.add_child(_label("Gardening Gloves are a cosmetic accessory, not a tool.", 13, DARK_GREEN))
	var gloves_row := HBoxContainer.new()
	gloves_row.add_child(_label("Gardening Gloves" + (" · Wearing" if GameState.garden_gloves_worn else ""), 14, LEAF if GameState.garden_gloves_worn else INK))
	var gloves_button := _button("Remove" if GameState.garden_gloves_worn else "Wear", func() -> void:
		if GameState.set_garden_gloves_worn(not GameState.garden_gloves_worn):
			AudioManager.play_sfx("interact")
			open_wardrobe()
	, LEAF, 100)
	gloves_button.disabled = not owns_gloves
	gloves_button.tooltip_text = "Buy Gardening Gloves from the Market" if not owns_gloves else "Wear or remove your cosmetic gloves"
	gloves_row.add_child(gloves_button)
	modal_body.add_child(gloves_row)

func open_gardening_tips(flower_focus: bool = false) -> void:
	_open_panel("Flower & Gardening Guide" if flower_focus else "Grandpa's Gardening Guide", "tips")
	var tips := [
		"1. Select a seed bag and equip the Hand Trowel in Inventory, then plant in an empty prepared bed.",
		"2. Fill the Water Bucket at the creek, pour it into the Water Station beside the beds, then equip the Watering Can to draw from the station and water your crops.",
		"3. Use the Shovel to clear weeds and dig new expansion beds. After harvesting, use the Garden Rake to refresh spent soil.",
		"4. Equip the Harvest Basket to gather mature crops. The Wheelbarrow, when unlocked, gathers several ripe nearby beds.",
		"5. Buy plant pots and fertilizer at the Shed Tool Rack. The portable Garden Storage Box is sold with Market supplies. Sleep in the Farmhouse to grow watered crops."
	]
	for t in tips:
		var lbl := _label(t, 14, INK)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		modal_body.add_child(lbl)
	# Smart shopping guide: every tool, what it is for, its mission unlock and
	# whether you own it. This answers "which tools should I buy?" at a glance.
	modal_body.add_child(HSeparator.new())
	modal_body.add_child(_label("WHAT TO BUY — Tool Shopping Guide", 16, LEAF))
	var kit_total := 0
	for starter_id in ["hand_trowel", "watering_can", "water_bucket", "harvest_basket"]:
		kit_total += int(GameState.SHOP_ITEMS[starter_id].cost)
	var kit_line := _label("Starter kit after Mission 2: Hand Trowel + Watering Can + Water Bucket + Harvest Basket = %d coins (the Mission 1–2 rewards cover it)." % kit_total, 13, Color("#8a5a1c"))
	kit_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	modal_body.add_child(kit_line)
	for tool_id in ["hand_trowel", "watering_can", "water_bucket", "harvest_basket", "garden_shovel", "garden_rake", "wheelbarrow", "garden_storage_box"]:
		var st := GameState.guide_item_status(tool_id)
		var info: Dictionary = GameState.SHOP_ITEMS[tool_id]
		var unlock_n := GameState.unlock_mission_number_for_tool(tool_id)
		var unlock_part := "" if unlock_n <= 0 else (" · unlocks after Mission %d" % unlock_n)
		var line := "%s — %d coins%s · %s" % [str(info.name), int(info.cost), unlock_part, str(info.description)]
		var lbl2 := _label(line, 12, Color("#2f4a36") if bool(st.owned) else INK)
		lbl2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		modal_body.add_child(lbl2)
		var status := _label("    " + str(st.line), 12, Color("#4c7557") if bool(st.owned) else (Color("#8a5a1c") if not bool(st.unlocked) else DARK_GREEN))
		status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		modal_body.add_child(status)

func open_tool_rack() -> void:
	_open_panel("Storage Shed · Garden Tool Rack", "tool_rack")
	modal_body.add_child(_label("Coins: %d  |  Tools unlock through missions — buy them here or at the Market once unlocked. Supplies are always available." % GameState.coins, 14, DARK_GREEN))
	for item_id in ["watering_can", "water_bucket", "garden_shovel", "hand_trowel", "garden_rake", "plant_pot", "fertilizer", "harvest_basket", "wheelbarrow"]:
		var item: Dictionary = GameState.SHOP_ITEMS[item_id]
		var count := int(GameState.inventory.get(item_id, 0))
		var row := HBoxContainer.new()
		var unlocked: bool = GameState.is_tool_unlocked(str(item_id)) or str(item_id) in ["plant_pot", "fertilizer"]
		var rack_line := "%s · %d coins — %s" % [str(item.name), int(item.cost), str(item.description)]
		if not unlocked:
			rack_line = "%s · LOCKED — %s" % [str(item.name), GameState.tool_unlock_hint(item_id)]
		var info := _label(rack_line, 13, INK if unlocked else Color("#8d8c80"))
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(info)
		if not unlocked:
			row.add_child(_label("Locked", 12, Color("#8d8c80")))
		elif GameState.is_tool_item(item_id) and count > 0:
			row.add_child(_label("Owned", 12, LEAF))
		else:
			row.add_child(_button("Buy 1", _buy_item.bind(item_id, "tool_rack"), Color("#a77d4c"), 82))
		modal_body.add_child(row)

# --- Journal, Map, Settings, Dialogue, Ending ---

func open_journal() -> void:
	_open_panel("Grandpa's Journal", "journal")
	modal_body.add_child(_label("Every seed carries a memory, and every garden deserves another chance to bloom.", 14, DARK_GREEN))
	for i in range(GameState.story_data.get("chapters", []).size()):
		var chapter: Dictionary = GameState.story_data.chapters[i]
		var status := "Complete ✓" if i in GameState.completed_chapters else ("In Progress" if i == GameState.chapter_index and not GameState.story_complete else "Upcoming")
		var heading := _label("Chapter %d · %s — %s" % [i + 1, str(chapter.title), status], 14, LEAF if "Complete" in status else INK)
		heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		modal_body.add_child(heading)
	modal_body.add_child(HSeparator.new())
	modal_body.add_child(_label("Unlocked Memories (%d)" % GameState.unlocked_memories.size(), 16, INK))
	if GameState.unlocked_memories.is_empty():
		modal_body.add_child(_label("Complete chapters and collect keepsakes to uncover Grandpa's memories.", 13, DARK_GREEN))
	else:
		for mem in GameState.unlocked_memories:
			modal_body.add_child(_label("✦  " + mem, 14, DARK_GREEN))
	modal_body.add_child(_label("Keepsakes found in world: %d / 5" % GameState.found_memories.size(), 13, LEAF))

func open_map() -> void:
	_open_panel("Garden Map", "map")
	modal_body.add_child(_label("Current Location: %s" % GameState.current_location.replace("_", " ").capitalize(), 15, LEAF))
	var places := [
		"Northern Creek · Fill the Water Bucket at the river stairs",
		"Farmhouse (Northwest) · Sleep, Cook, Store Items, Read Journal",
		"Central Planting Garden · 8 raised beds (+4 lower beds unlocked in Mission %d)" % GameState.mission_number_for_expansion(),
		"Tessa's Flower Shop & Flower Court (Southwest) · Flowers, benches & lanterns",
		"Glass Greenhouse (Northeast) · Enter to restore 4 fast-growing indoor beds",
		"Storage Shed (East) · Enter for tools, spare seeds & fertilizer",
		"Village Market Hall (Southeast) · Enter to buy seeds & sell produce",
		"Gathering Plaza (Center-East) · Elder Rowan & Grand Festival clearing",
		"Southern Pathway · Connects Flower Court directly to Village Market"
	]
	for p in places:
		var lbl := _label("•  " + p, 13, INK)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		modal_body.add_child(lbl)

func open_pause_menu() -> void:
	_open_panel("Game Paused", "pause")
	modal_body.add_child(_label("Take a cozy break in Grandpa's garden.", 15, DARK_GREEN))
	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 10)
	btns.add_child(_button("Resume Gardening", _close_modal, LEAF, 220))
	btns.add_child(_button("Save Progress", func() -> void:
		_save_now()
		_close_modal(), Color("#748d80"), 220))
	btns.add_child(_button("Settings", open_settings, Color("#a77d4c"), 220))
	btns.add_child(_button("Return to Main Menu", _go_to_menu, Color("#6c7665"), 220))
	modal_body.add_child(btns)

func open_settings() -> void:
	_open_panel("Settings", "settings")
	modal_body.add_child(_label("Controls: WASD or Arrow keys to move · E to interact · Alt+Enter toggles fullscreen.", 13, DARK_GREEN))
	_add_slider("Music volume", "music_volume")
	_add_slider("Sound effects", "sfx_volume")
	modal_body.add_child(HSeparator.new())
	modal_body.add_child(_label("Display Options", 17, INK))
	pending_display_mode = str(GameState.settings.get("display_mode", "windowed"))
	pending_resolution = str(GameState.settings.get("resolution", "1280x720"))
	pending_vsync = bool(GameState.settings.get("vsync", true))

	var mode_row := HBoxContainer.new()
	var mode_label := _label("Display mode", 14, INK)
	mode_label.custom_minimum_size.x = 145
	mode_row.add_child(mode_label)
	var mode_picker := OptionButton.new()
	for item in [["Windowed", "windowed"], ["Fullscreen", "fullscreen"], ["Borderless fullscreen", "borderless"]]:
		mode_picker.add_item(item[0])
		if item[1] == pending_display_mode:
			mode_picker.select(mode_picker.item_count - 1)
	mode_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_picker.item_selected.connect(func(index: int) -> void: pending_display_mode = ["windowed", "fullscreen", "borderless"][index])
	mode_row.add_child(mode_picker)
	modal_body.add_child(mode_row)

	var res_row := HBoxContainer.new()
	var res_label := _label("Window resolution", 14, INK)
	res_label.custom_minimum_size.x = 145
	res_row.add_child(res_label)
	var resolution := OptionButton.new()
	for value in ["1280x720", "1366x768", "1600x900", "1920x1080"]:
		resolution.add_item(value)
		if value == pending_resolution:
			resolution.select(resolution.item_count - 1)
	resolution.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resolution.item_selected.connect(func(index: int) -> void: pending_resolution = resolution.get_item_text(index))
	res_row.add_child(resolution)
	modal_body.add_child(res_row)

	var vsync := CheckButton.new()
	vsync.text = "Vertical sync (VSync)"
	vsync.button_pressed = pending_vsync
	for c_key in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		vsync.add_theme_color_override(c_key, INK)
	vsync.toggled.connect(func(val: bool) -> void: pending_vsync = val)
	modal_body.add_child(vsync)

	var display_actions := HBoxContainer.new()
	display_actions.add_child(_button("Apply display", _apply_display, LEAF, 140))
	display_actions.add_child(_button("Restore defaults", _restore_display_defaults, Color("#8c7660"), 150))
	modal_body.add_child(display_actions)

func _apply_display() -> void:
	GameState.apply_display_settings(pending_display_mode, pending_resolution, pending_vsync)
	_show_toast("Display settings applied.")
	open_settings()

func _restore_display_defaults() -> void:
	pending_display_mode = "windowed"
	pending_resolution = "1280x720"
	pending_vsync = true
	GameState.apply_display_settings(pending_display_mode, pending_resolution, pending_vsync)
	open_settings()

func _add_slider(caption: String, key: String) -> void:
	var row := HBoxContainer.new()
	var label := _label(caption, 14, INK)
	label.custom_minimum_size.x = 145
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(GameState.settings.get(key, 0.8))
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(value: float) -> void: GameState.set_setting(key, value))
	row.add_child(slider)
	modal_body.add_child(row)

func show_dialogue(speaker: String, text: String, portrait_path: String = "") -> void:
	_open_panel(speaker, "dialogue")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	if not portrait_path.is_empty():
		var portrait := TextureRect.new()
		portrait.texture = load(portrait_path)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size = Vector2(96, 96)
		row.add_child(portrait)
	var words := _label(text, 15, INK)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(words)
	modal_body.add_child(row)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_child(_button("Continue", _close_modal, LEAF, 120))
	modal_body.add_child(actions)

func show_ending() -> void:
	_open_panel(str(GameState.story_data.get("ending_title", "The garden is alive again")), "ending")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var grandpa := TextureRect.new()
	grandpa.texture = load("res://assets/characters/grandfather/grandfather.svg")
	grandpa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grandpa.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	grandpa.custom_minimum_size = Vector2(128, 128)
	row.add_child(grandpa)
	var letter := _label(str(GameState.story_data.get("ending_text", "")), 14, INK)
	letter.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	letter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(letter)
	modal_body.add_child(row)
	modal_body.add_child(_label("Grand Festival Arch unlocked! Continue tending the garden freely.", 15, LEAF))
	var actions := HBoxContainer.new()
	actions.add_child(_button("Continue Free Gardening", _continue_gardening, LEAF, 195))
	actions.add_child(_button("Credits", open_credits, Color("#8c7660"), 88))
	actions.add_child(_button("Main Menu", _go_to_menu, Color("#748d80"), 105))
	modal_body.add_child(actions)

func _continue_gardening() -> void:
	GameState.free_gardening = true
	GameState.save_game()
	_close_modal()
	_show_toast("Free Gardening Mode active! Enjoy the restored garden.")

func open_credits() -> void:
	_open_panel("Garden of Memories · Credits", "credits")
	modal_body.add_child(_label("A Cozy Gardening Adventure\n\nStory, design, GDScript systems, and original local SVG & WAV assets created for Garden of Memories.\nBuilt with Godot Engine 4.7.2.\n\nThank you for tending Grandpa's garden.", 15, INK))
	modal_body.add_child(_button("Back to the garden", _close_modal, LEAF, 160))

func _go_to_menu() -> void:
	GameState.save_game()
	menu_requested.emit()

func _item_icon_path(item_id: String) -> String:
	if not GameState.crop_for_seed_item(item_id).is_empty():
		var seed_icon := "res://assets/crops/seeds/%s.svg" % item_id
		return seed_icon if ResourceLoader.exists(seed_icon) else "res://assets/crops/seeds/carrot_seed.svg"
	if item_id == "watering_can": return "res://assets/ui/icons/watering_can.svg"
	if item_id == "water_bucket": return "res://assets/ui/icons/water_bucket.svg"
	if item_id == "garden_shovel": return "res://assets/ui/icons/garden_shovel.svg"
	if item_id == "hand_trowel": return "res://assets/ui/icons/hand_trowel.svg"
	if item_id == "garden_rake": return "res://assets/ui/icons/garden_rake.svg"
	if item_id == "garden_gloves": return "res://assets/ui/icons/garden_gloves.svg"
	if item_id == "plant_pot": return "res://assets/ui/icons/plant_pot.svg"
	if item_id == "harvest_basket": return "res://assets/ui/icons/harvest_basket.svg"
	if item_id == "wheelbarrow": return "res://assets/ui/icons/wheelbarrow.svg"
	if item_id == "garden_storage_box": return "res://assets/ui/icons/garden_storage_box.svg"
	if item_id == "memory_lantern": return "res://assets/ui/icons/memory_lantern.svg"
	if item_id == "fertilizer": return "res://assets/ui/icons/fertilizer_bag.svg"
	# Every harvestable crop resolves through the catalogue, so newly
	# added crops automatically get their own icon and seed packet.
	if GameState.crop_catalog.has(item_id):
		var folder := str(GameState.crop_catalog[item_id].get("folder", ""))
		if folder.is_empty():
			folder = _crop_folder(item_id)
		var crop_icon := "res://assets/crops/%s/%s.svg" % [folder, item_id]
		if ResourceLoader.exists(crop_icon):
			return crop_icon
		var seed_fallback := "res://assets/crops/seeds/%s_seed.svg" % item_id
		if ResourceLoader.exists(seed_fallback):
			return seed_fallback
	if item_id.ends_with("_seed"):
		var guessed := "res://assets/crops/seeds/%s.svg" % item_id
		if ResourceLoader.exists(guessed):
			return guessed
	for r in GameState.recipes_data:
		if str(r.id) == item_id:
			return str(r.icon)
	return ""


func _crop_folder(crop_id: String) -> String:
	var folders := {
		"carrot": "carrots", "tomato": "tomatoes", "potato": "potatoes",
		"strawberry": "strawberries", "sunflower": "flowers", "rose": "flowers"
	}
	if folders.has(crop_id):
		return str(folders[crop_id])
	var category := str(GameState.crop_catalog.get(crop_id, {}).get("category", "vegetable"))
	return "vegetables" if category == "vegetable" else "fruits"

func _compact_category_icon(path: String) -> Texture2D:
	if _category_icon_cache.has(path):
		return _category_icon_cache[path] as Texture2D
	var source := load(path) as Texture2D
	if source == null:
		return null
	var image: Image = source.get_image()
	if image == null or image.is_empty():
		_category_icon_cache[path] = source
		return source
	image.resize(18, 18, Image.INTERPOLATE_LANCZOS)
	var compact_icon: Texture2D = ImageTexture.create_from_image(image)
	_category_icon_cache[path] = compact_icon
	return compact_icon

func _button(caption: String, action: Callable, color: Color, width: float = 100.0) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(width, 36)
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", CREAM)
	var normal := _style(color, 10, 6)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = color.lightened(0.12)
	button.add_theme_stylebox_override("hover", hover)
	button.mouse_entered.connect(func() -> void: AudioManager.play_sfx("ui_hover"))
	button.button_down.connect(func() -> void: AudioManager.play_sfx("interact"))
	button.pressed.connect(action)
	return button

func _compact_button(caption: String, action: Callable, color: Color, width: float) -> Button:
	var button := _button(caption, action, color, width)
	button.custom_minimum_size.y = 32
	button.add_theme_font_size_override("font_size", 11)
	return button

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _style(color: Color, radius: int, margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	return style

func _bordered_style(color: Color, border: Color, radius: int, margin: int) -> StyleBoxFlat:
	var style := _style(color, radius, margin)
	style.border_color = border
	style.set_border_width_all(2)
	return style
