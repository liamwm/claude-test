extends CanvasLayer
class_name HUD
## Main game HUD showing player status, time, and notifications

# UI References
@onready var time_label: Label = $TopBar/TimeLabel
@onready var date_label: Label = $TopBar/DateLabel
@onready var money_label: Label = $TopBar/MoneyLabel
@onready var location_label: Label = $TopBar/LocationLabel

@onready var health_bar: ProgressBar = $StatusBars/HealthBar
@onready var energy_bar: ProgressBar = $StatusBars/EnergyBar
@onready var hunger_bar: ProgressBar = $StatusBars/HungerBar
@onready var happiness_bar: ProgressBar = $StatusBars/HappinessBar

@onready var notification_container: VBoxContainer = $NotificationContainer
@onready var interaction_prompt: Label = $InteractionPrompt

@onready var minimap: Control = $Minimap

# Notification template
var notification_scene: PackedScene = preload("res://scenes/ui/notification.tscn") if ResourceLoader.exists("res://scenes/ui/notification.tscn") else null

func _ready() -> void:
	_connect_signals()
	_hide_interaction_prompt()

func _connect_signals() -> void:
	# Time signals
	TimeManager.time_tick.connect(_on_time_tick)
	EventBus.day_changed.connect(_on_day_changed)

	# Player signals
	EventBus.player_money_changed.connect(_on_money_changed)
	EventBus.player_health_changed.connect(_on_health_changed)
	EventBus.player_energy_changed.connect(_on_energy_changed)
	EventBus.player_hunger_changed.connect(_on_hunger_changed)
	EventBus.player_happiness_changed.connect(_on_happiness_changed)
	EventBus.player_entered_district.connect(_on_entered_district)
	EventBus.player_entered_building.connect(_on_entered_building)
	EventBus.player_exited_building.connect(_on_exited_building)

	# Notification signals
	EventBus.notification_requested.connect(_show_notification)

func _process(_delta: float) -> void:
	_update_time_display()

func _update_time_display() -> void:
	if time_label:
		time_label.text = TimeManager.get_time_string()
	if date_label:
		date_label.text = TimeManager.get_date_string()

func _on_time_tick(_minutes: int) -> void:
	_update_time_display()

func _on_day_changed(_day: int, _day_name: String) -> void:
	_update_time_display()

func _on_money_changed(_old: int, new: int) -> void:
	if money_label:
		money_label.text = "$" + _format_number(new)
		# Flash effect for money change
		var tween = create_tween()
		tween.tween_property(money_label, "modulate", Color.GOLD, 0.1)
		tween.tween_property(money_label, "modulate", Color.WHITE, 0.3)

func _on_health_changed(_old: float, new: float) -> void:
	if health_bar:
		health_bar.value = new
		_update_bar_color(health_bar, new)

func _on_energy_changed(_old: float, new: float) -> void:
	if energy_bar:
		energy_bar.value = new
		_update_bar_color(energy_bar, new)

func _on_hunger_changed(_old: float, new: float) -> void:
	if hunger_bar:
		hunger_bar.value = new
		_update_bar_color(hunger_bar, new)

func _on_happiness_changed(_old: float, new: float) -> void:
	if happiness_bar:
		happiness_bar.value = new
		_update_bar_color(happiness_bar, new)

func _update_bar_color(bar: ProgressBar, value: float) -> void:
	var style = bar.get_theme_stylebox("fill")
	if style is StyleBoxFlat:
		if value <= 20:
			style.bg_color = Color.RED
		elif value <= 50:
			style.bg_color = Color.YELLOW
		else:
			style.bg_color = Color.GREEN

func _on_entered_district(district_id: String) -> void:
	if location_label:
		var district_names = {
			"downtown": "Downtown",
			"harbor": "Harbor District",
			"old_town": "Old Town",
			"university": "University District",
			"industrial": "Industrial District",
			"market": "Market District",
			"arts": "Arts District",
			"hillside": "Hillside",
			"slums": "The Narrows",
			"suburbs": "Suburbs"
		}
		location_label.text = district_names.get(district_id, district_id.capitalize())

func _on_entered_building(building_id: String) -> void:
	if location_label:
		location_label.text += " - Indoors"

func _on_exited_building(_building_id: String) -> void:
	# Will be updated by district signal
	pass

func _show_notification(message: String, type: String, duration: float) -> void:
	if not notification_container:
		return

	# Create notification label
	var notification = Label.new()
	notification.text = message
	notification.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# Style based on type
	match type:
		"info":
			notification.modulate = Color.WHITE
		"warning":
			notification.modulate = Color.YELLOW
		"error":
			notification.modulate = Color.RED
		"success":
			notification.modulate = Color.GREEN
		"quest":
			notification.modulate = Color.CYAN

	notification_container.add_child(notification)

	# Animate and remove
	var tween = create_tween()
	tween.tween_property(notification, "modulate:a", 1.0, 0.2)
	tween.tween_interval(duration)
	tween.tween_property(notification, "modulate:a", 0.0, 0.5)
	tween.tween_callback(notification.queue_free)

func show_interaction_prompt(text: String) -> void:
	if interaction_prompt:
		interaction_prompt.text = text
		interaction_prompt.visible = true

func _hide_interaction_prompt() -> void:
	if interaction_prompt:
		interaction_prompt.visible = false

func _format_number(num: int) -> String:
	var str_num = str(num)
	var result = ""
	var count = 0

	for i in range(str_num.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			result = "," + result
		result = str_num[i] + result
		count += 1

	return result

func update_player_stats(player: Player) -> void:
	if health_bar:
		health_bar.value = player.health
	if energy_bar:
		energy_bar.value = player.energy
	if hunger_bar:
		hunger_bar.value = player.hunger
	if happiness_bar:
		happiness_bar.value = player.happiness
	if money_label:
		money_label.text = "$" + _format_number(player.money)
