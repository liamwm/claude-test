extends Node
## Main Game Manager - Controls game state and coordinates all systems

enum GameState { MENU, PLAYING, PAUSED, DIALOGUE, CUTSCENE, LOADING }

var current_state: GameState = GameState.MENU
var player: Node2D = null
var current_district: String = ""
var game_started: bool = false
var debug_mode: bool = false

# Game Statistics
var stats: Dictionary = {
	"days_played": 0,
	"total_money_earned": 0,
	"npcs_befriended": 0,
	"quests_completed": 0,
	"items_crafted": 0,
	"buildings_owned": 0,
	"crimes_witnessed": 0,
	"festivals_attended": 0
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and game_started:
		toggle_pause()

func start_new_game(player_name: String, player_background: String) -> void:
	current_state = GameState.LOADING

	# Initialize all managers
	TimeManager.reset_time()
	EconomyManager.initialize_economy()
	NPCManager.initialize_npcs()
	LoreManager.initialize_lore()

	# Create player data
	var player_data = {
		"name": player_name,
		"background": player_background,
		"money": _get_starting_money(player_background),
		"skills": _get_starting_skills(player_background),
		"reputation": {}
	}

	game_started = true
	current_state = GameState.PLAYING

	EventBus.notification_requested.emit("Welcome to Veridian City, " + player_name + "!", "info", 5.0)

func _get_starting_money(background: String) -> int:
	match background:
		"wealthy_heir": return 50000
		"middle_class": return 5000
		"working_class": return 1000
		"immigrant": return 500
		"runaway": return 100
		_: return 1000

func _get_starting_skills(background: String) -> Dictionary:
	var base_skills = {
		"charisma": 1,
		"intelligence": 1,
		"strength": 1,
		"creativity": 1,
		"technical": 1,
		"cooking": 1,
		"gardening": 1,
		"music": 1,
		"art": 1,
		"business": 1,
		"medicine": 1,
		"law": 1,
		"athletics": 1,
		"stealth": 1,
		"persuasion": 1
	}

	match background:
		"wealthy_heir":
			base_skills["business"] = 3
			base_skills["charisma"] = 2
		"middle_class":
			base_skills["intelligence"] = 2
		"working_class":
			base_skills["strength"] = 2
			base_skills["technical"] = 2
		"immigrant":
			base_skills["cooking"] = 2
			base_skills["persuasion"] = 2
		"runaway":
			base_skills["stealth"] = 3
			base_skills["athletics"] = 2

	return base_skills

func toggle_pause() -> void:
	if current_state == GameState.PLAYING:
		current_state = GameState.PAUSED
		get_tree().paused = true
		EventBus.game_paused.emit()
	elif current_state == GameState.PAUSED:
		current_state = GameState.PLAYING
		get_tree().paused = false
		EventBus.game_resumed.emit()

func enter_dialogue() -> void:
	if current_state == GameState.PLAYING:
		current_state = GameState.DIALOGUE

func exit_dialogue() -> void:
	if current_state == GameState.DIALOGUE:
		current_state = GameState.PLAYING

func enter_cutscene() -> void:
	current_state = GameState.CUTSCENE

func exit_cutscene() -> void:
	current_state = GameState.PLAYING

func is_playing() -> bool:
	return current_state == GameState.PLAYING

func can_player_move() -> bool:
	return current_state == GameState.PLAYING

func register_player(p: Node2D) -> void:
	player = p

func increment_stat(stat_name: String, amount: int = 1) -> void:
	if stats.has(stat_name):
		stats[stat_name] += amount

func get_stat(stat_name: String) -> int:
	return stats.get(stat_name, 0)

func get_save_data() -> Dictionary:
	return {
		"stats": stats,
		"current_district": current_district,
		"game_started": game_started
	}

func load_save_data(data: Dictionary) -> void:
	stats = data.get("stats", stats)
	current_district = data.get("current_district", "")
	game_started = data.get("game_started", false)
