extends Control

const GARDEN_SCENE := "res://scenes/gameplay/garden.tscn"
var pending_display_mode := "windowed"
var pending_resolution := "1280x720"
var pending_vsync := true
const INK := Color("#2e4437")
const LEAF := Color("#4c7557")
const CREAM := Color("#f8f2e2")
var background: TextureRect
var motion_clock := 0.0

# --- Mobile touch controls ---
var _touch_enabled: bool = false
var touch_joystick: Control
var joystick_knob: Control
var joystick_center: Vector2 = Vector2.ZERO
var joystick_active: bool = false
var joystick_direction: Vector2 = Vector2.ZERO
var touch_action_buttons: Array[Control] = []
var primary_btn_node: Control
var _viewport_size: Vector2 = Vector2(1280, 720)
var fullscreen_btn: Button

func _ready() -> void:
	AudioManager.play_music("menu")
	_build_menu()
	_setup_mobile_touch()

func _setup_mobile_touch() -> void:
	_viewport_size = get_viewport().size

	# Always enable touch controls on web builds (iOS Safari, Android Chrome, etc.)
	# UserAgent detection is unreliable; viewport size is a fallback only
	var is_small_viewport := _viewport_size.x <= 960 or _viewport_size.y <= 600
	_touch_enabled = OS.has_feature("web") or is_small_viewport

	if not _touch_enabled:
		return

	_setup_touch_controls()
	get_viewport().size_changed.connect(_on_menu_viewport_resized)

	# Add fullscreen + landscape trigger button (requires user gesture)
	_add_fullscreen_trigger_button()

func _add_fullscreen_trigger_button() -> void:
	fullscreen_btn = Button.new()
	fullscreen_btn.text = "PLAY GAME · ENTER FULLSCREEN"
	fullscreen_btn.size = Vector2(340, 56)
	fullscreen_btn.position = Vector2(_viewport_size.x * 0.5 - 170, _viewport_size.y * 0.5 + 120)
	fullscreen_btn.add_theme_font_size_override("font_size", 18)
	fullscreen_btn.add_theme_color_override("font_color", CREAM)

	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = LEAF
	btn_style.set_corner_radius_all(12)
	btn_style.set_border_width_all(2)
	btn_style.border_color = Color("#1a3324")
	fullscreen_btn.add_theme_stylebox_override("normal", btn_style)

	var hover_style := btn_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = LEAF.lightened(0.15)
	fullscreen_btn.add_theme_stylebox_override("hover", hover_style)

	fullscreen_btn.pressed.connect(_on_fullscreen_pressed)
	add_child(fullscreen_btn)
	fullscreen_btn.hide()  # Will show only on touch devices

	if _touch_enabled:
		fullscreen_btn.show()

func _on_fullscreen_pressed() -> void:
	# User gesture: request fullscreen + landscape lock (browser allows this)
	_request_fullscreen()
	_request_landscape_lock()
	# Small delay then start game
	get_tree().create_timer(0.5).timeout.connect(func() -> void:
		_start_new_game()
	)

func _request_fullscreen() -> void:
	if OS.has_feature("web"):
		var js := Engine.get_singleton("JavaScript")
		if js != null:
			js.eval('''
				var el = document.documentElement;
				if (el.requestFullscreen) {
					el.requestFullscreen().catch(function() {});
				} else if (el.webkitRequestFullscreen) {
					el.webkitRequestFullscreen().catch(function() {});
				}
			''')
	get_tree().root.fullscreen = true

func _request_landscape_lock() -> void:
	if OS.has_feature("web"):
		var js := Engine.get_singleton("JavaScript")
		if js != null:
			js.eval('''
				if (typeof screen !== "undefined" && screen.orientation) {
					screen.orientation.lock("landscape").catch(function() {});
				}
			''')

func _setup_touch_controls() -> void:
	var ui_layer := CanvasLayer.new()
	ui_layer.layer = 60
	add_child(ui_layer)

	var touch_container := Control.new()
	touch_container.name = "TouchControls"
	touch_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_container.mouse_filter = Control.MOUSE_FILTER_PASS
	ui_layer.add_child(touch_container)

	# --- Left side: Virtual joystick ---
	var joystick_size := 160.0
	var joystick_bg := Control.new()
	joystick_bg.name = "JoystickBG"
	joystick_bg.size = Vector2(joystick_size, joystick_size)
	joystick_bg.position = Vector2(80, _viewport_size.y - 80 - joystick_size)
	joystick_bg.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)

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

	# --- Right side: ACT button (New Game on main menu) ---
	var btn_size := 80.0
	var btn_margin := 30.0
	var btn_y_start := _viewport_size.y - btn_margin - btn_size

	var act_btn := _make_touch_button("ACT", Vector2(_viewport_size.x - btn_margin - btn_size, btn_y_start))
	act_btn.modulate = Color(0.2, 0.6, 0.3, 0.8)
	act_btn.mouse_filter = Control.MOUSE_FILTER_PASS
	touch_container.add_child(act_btn)
	touch_action_buttons.append(act_btn)
	primary_btn_node = act_btn

