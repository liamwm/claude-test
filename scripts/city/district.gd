extends Node2D
class_name District
## Represents a district in Veridian City

@export var district_id: String = ""
@export var district_name: String = ""
@export var district_description: String = ""

# District properties
var prosperity: float = 0.5
var crime_rate: float = 0.2
var population: int = 1000
var housing_capacity: int = 1500

# Buildings in this district
var buildings: Array[Node2D] = []
var npcs_in_district: Array[String] = []

# Visual layers
@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var building_layer: TileMapLayer = $BuildingLayer
@onready var detail_layer: TileMapLayer = $DetailLayer
@onready var collision_layer: TileMapLayer = $CollisionLayer

# Areas
@onready var district_area: Area2D = $DistrictArea
@onready var spawn_points: Node2D = $SpawnPoints

# Ambient
var ambient_sound: String = ""
var music_track: String = ""

signal player_entered()
signal player_exited()

func _ready() -> void:
	_load_district_data()
	_setup_area()
	_register_buildings()

func _load_district_data() -> void:
	if district_id == "":
		return

	prosperity = EconomyManager.get_district_prosperity(district_id)
	crime_rate = EconomyManager.get_district_crime_rate(district_id)

	# Get NPCs that live/work in this district
	npcs_in_district = NPCManager.get_npcs_in_district(district_id)

	# Set ambient based on district
	ambient_sound = district_id
	music_track = district_id

func _setup_area() -> void:
	if district_area:
		district_area.body_entered.connect(_on_body_entered)
		district_area.body_exited.connect(_on_body_exited)

func _register_buildings() -> void:
	for child in get_children():
		if child is Building:
			buildings.append(child)
			child.district = self

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_entered()

func _on_body_exited(body: Node2D) -> void:
	if body is Player:
		_player_exited()

func _player_entered() -> void:
	GameManager.current_district = district_id
	EventBus.player_entered_district.emit(district_id)
	player_entered.emit()

	# Discover this district in lore
	LoreManager.discover_lore("district_" + district_id)

	# Show notification
	EventBus.notification_requested.emit("Entering " + district_name, "info", 2.0)

func _player_exited() -> void:
	player_exited.emit()

func get_random_spawn_point() -> Vector2:
	if spawn_points and spawn_points.get_child_count() > 0:
		var points = spawn_points.get_children()
		var random_point = points[randi() % points.size()]
		return random_point.global_position
	return global_position

func spawn_npc(npc_id: String) -> NPC:
	var npc_scene = preload("res://scenes/npcs/npc.tscn")
	var npc = npc_scene.instantiate()
	npc.npc_id = npc_id
	npc.global_position = get_random_spawn_point()
	add_child(npc)
	return npc

func get_buildings_of_type(building_type: String) -> Array[Node2D]:
	var result: Array[Node2D] = []
	for building in buildings:
		if building.building_type == building_type:
			result.append(building)
	return result

func get_prosperity_description() -> String:
	if prosperity >= 0.8:
		return "Thriving"
	elif prosperity >= 0.6:
		return "Prosperous"
	elif prosperity >= 0.4:
		return "Average"
	elif prosperity >= 0.2:
		return "Struggling"
	else:
		return "Impoverished"

func get_safety_description() -> String:
	if crime_rate <= 0.1:
		return "Very Safe"
	elif crime_rate <= 0.2:
		return "Safe"
	elif crime_rate <= 0.35:
		return "Moderate"
	elif crime_rate <= 0.5:
		return "Dangerous"
	else:
		return "Very Dangerous"
