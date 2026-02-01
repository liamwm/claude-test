extends CanvasLayer
class_name InventoryUI
## Inventory management interface

@onready var inventory_panel: Panel = $InventoryPanel
@onready var items_grid: GridContainer = $InventoryPanel/ItemsGrid
@onready var item_info_panel: Panel = $InventoryPanel/ItemInfoPanel
@onready var item_name_label: Label = $InventoryPanel/ItemInfoPanel/ItemName
@onready var item_description: Label = $InventoryPanel/ItemInfoPanel/ItemDescription
@onready var item_value_label: Label = $InventoryPanel/ItemInfoPanel/ItemValue
@onready var use_button: Button = $InventoryPanel/ItemInfoPanel/UseButton
@onready var drop_button: Button = $InventoryPanel/ItemInfoPanel/DropButton
@onready var close_button: Button = $InventoryPanel/CloseButton
@onready var money_label: Label = $InventoryPanel/MoneyLabel

var is_open: bool = false
var selected_item: Dictionary = {}
var player_ref: Player = null

# Item database
var item_data: Dictionary = {
	# Food
	"bread": {"name": "Bread", "description": "A fresh loaf of bread. Restores hunger.", "type": "food", "hunger_restore": 20},
	"sandwich": {"name": "Sandwich", "description": "A tasty sandwich. Restores hunger and energy.", "type": "food", "hunger_restore": 35, "energy_restore": 10},
	"coffee": {"name": "Coffee", "description": "A hot cup of coffee. Restores energy.", "type": "food", "energy_restore": 25},
	"fine_dining_meal": {"name": "Fine Dining Meal", "description": "An exquisite meal. Restores all needs.", "type": "food", "hunger_restore": 50, "energy_restore": 20, "happiness_restore": 15},

	# Medicine
	"bandage": {"name": "Bandage", "description": "Basic first aid. Restores some health.", "type": "medicine", "health_restore": 20},
	"medicine": {"name": "Medicine", "description": "Over-the-counter medicine. Restores health.", "type": "medicine", "health_restore": 40},

	# Tools
	"basic_tools": {"name": "Basic Tools", "description": "A set of basic tools for repairs and crafting.", "type": "tool", "skill_bonus": {"technical": 1}},
	"cooking_equipment": {"name": "Cooking Equipment", "description": "Quality cooking tools.", "type": "tool", "skill_bonus": {"cooking": 1}},

	# Gifts
	"flowers": {"name": "Flowers", "description": "A beautiful bouquet. Makes a nice gift.", "type": "gift", "gift_value": 10},
	"jewelry": {"name": "Jewelry", "description": "An elegant piece of jewelry. A valuable gift.", "type": "gift", "gift_value": 50},
	"book": {"name": "Book", "description": "An interesting book. Good for intellectuals.", "type": "gift", "gift_value": 15},

	# Misc
	"key": {"name": "Key", "description": "A mysterious key. Opens something somewhere.", "type": "key"},
	"document": {"name": "Document", "description": "An important document.", "type": "quest_item"}
}

func _ready() -> void:
	_connect_signals()
	close_inventory()

func _connect_signals() -> void:
	EventBus.menu_opened.connect(_on_menu_opened)
	EventBus.menu_closed.connect(_on_menu_closed)

	if close_button:
		close_button.pressed.connect(close_inventory)
	if use_button:
		use_button.pressed.connect(_on_use_pressed)
	if drop_button:
		drop_button.pressed.connect(_on_drop_pressed)

func _input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("inventory"):
		close_inventory()
	elif is_open and event.is_action_pressed("ui_cancel"):
		close_inventory()

func _on_menu_opened(menu_name: String) -> void:
	if menu_name == "inventory":
		open_inventory()

func _on_menu_closed(menu_name: String) -> void:
	if menu_name == "inventory":
		close_inventory()

