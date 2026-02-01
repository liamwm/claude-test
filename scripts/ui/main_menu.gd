extends Control
class_name MainMenu
## Main menu for the game

@onready var main_buttons: VBoxContainer = $MainButtons
@onready var new_game_button: Button = $MainButtons/NewGameButton
@onready var continue_button: Button = $MainButtons/ContinueButton
@onready var load_button: Button = $MainButtons/LoadButton
@onready var settings_button: Button = $MainButtons/SettingsButton
@onready var credits_button: Button = $MainButtons/CreditsButton
@onready var quit_button: Button = $MainButtons/QuitButton

@onready var character_creation: Control = $CharacterCreation
@onready var name_input: LineEdit = $CharacterCreation/NameInput
@onready var background_options: OptionButton = $CharacterCreation/BackgroundOptions
@onready var background_description: Label = $CharacterCreation/BackgroundDescription
@onready var start_game_button: Button = $CharacterCreation/StartGameButton
@onready var back_button: Button = $CharacterCreation/BackButton

@onready var load_menu: Control = $LoadMenu
@onready var save_slots_container: VBoxContainer = $LoadMenu/SaveSlots
@onready var load_back_button: Button = $LoadMenu/BackButton

@onready var settings_menu: Control = $SettingsMenu
@onready var master_volume_slider: HSlider = $SettingsMenu/MasterVolume
@onready var music_volume_slider: HSlider = $SettingsMenu/MusicVolume
@onready var sfx_volume_slider: HSlider = $SettingsMenu/SFXVolume
@onready var settings_back_button: Button = $SettingsMenu/BackButton

@onready var title_label: Label = $TitleLabel
@onready var version_label: Label = $VersionLabel

# Background descriptions
var background_descriptions: Dictionary = {
	"wealthy_heir": "Born into one of Veridian's old money families. Start with $50,000 and connections, but expectations weigh heavy.",
	"middle_class": "A comfortable upbringing with a good education. Start with $5,000 and balanced skills.",
	"working_class": "Raised in the industrial district. Start with $1,000, strong work ethic, and practical skills.",
	"immigrant": "Arrived seeking a better life. Start with $500, cooking skills, and determination.",
	"runaway": "Escaped from a troubled past. Start with $100, but you know the streets and how to survive."
}

func _ready() -> void:
	_setup_ui()
	_connect_signals()
	_show_main_menu()

func _setup_ui() -> void:
	if title_label:
		title_label.text = "VERIDIAN CITY"
	if version_label:
		version_label.text = "v1.0"

	# Setup background options
	if background_options:
		background_options.clear()
		background_options.add_item("Wealthy Heir", 0)
		background_options.add_item("Middle Class", 1)
		background_options.add_item("Working Class", 2)
		background_options.add_item("Immigrant", 3)
		background_options.add_item("Runaway", 4)

	# Check for existing saves
	if continue_button:
		continue_button.disabled = not SaveManager.has_any_saves()

func _connect_signals() -> void:
	if new_game_button:
		new_game_button.pressed.connect(_on_new_game_pressed)
	if continue_button:
		continue_button.pressed.connect(_on_continue_pressed)
	if load_button:
		load_button.pressed.connect(_on_load_pressed)
	if settings_button:
		settings_button.pressed.connect(_on_settings_pressed)
	if credits_button:
		credits_button.pressed.connect(_on_credits_pressed)
	if quit_button:
		quit_button.pressed.connect(_on_quit_pressed)

	if background_options:
		background_options.item_selected.connect(_on_background_selected)
	if start_game_button:
		start_game_button.pressed.connect(_on_start_game_pressed)
	if back_button:
		back_button.pressed.connect(_on_back_pressed)

	if load_back_button:
		load_back_button.pressed.connect(_on_back_pressed)
	if settings_back_button:
		settings_back_button.pressed.connect(_on_back_pressed)

	# Volume sliders
	if master_volume_slider:
		master_volume_slider.value_changed.connect(_on_master_volume_changed)
	if music_volume_slider:
		music_volume_slider.value_changed.connect(_on_music_volume_changed)
	if sfx_volume_slider:
		sfx_volume_slider.value_changed.connect(_on_sfx_volume_changed)