func _make_touch_button(label: String, pos: Vector2) -> Control:
	var btn := Control.new()
	btn.size = Vector2(70, 70)
	btn.position = pos
	btn.mouse_filter = Control.MOUSE_FILTER_STOP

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

func _on_menu_viewport_resized() -> void:
	if not _touch_enabled:
		return
	_viewport_size = get_viewport().size
	if is_instance_valid(touch_joystick):
		touch_joystick.position = Vector2(80, _viewport_size.y - 80 - 160)
		joystick_center = Vector2(160, _viewport_size.y - 80 - 80)
	if is_instance_valid(primary_btn_node):
		primary_btn_node.position = Vector2(_viewport_size.x - 110, _viewport_size.y - 110)

func _gui_input(event: InputEvent) -> void:
	if not _touch_enabled:
		return
	if event is InputEventScreenTouch:
		var pos: Vector2 = event.position
		var pressed: bool = event.pressed

		# Check joystick
		if is_instance_valid(touch_joystick):
			var joy_global: Vector2 = touch_joystick.global_position
			var joy_size: Vector2 = touch_joystick.size
			var in_joystick: bool = pos.x >= joy_global.x and pos.x <= joy_global.x + joy_size.x and pos.y >= joy_global.y and pos.y <= joy_global.y + joy_size.y
			if pressed and in_joystick:
				joystick_active = true
				joystick_center = Vector2(joy_global.x + joy_size.x * 0.5, joy_global.y + joy_size.y * 0.5)
			elif not pressed and joystick_active:
				joystick_active = false
				joystick_direction = Vector2.ZERO

		# Check action buttons
		if pressed:
			for btn in touch_action_buttons:
				if is_instance_valid(btn):
					var btn_global: Vector2 = btn.global_position
					var btn_size: Vector2 = btn.size
					if pos.x >= btn_global.x and pos.x <= btn_global.x + btn_size.x and pos.y >= btn_global.y and pos.y <= btn_global.y + btn_size.y:
						if btn == primary_btn_node:
							_start_new_game()
						break
	elif event is InputEventScreenDrag:
		if joystick_active and is_instance_valid(touch_joystick) and is_instance_valid(joystick_knob):
			var pos: Vector2 = event.position
			var offset: Vector2 = pos - joystick_center
			var distance: float = offset.length()
			var max_distance: float = 50.0
			if distance > max_distance:
				offset = offset.normalized() * max_distance
			joystick_knob.position = Vector2(45, 45) + offset
			joystick_direction = offset / max_distance

func _process(delta: float) -> void:
	motion_clock += delta
	if background:
		background.pivot_offset = size * 0.5
		var drift := sin(motion_clock * 0.14) * 0.008
		background.scale = Vector2.ONE * (1.025 + drift)

func _build_menu() -> void:
	background = TextureRect.new()
	background.texture = load("res://assets/backgrounds/menu_village.svg")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var shade := ColorRect.new()
	shade.color = Color(0.11, 0.19, 0.15, 0.18)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(440, 0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#f8f2e2")
	panel_style.border_color = Color("#d7c8a6")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(24)
	panel_style.set_content_margin_all(30)
	panel_style.shadow_color = Color(INK, 0.28)
	panel_style.shadow_size = 18
	card.add_theme_stylebox_override("panel", panel_style)
	center.add_child(card)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 11)
	card.add_child(column)
	var brand := Label.new()
	brand.text = "A COZY GARDENING ADVENTURE"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_font_size_override("font_size", 13)
	brand.add_theme_color_override("font_color", LEAF)
	column.add_child(brand)

	var title := Label.new()
	title.text = "Garden of\nMemories"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", INK)
	column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Every seed carries a memory."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color("#6a7f64"))
	column.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 6
	column.add_child(spacer)

	column.add_child(_button("New Game", _request_new_game, LEAF))
	var continue_button := _button("Continue", _continue_game, Color("#6e8b6a"))
	continue_button.disabled = not SaveSystem.has_save()
	continue_button.tooltip_text = "Continue your saved garden" if not continue_button.disabled else "No saved garden yet"
	column.add_child(continue_button)
	column.add_child(_button("Settings", _show_settings, Color("#a77d4c")))
	column.add_child(_button("Credits", _show_credits, Color("#8c7660")))
	column.add_child(_button("Exit", _exit_game, Color("#6c7665")))

	var footer := Label.new()
	footer.text = "Plant, explore, and restore Grandpa's countryside garden"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", Color("#71806d"))
	column.add_child(footer)

