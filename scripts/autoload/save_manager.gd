extends Node
## Save Manager - Handles saving and loading game data

const SAVE_DIR = "user://saves/"
const SAVE_EXTENSION = ".veridian"
const MAX_SAVE_SLOTS = 10
const AUTOSAVE_INTERVAL = 300.0  # 5 minutes

var current_save_slot: int = -1
var autosave_timer: float = 0.0
var autosave_enabled: bool = true

func _ready() -> void:
	_ensure_save_directory()

func _process(delta: float) -> void:
	if autosave_enabled and GameManager.game_started:
		autosave_timer += delta
		if autosave_timer >= AUTOSAVE_INTERVAL:
			autosave_timer = 0.0
			autosave()

func _ensure_save_directory() -> void:
	var dir = DirAccess.open("user://")
	if dir and not dir.dir_exists("saves"):
		dir.make_dir("saves")

func save_game(slot: int) -> Dictionary:
	if slot < 0 or slot >= MAX_SAVE_SLOTS:
		return {"success": false, "error": "Invalid save slot"}

	var save_data = _gather_save_data()
	var save_path = SAVE_DIR + "save_" + str(slot) + SAVE_EXTENSION

	var file = FileAccess.open(save_path, FileAccess.WRITE)
	if not file:
		return {"success": false, "error": "Could not open save file"}

	var json_string = JSON.stringify(save_data, "\t")
	file.store_string(json_string)
	file.close()

	current_save_slot = slot
	EventBus.game_saved.emit()

	return {"success": true, "slot": slot}

func load_game(slot: int) -> Dictionary:
	if slot < 0 or slot >= MAX_SAVE_SLOTS:
		return {"success": false, "error": "Invalid save slot"}

	var save_path = SAVE_DIR + "save_" + str(slot) + SAVE_EXTENSION

	if not FileAccess.file_exists(save_path):
		return {"success": false, "error": "Save file does not exist"}

	var file = FileAccess.open(save_path, FileAccess.READ)
	if not file:
		return {"success": false, "error": "Could not open save file"}

	var json_string = file.get_as_text()
	file.close()

	var json = JSON.new()
	var parse_result = json.parse(json_string)
	if parse_result != OK:
		return {"success": false, "error": "Could not parse save file"}

	var save_data = json.data
	_apply_save_data(save_data)

	current_save_slot = slot
	EventBus.game_loaded.emit()

	return {"success": true, "slot": slot}

func autosave() -> void:
	if current_save_slot >= 0:
		save_game(current_save_slot)
	else:
		# Save to autosave slot (slot 0)
		var save_data = _gather_save_data()
		save_data["is_autosave"] = true
		var save_path = SAVE_DIR + "autosave" + SAVE_EXTENSION

		var file = FileAccess.open(save_path, FileAccess.WRITE)
		if file:
			var json_string = JSON.stringify(save_data, "\t")
			file.store_string(json_string)
			file.close()
			EventBus.notification_requested.emit("Game autosaved", "info", 2.0)

func get_save_slots() -> Array[Dictionary]:
	var slots: Array[Dictionary] = []

	for i in range(MAX_SAVE_SLOTS):
		var save_path = SAVE_DIR + "save_" + str(i) + SAVE_EXTENSION
		var slot_info = {"slot": i, "exists": false}

		if FileAccess.file_exists(save_path):
			var file = FileAccess.open(save_path, FileAccess.READ)
			if file:
				var json_string = file.get_as_text()
				file.close()

				var json = JSON.new()
				if json.parse(json_string) == OK:
					var data = json.data
					slot_info["exists"] = true
					slot_info["player_name"] = data.get("player", {}).get("name", "Unknown")
					slot_info["playtime"] = data.get("meta", {}).get("playtime", 0)
					slot_info["date"] = data.get("time", {}).get("date_string", "Unknown")
					slot_info["save_date"] = data.get("meta", {}).get("save_date", "Unknown")

		slots.append(slot_info)

	# Check for autosave
	var autosave_path = SAVE_DIR + "autosave" + SAVE_EXTENSION
	if FileAccess.file_exists(autosave_path):
		var file = FileAccess.open(autosave_path, FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			file.close()

			var json = JSON.new()
			if json.parse(json_string) == OK:
				var data = json.data
				slots.append({
					"slot": -1,
					"exists": true,
					"is_autosave": true,
					"player_name": data.get("player", {}).get("name", "Unknown"),
					"date": data.get("time", {}).get("date_string", "Unknown"),
					"save_date": data.get("meta", {}).get("save_date", "Unknown")
				})

	return slots

func delete_save(slot: int) -> bool:
	var save_path = SAVE_DIR + "save_" + str(slot) + SAVE_EXTENSION

	if FileAccess.file_exists(save_path):
		var dir = DirAccess.open(SAVE_DIR)
		if dir:
			dir.remove("save_" + str(slot) + SAVE_EXTENSION)
			return true

	return false

func _gather_save_data() -> Dictionary:
	var save_data = {
		"meta": {
			"version": "1.0",
			"save_date": Time.get_datetime_string_from_system(),
			"playtime": GameManager.stats.get("days_played", 0)
		},
		"game": GameManager.get_save_data(),
		"time": TimeManager.get_save_data(),
		"economy": EconomyManager.get_save_data(),
		"npcs": NPCManager.get_save_data(),
		"lore": LoreManager.get_save_data(),
		"player": _get_player_save_data()
	}

	# Add time strings for display
	save_data["time"]["date_string"] = TimeManager.get_date_string()

	return save_data

func _apply_save_data(save_data: Dictionary) -> void:
	if save_data.has("game"):
		GameManager.load_save_data(save_data["game"])
	if save_data.has("time"):
		TimeManager.load_save_data(save_data["time"])
	if save_data.has("economy"):
		EconomyManager.load_save_data(save_data["economy"])
	if save_data.has("npcs"):
		NPCManager.load_save_data(save_data["npcs"])
	if save_data.has("lore"):
		LoreManager.load_save_data(save_data["lore"])
	if save_data.has("player"):
		_apply_player_save_data(save_data["player"])

func _get_player_save_data() -> Dictionary:
	if GameManager.player and is_instance_valid(GameManager.player):
		if GameManager.player.has_method("get_save_data"):
			return GameManager.player.get_save_data()
	return {}

func _apply_player_save_data(data: Dictionary) -> void:
	if GameManager.player and is_instance_valid(GameManager.player):
		if GameManager.player.has_method("load_save_data"):
			GameManager.player.load_save_data(data)

func has_any_saves() -> bool:
	for i in range(MAX_SAVE_SLOTS):
		var save_path = SAVE_DIR + "save_" + str(i) + SAVE_EXTENSION
		if FileAccess.file_exists(save_path):
			return true

	var autosave_path = SAVE_DIR + "autosave" + SAVE_EXTENSION
	return FileAccess.file_exists(autosave_path)