func _show_main_menu() -> void:
	if main_buttons:
		main_buttons.visible = true
	if character_creation:
		character_creation.visible = false
	if load_menu:
		load_menu.visible = false
	if settings_menu:
		settings_menu.visible = false

func _on_new_game_pressed() -> void:
	if main_buttons:
		main_buttons.visible = false
	if character_creation:
		character_creation.visible = true
		if name_input:
			name_input.text = ""
			name_input.grab_focus()
		_on_background_selected(0)

func _on_continue_pressed() -> void:
	# Load most recent save
	var saves = SaveManager.get_save_slots()
	var most_recent: Dictionary = {}

	for save_info in saves:
		if save_info.get("exists", false):
			if most_recent.is_empty() or save_info.get("save_date", "") > most_recent.get("save_date", ""):
				most_recent = save_info

	if not most_recent.is_empty():
		var slot = most_recent.get("slot", 0)
		if slot == -1:  # Autosave
			_load_autosave()
		else:
			SaveManager.load_game(slot)
			_start_game()

func _on_load_pressed() -> void:
	if main_buttons:
		main_buttons.visible = false
	if load_menu:
		load_menu.visible = true
		_populate_save_slots()

func _on_settings_pressed() -> void:
	if main_buttons:
		main_buttons.visible = false
	if settings_menu:
		settings_menu.visible = true
		_load_settings()

func _on_credits_pressed() -> void:
	# Show credits
	EventBus.notification_requested.emit("Veridian City - A Life Simulation", "info", 3.0)

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_background_selected(index: int) -> void:
	var backgrounds = ["wealthy_heir", "middle_class", "working_class", "immigrant", "runaway"]
	if index >= 0 and index < backgrounds.size():
		var bg = backgrounds[index]
		if background_description:
			background_description.text = background_descriptions.get(bg, "")

func _on_start_game_pressed() -> void:
	var player_name = "Player"
	if name_input:
		player_name = name_input.text.strip_edges()
		if player_name == "":
			player_name = "Player"

	var background = "working_class"
	if background_options:
		var backgrounds = ["wealthy_heir", "middle_class", "working_class", "immigrant", "runaway"]
		var index = background_options.selected
		if index >= 0 and index < backgrounds.size():
			background = backgrounds[index]

	GameManager.start_new_game(player_name, background)
	_start_game()

func _on_back_pressed() -> void:
	_show_main_menu()

func _populate_save_slots() -> void:
	if not save_slots_container:
		return

	# Clear existing
	for child in save_slots_container.get_children():
		child.queue_free()

	# Add save slots
	var saves = SaveManager.get_save_slots()
	for save_info in saves:
		var button = Button.new()
		if save_info.get("exists", false):
			var slot_text = "Slot " + str(save_info["slot"] + 1) if save_info["slot"] >= 0 else "Autosave"
			button.text = "%s - %s (%s)" % [slot_text, save_info.get("player_name", "Unknown"), save_info.get("date", "")]
			button.pressed.connect(_on_save_slot_pressed.bind(save_info["slot"]))
		else:
			button.text = "Slot " + str(save_info["slot"] + 1) + " - Empty"
			button.disabled = true

		save_slots_container.add_child(button)

func _on_save_slot_pressed(slot: int) -> void:
	if slot == -1:
		_load_autosave()
	else:
		SaveManager.load_game(slot)
	_start_game()

func _load_autosave() -> void:
	# Load autosave file
	pass

func _load_settings() -> void:
	var volumes = AudioManager.get_volumes()
	if master_volume_slider:
		master_volume_slider.value = volumes["master"]
	if music_volume_slider:
		music_volume_slider.value = volumes["music"]
	if sfx_volume_slider:
		sfx_volume_slider.value = volumes["sfx"]

func _on_master_volume_changed(value: float) -> void:
	AudioManager.set_master_volume(value)

func _on_music_volume_changed(value: float) -> void:
	AudioManager.set_music_volume(value)

func _on_sfx_volume_changed(value: float) -> void:
	AudioManager.set_sfx_volume(value)

func _start_game() -> void:
	# Transition to game scene
	get_tree().change_scene_to_file("res://scenes/city/city.tscn")