func _button(caption: String, action: Callable, color: Color) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 44
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 16)
	var normal := StyleBoxFlat.new()
	normal.bg_color = color
	normal.set_corner_radius_all(13)
	normal.set_content_margin_all(9)
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = color.lightened(0.12)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_color_override("font_color", CREAM)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.mouse_entered.connect(func() -> void: AudioManager.play_sfx("ui_hover"))
	button.button_down.connect(func() -> void: AudioManager.play_sfx("interact"))
	button.pressed.connect(action)
	return button

func _request_new_game() -> void:
	if SaveSystem.has_save():
		var confirm := ConfirmationDialog.new()
		confirm.title = "Start a new garden?"
		confirm.dialog_text = "This will replace the saved garden with a fresh story. Continue?"
		add_child(confirm)
		confirm.confirmed.connect(_start_new_game)
		confirm.popup_centered()
	else:
		_start_new_game()

func _start_new_game() -> void:
	GameState.start_new_game()
	get_tree().change_scene_to_file(GARDEN_SCENE)

func _continue_game() -> void:
	if not GameState.continue_game():
		return
	get_tree().change_scene_to_file(GARDEN_SCENE)

func _show_settings() -> void:
	var window := _open_window("Garden Settings", Vector2i(500, 520))
	var content := _window_content(window)
	var text := Label.new()
	text.text = "Controls: WASD or arrow keys to walk, E to interact, Alt+Enter to toggle fullscreen."
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(text)
	_add_slider(content, "Music", "music_volume")
	_add_slider(content, "Sound effects", "sfx_volume")
	content.add_child(_settings_label("Display mode"))
	pending_display_mode = str(GameState.settings.get("display_mode", "windowed"))
	pending_resolution = str(GameState.settings.get("resolution", "1280x720"))
	pending_vsync = bool(GameState.settings.get("vsync", true))
	var mode := OptionButton.new()
	for item in [["Windowed", "windowed"], ["Fullscreen", "fullscreen"], ["Borderless fullscreen", "borderless"]]:
		mode.add_item(item[0])
		if item[1] == pending_display_mode:
			mode.select(mode.item_count - 1)
	mode.item_selected.connect(func(index: int) -> void: pending_display_mode = ["windowed", "fullscreen", "borderless"][index])
	content.add_child(mode)
	content.add_child(_settings_label("Window resolution"))
	var resolution := OptionButton.new()
	for value in ["1280x720", "1366x768", "1600x900", "1920x1080"]:
		resolution.add_item(value)
		if value == pending_resolution:
			resolution.select(resolution.item_count - 1)
	resolution.item_selected.connect(func(index: int) -> void: pending_resolution = resolution.get_item_text(index))
	content.add_child(resolution)
	var vsync := CheckButton.new()
	vsync.text = "Vertical sync"
	vsync.button_pressed = pending_vsync
	vsync.toggled.connect(func(value: bool) -> void: pending_vsync = value)
	content.add_child(vsync)
	var apply := Button.new()
	apply.text = "Apply display settings"
	apply.pressed.connect(func() -> void:
		GameState.apply_display_settings(pending_display_mode, pending_resolution, pending_vsync)
		window.title = "Garden Settings · Applied")
	content.add_child(apply)
	var restore := Button.new()
	restore.text = "Restore defaults"
	restore.pressed.connect(func() -> void:
		pending_display_mode = "windowed"
		pending_resolution = "1280x720"
		pending_vsync = true
		GameState.apply_display_settings(pending_display_mode, pending_resolution, pending_vsync)
		window.queue_free()
		_show_settings())
	content.add_child(restore)
	var close := Button.new()
	close.text = "Done"
	close.pressed.connect(window.queue_free)
	content.add_child(close)

func _settings_label(caption: String) -> Label:
	var label := Label.new()
	label.text = caption
	return label

func _add_slider(parent: VBoxContainer, caption: String, key: String) -> void:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = caption
	label.custom_minimum_size.x = 128
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value = float(GameState.settings.get(key, 0.8))
	slider.value_changed.connect(func(value: float) -> void: GameState.set_setting(key, value))
	row.add_child(slider)
	parent.add_child(row)

func _show_credits() -> void:
	var window := _open_window("Garden of Memories · Credits", Vector2i(430, 270))
	var content := _window_content(window)
	var credits := Label.new()
	credits.text = "A cozy gardening adventure\n\nCreated with Godot Engine 4.7.2\nOriginal local illustrations and music for Garden of Memories\n\nFor every garden that gave someone a place to belong."
	credits.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(credits)
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(window.queue_free)
	content.add_child(close)

func _open_window(caption: String, window_size: Vector2i) -> Window:
	var window := Window.new()
	window.title = caption
	window.size = window_size
	window.min_size = window_size
	window.exclusive = true
	window.close_requested.connect(window.queue_free)
	add_child(window)
	window.popup_centered()
	return window

func _window_content(window: Window) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	window.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)
	return column

func _exit_game() -> void:
	get_tree().quit()