func open_inventory() -> void:
	is_open = true
	player_ref = GameManager.player

	if inventory_panel:
		inventory_panel.visible = true

	_refresh_inventory()
	_clear_selection()

	get_tree().paused = true

func close_inventory() -> void:
	is_open = false

	if inventory_panel:
		inventory_panel.visible = false

	get_tree().paused = false
	EventBus.menu_closed.emit("inventory")

func _refresh_inventory() -> void:
	if not items_grid or not player_ref:
		return

	# Clear existing items
	for child in items_grid.get_children():
		child.queue_free()

	# Update money
	if money_label:
		money_label.text = "$" + str(player_ref.money)

	# Add inventory items
	for item in player_ref.inventory:
		var item_button = _create_item_button(item)
		items_grid.add_child(item_button)

	# Add empty slots
	var empty_slots = player_ref.max_inventory_slots - player_ref.inventory.size()
	for i in range(empty_slots):
		var empty_button = Button.new()
		empty_button.custom_minimum_size = Vector2(64, 64)
		empty_button.disabled = true
		empty_button.text = ""
		items_grid.add_child(empty_button)

func _create_item_button(item: Dictionary) -> Button:
	var button = Button.new()
	button.custom_minimum_size = Vector2(64, 64)

	var item_info = item_data.get(item["id"], {})
	button.text = item_info.get("name", item["id"])[0]  # First letter as placeholder icon

	if item["quantity"] > 1:
		button.text += "\n" + str(item["quantity"])

	button.pressed.connect(_on_item_selected.bind(item))

	return button

func _on_item_selected(item: Dictionary) -> void:
	selected_item = item
	_update_item_info()

func _update_item_info() -> void:
	if selected_item.is_empty():
		_clear_selection()
		return

	if item_info_panel:
		item_info_panel.visible = true

	var item_info = item_data.get(selected_item["id"], {})

	if item_name_label:
		item_name_label.text = item_info.get("name", selected_item["id"])

	if item_description:
		item_description.text = item_info.get("description", "No description available.")

	if item_value_label:
		var price = EconomyManager.get_item_price(selected_item["id"])
		item_value_label.text = "Value: $" + str(int(price))

	# Enable/disable buttons based on item type
	var item_type = item_info.get("type", "misc")
	if use_button:
		use_button.disabled = item_type not in ["food", "medicine"]
		use_button.text = "Use" if item_type in ["food", "medicine"] else "Cannot Use"

func _clear_selection() -> void:
	selected_item = {}
	if item_info_panel:
		item_info_panel.visible = false

func _on_use_pressed() -> void:
	if selected_item.is_empty() or not player_ref:
		return

	var item_info = item_data.get(selected_item["id"], {})
	var item_type = item_info.get("type", "")

	match item_type:
		"food":
			if item_info.has("hunger_restore"):
				player_ref.modify_hunger(item_info["hunger_restore"])
			if item_info.has("energy_restore"):
				player_ref.modify_energy(item_info["energy_restore"])
			if item_info.has("happiness_restore"):
				player_ref.modify_happiness(item_info["happiness_restore"])
			player_ref.remove_item(selected_item["id"])
			EventBus.notification_requested.emit("Used " + item_info.get("name", "item"), "info", 2.0)

		"medicine":
			if item_info.has("health_restore"):
				player_ref.modify_health(item_info["health_restore"])
			player_ref.remove_item(selected_item["id"])
			EventBus.notification_requested.emit("Used " + item_info.get("name", "item"), "info", 2.0)

	_refresh_inventory()
	_clear_selection()

func _on_drop_pressed() -> void:
	if selected_item.is_empty() or not player_ref:
		return

	player_ref.remove_item(selected_item["id"])
	EventBus.notification_requested.emit("Dropped item", "info", 2.0)

	_refresh_inventory()
	_clear_selection()

func get_item_info(item_id: String) -> Dictionary:
	return item_data.get(item_id, {})
