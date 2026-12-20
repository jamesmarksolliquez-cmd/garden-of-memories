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
var _gate_active := false
var _gate: Control

func _ready() -> void:
	_build_menu()
	if OS.has_feature("web"):
		_build_audio_gate()
	else:
		AudioManager.play_music("menu")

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

func _input(event: InputEvent) -> void:
	if not _gate_active:
		return
	if (event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
		_start_gate()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE):
		_start_gate()
		get_viewport().set_input_as_handled()

func _build_audio_gate() -> void:
	_gate_active = true
	var gate := Control.new()
	gate.name = "AudioGate"
	gate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gate.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(gate)
	_gate = gate

	var dim := ColorRect.new()
	dim.color = Color(0.07, 0.13, 0.10, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gate.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gate.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(420, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = CREAM
	style.border_color = Color("#d7c8a6")
	style.set_border_width_all(2)
	style.set_corner_radius_all(24)
	style.set_content_margin_all(28)
	style.shadow_color = Color(INK, 0.35)
	style.shadow_size = 24
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	card.add_child(column)

	var title := Label.new()
	title.text = "Click to Start"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", INK)
	column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Enable sound to hear the garden soundtrack"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color("#6a7f64"))
	column.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 6
	column.add_child(spacer)

	var start := _button("Start", _start_gate, LEAF)
	start.custom_minimum_size = Vector2(240, 50)
	start.add_theme_font_size_override("font_size", 18)
	column.add_child(start)

	var note := Label.new()
	note.text = "Click or press Enter anywhere"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color("#71806d"))
	column.add_child(note)

func _start_gate() -> void:
	if not _gate_active:
		return
	_gate_active = false
	if is_instance_valid(_gate):
		_gate.queue_free()
	_gate = null
	AudioManager.start_audio()

func _show_settings() -> void:
	var window := _open_window("Garden Settings", Vector2i(520, 680))
	var content := _window_content(window)
	var text := Label.new()
	text.text = "Controls: WASD or arrow keys to walk, E to interact, Alt+Enter to toggle fullscreen."
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(text)
	_add_slider(content, "Music", "music_volume")
	_add_slider(content, "Sound effects", "sfx_volume")
	_add_slider(content, "Master", "master_volume")
	var mute := CheckButton.new()
	mute.text = "Mute all audio"
	mute.button_pressed = bool(GameState.settings.get("muted", false))
	for c_key in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		mute.add_theme_color_override(c_key, INK)
	mute.toggled.connect(func(value: bool) -> void: GameState.set_setting("muted", value))
	content.add_child(mute)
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
