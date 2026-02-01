extends Node2D
class_name CityController
## Main controller for the city scene

@onready var districts_node: Node2D = $Districts
@onready var buildings_node: Node2D = $Buildings
@onready var npcs_node: Node2D = $NPCs
@onready var player: Player = $Player

var district_areas: Dictionary = {}
var current_district: String = "downtown"

func _ready() -> void:
	_setup_districts()
	_spawn_initial_npcs()
	_connect_signals()

	# Start the game
	if not GameManager.game_started:
		GameManager.game_started = true

func _setup_districts() -> void:
	# Define district boundaries (simplified rectangular areas)
	district_areas = {
		"downtown": Rect2(-500, -500, 1000, 1000),
		"harbor": Rect2(-1700, -500, 1000, 1000),
		"old_town": Rect2(-500, -1700, 1000, 1000),
		"university": Rect2(700, -1100, 1000, 1000),
		"industrial": Rect2(-1700, -1700, 1000, 1000),
		"market": Rect2(200, 200, 800, 800),
		"arts": Rect2(800, 200, 800, 800),
		"hillside": Rect2(1000, -2000, 1000, 1000),
		"slums": Rect2(-1000, 400, 800, 800),
		"suburbs": Rect2(-600, 1100, 1200, 800)
	}

func _spawn_initial_npcs() -> void:
	# Spawn some key NPCs in their default locations
	var npcs_to_spawn = [
		{"id": "journalist_chen", "position": Vector2(100, 50)},
		{"id": "baker_agnes", "position": Vector2(650, 650)},
		{"id": "smuggler_vance", "position": Vector2(-1100, 100)},
		{"id": "student_kai", "position": Vector2(1250, -550)},
		{"id": "artist_rivera", "position": Vector2(1250, 650)},
		{"id": "street_kid_sam", "position": Vector2(-550, 850)},
		{"id": "musician_jazz", "position": Vector2(1150, 550)},
		{"id": "merchant_wong", "position": Vector2(550, 550)}
	]

	var npc_scene = preload("res://scenes/npcs/npc.tscn")

	for npc_data in npcs_to_spawn:
		var npc = npc_scene.instantiate()
		npc.npc_id = npc_data["id"]
		npc.global_position = npc_data["position"]
		npcs_node.add_child(npc)

func _connect_signals() -> void:
	EventBus.hour_changed.connect(_on_hour_changed)
	EventBus.day_changed.connect(_on_day_changed)

func _process(_delta: float) -> void:
	_check_player_district()

func _check_player_district() -> void:
	if not player:
		return

	var player_pos = player.global_position

	for district_id in district_areas:
		var area = district_areas[district_id]
		if area.has_point(player_pos):
			if district_id != current_district:
				current_district = district_id
				EventBus.player_entered_district.emit(district_id)
			break

func _on_hour_changed(hour: int) -> void:
	# Update lighting based on time of day
	_update_world_lighting(hour)

	# Maybe trigger random events
	if randf() < 0.05:  # 5% chance per hour
		_trigger_random_event()

func _on_day_changed(_day: int, _day_name: String) -> void:
	# Check for festivals
	var festivals = LoreManager.get_current_festivals()
	if festivals.size() > 0:
		for festival in festivals:
			EventBus.festival_started.emit(festival.get("name", ""))
			EventBus.notification_requested.emit("Festival: " + festival.get("name", "Unknown") + "!", "info", 5.0)

func _update_world_lighting(_hour: int) -> void:
	var time_of_day = TimeManager.get_time_of_day()
	var light = $DirectionalLight2D

	if not light:
		return

	match time_of_day:
		"early_morning":
			light.color = Color(1.0, 0.85, 0.7)
			light.energy = 0.5
		"morning":
			light.color = Color(1.0, 0.95, 0.85)
			light.energy = 0.7
		"noon":
			light.color = Color(1.0, 1.0, 0.95)
			light.energy = 1.0
		"afternoon":
			light.color = Color(1.0, 0.95, 0.85)
			light.energy = 0.9
		"evening":
			light.color = Color(1.0, 0.8, 0.6)
			light.energy = 0.6
		"night":
			light.color = Color(0.4, 0.4, 0.6)
			light.energy = 0.3
		"late_night":
			light.color = Color(0.3, 0.3, 0.5)
			light.energy = 0.2

func _trigger_random_event() -> void:
	var events = [
		"street_performer",
		"merchant_sale",
		"weather_change",
		"rumor",
		"crime_nearby"
	]

	var event = events[randi() % events.size()]

	match event:
		"street_performer":
			EventBus.notification_requested.emit("You hear music in the distance...", "info", 3.0)
		"merchant_sale":
			EventBus.notification_requested.emit("A merchant is having a sale nearby!", "info", 3.0)
		"weather_change":
			var weathers = ["sunny", "cloudy", "rainy", "foggy"]
			var new_weather = weathers[randi() % weathers.size()]
			EventBus.weather_changed.emit("", new_weather)
		"rumor":
			EventBus.notification_requested.emit("You overhear an interesting conversation...", "info", 3.0)
		"crime_nearby":
			if EconomyManager.get_district_crime_rate(current_district) > 0.3:
				EventBus.notification_requested.emit("Something suspicious is happening nearby...", "warning", 3.0)

func spawn_npc_at_location(npc_id: String, position: Vector2) -> NPC:
	var npc_scene = preload("res://scenes/npcs/npc.tscn")
	var npc = npc_scene.instantiate()
	npc.npc_id = npc_id
	npc.global_position = position
	npcs_node.add_child(npc)
	return npc

func get_district_at_position(pos: Vector2) -> String:
	for district_id in district_areas:
		if district_areas[district_id].has_point(pos):
			return district_id
	return "unknown"
