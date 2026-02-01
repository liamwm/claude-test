extends Node2D
class_name Building
## Represents a building that can be entered

@export var building_id: String = ""
@export var building_name: String = ""
@export var building_type: String = ""  # residential, commercial, industrial, etc.
@export var is_enterable: bool = true
@export var interior_scene: PackedScene = null

# Building properties
var owner_id: String = ""  # NPC or company that owns this
var rent: int = 0
var for_sale: bool = false
var sale_price: int = 0

# Operating hours
var opens_at: int = 9
var closes_at: int = 18
var open_weekends: bool = false

# Interior state
var is_open: bool = true
var occupants: Array[String] = []

# Reference to parent district
var district: District = null

# Visual components
@onready var sprite: Sprite2D = $Sprite2D
@onready var door_area: Area2D = $DoorArea
@onready var door_marker: Marker2D = $DoorMarker
@onready var name_label: Label = $NameLabel

signal player_entered_building()
signal player_exited_building()

func _ready() -> void:
	add_to_group("buildings")
	add_to_group("interactable")
	_setup_building()
	_connect_signals()

func _setup_building() -> void:
	if name_label:
		name_label.text = building_name

	# Check if building has business hours
	_update_open_status()

func _connect_signals() -> void:
	if door_area:
		door_area.body_entered.connect(_on_door_area_entered)

	EventBus.hour_changed.connect(_on_hour_changed)

func _on_hour_changed(hour: int) -> void:
	_update_open_status()

func _update_open_status() -> void:
	var hour = TimeManager.current_hour
	var is_weekend = TimeManager.is_weekend()

	# Always open buildings
	if building_type in ["residential", "park", "landmark"]:
		is_open = true
		return

	# Check weekend status
	if is_weekend and not open_weekends:
		is_open = false
		return

	# Check hours
	is_open = hour >= opens_at and hour < closes_at

	# Visual feedback
	if sprite:
		sprite.modulate = Color.WHITE if is_open else Color(0.7, 0.7, 0.8)

func _on_door_area_entered(body: Node2D) -> void:
	if body is Player and is_enterable:
		if is_open:
			EventBus.notification_requested.emit("Press E to enter " + building_name, "info", 2.0)
		else:
			EventBus.notification_requested.emit(building_name + " is closed", "info", 2.0)

func interact(player: Player) -> void:
	if not is_enterable:
		return

	if not is_open:
		EventBus.notification_requested.emit(building_name + " is currently closed. Opens at " + str(opens_at) + ":00", "info", 3.0)
		return

	enter_building(player)

func enter_building(player: Player) -> void:
	player.enter_location(building_id)
	player_entered_building.emit()

	# Load interior scene if available
	if interior_scene:
		# This would typically transition to the interior
		pass

	EventBus.notification_requested.emit("Entered " + building_name, "info", 2.0)

func exit_building(player: Player) -> void:
	player.exit_location()
	player_exited_building.emit()

	# Move player to door position
	if door_marker:
		player.global_position = door_marker.global_position

func get_npcs_inside() -> Array[String]:
	return occupants

func add_occupant(npc_id: String) -> void:
	if npc_id not in occupants:
		occupants.append(npc_id)

func remove_occupant(npc_id: String) -> void:
	occupants.erase(npc_id)

func get_building_info() -> Dictionary:
	return {
		"id": building_id,
		"name": building_name,
		"type": building_type,
		"is_open": is_open,
		"opens_at": opens_at,
		"closes_at": closes_at,
		"owner": owner_id,
		"for_sale": for_sale,
		"sale_price": sale_price,
		"district": district.district_id if district else ""
	}
