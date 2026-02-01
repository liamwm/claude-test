extends CharacterBody2D
class_name NPC
## Base NPC class with personality, schedule, and interaction systems

# NPC Identity
@export var npc_id: String = ""
var npc_data: Dictionary = {}

# Movement
const WALK_SPEED: float = 100.0
var target_position: Vector2 = Vector2.ZERO
var path: Array[Vector2] = []
var path_index: int = 0

# State
var current_location: String = ""
var current_activity: String = ""
var current_mood: String = "neutral"
var is_talking: bool = false
var is_busy: bool = false

# Schedule
var schedule_type: String = ""
var current_schedule: Dictionary = {}

# Dialogue
var dialogue_cooldown: float = 0.0
const DIALOGUE_COOLDOWN_TIME: float = 30.0  # Seconds between conversations

# Components
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var interaction_area: Area2D = $InteractionArea
@onready var name_label: Label = $NameLabel
@onready var mood_indicator: Sprite2D = $MoodIndicator

signal conversation_started()
signal conversation_ended()

func _ready() -> void:
	add_to_group("interactable")
	add_to_group("npcs")
	_load_npc_data()
	_setup_visuals()

func _load_npc_data() -> void:
	if npc_id == "":
		return

	npc_data = NPCManager.get_npc_template(npc_id)
	if npc_data.is_empty():
		push_warning("NPC data not found for: " + npc_id)
		return

	schedule_type = npc_data.get("schedule_type", "worker")
	current_mood = "neutral"

	NPCManager.register_active_npc(npc_id, self)

func _setup_visuals() -> void:
	if name_label and npc_data.has("name"):
		name_label.text = npc_data["name"]

	_update_mood_indicator()

func _exit_tree() -> void:
	NPCManager.unregister_npc(npc_id)

func _process(delta: float) -> void:
	if dialogue_cooldown > 0:
		dialogue_cooldown -= delta

	_update_mood_indicator()

func _physics_process(delta: float) -> void:
	if is_talking or is_busy:
		velocity = Vector2.ZERO
		return

	if path.size() > 0 and path_index < path.size():
		var target = path[path_index]
		var direction = (target - global_position).normalized()
		var distance = global_position.distance_to(target)

		if distance < 10.0:
			path_index += 1
			if path_index >= path.size():
				_arrived_at_destination()
		else:
			velocity = direction * WALK_SPEED
			_update_animation("walk", direction)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, 500 * delta)
		if velocity.length() < 10:
			_update_animation("idle", Vector2.ZERO)

	move_and_slide()

func _update_animation(anim_name: String, direction: Vector2) -> void:
	if not animation_player:
		return

	if direction != Vector2.ZERO and sprite:
		sprite.flip_h = direction.x < 0

	if animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func _update_mood_indicator() -> void:
	if not mood_indicator:
		return

	# Different colors for different moods
	match current_mood:
		"happy":
			mood_indicator.modulate = Color.GREEN
		"sad":
			mood_indicator.modulate = Color.BLUE
		"angry":
			mood_indicator.modulate = Color.RED
		"anxious":
			mood_indicator.modulate = Color.YELLOW
		"neutral":
			mood_indicator.modulate = Color.WHITE
		_:
			mood_indicator.modulate = Color.GRAY

# === SCHEDULE SYSTEM ===

func update_schedule() -> void:
	var hour = TimeManager.current_hour
	var is_weekend = TimeManager.is_weekend()
	var day_type = "weekend" if is_weekend else "weekday"

	var schedule = NPCManager.npc_schedules.get(schedule_type, {})
	var day_schedule = schedule.get(day_type, {})

	# Find current activity based on hour
	for time_range in day_schedule:
		var parts = time_range.split("-")
		if parts.size() == 2:
			var start_hour = int(parts[0])
			var end_hour = int(parts[1])

			# Handle overnight ranges (e.g., "22-6")
			var in_range = false
			if start_hour > end_hour:
				in_range = hour >= start_hour or hour < end_hour
			else:
				in_range = hour >= start_hour and hour < end_hour

			if in_range:
				var new_activity = day_schedule[time_range]
				if new_activity != current_activity:
					_change_activity(new_activity)
				break

func _change_activity(activity: String) -> void:
	current_activity = activity
	EventBus.npc_schedule_changed.emit(npc_id, activity)

	# Set destination based on activity
	match activity:
		"home_sleeping", "home_evening", "home_morning", "home_morning_routine", "home_dinner", "home_relaxing", "home_studying", "home_socializing":
			_go_to_location(npc_data.get("home", ""))
		"workplace", "workplace_office", "shop_working", "studio_working":
			_go_to_location(npc_data.get("workplace", ""))
		"commuting":
			# Will pathfind to next location
			pass
		_:
			# Handle various activities
			pass

func _go_to_location(location_id: String) -> void:
	if location_id == "":
		return

	current_location = location_id
	# In a full implementation, this would use pathfinding
	# For now, we'll just set a target position
	# target_position = LocationManager.get_location_position(location_id)
	# path = NavigationServer2D.find_path(global_position, target_position)
	# path_index = 0

func _arrived_at_destination() -> void:
	path.clear()
	path_index = 0
	# Perform activity-specific behavior
	_do_current_activity()

func _do_current_activity() -> void:
	match current_activity:
		"home_sleeping":
			is_busy = true
		"workplace", "workplace_office":
			is_busy = true
		_:
			is_busy = false

# === MOOD SYSTEM ===

func update_mood() -> void:
	var relationship = NPCManager.get_relationship_level(npc_id)
	var personality = npc_data.get("personality", [])

	# Base mood on time of day and personality
	var time_of_day = TimeManager.get_time_of_day()
	var new_mood = "neutral"

	if "optimistic" in personality:
		new_mood = "happy"
	elif "pessimistic" in personality:
		new_mood = "sad"

	# Mood affected by time
	if time_of_day == "late_night" and current_activity != "home_sleeping":
		new_mood = "tired"

	# Mood affected by relationship with player
	if relationship > 50:
		if randf() > 0.5:
			new_mood = "happy"
	elif relationship < -25:
		if randf() > 0.5:
			new_mood = "angry"

	if new_mood != current_mood:
		var old_mood = current_mood
		current_mood = new_mood
		EventBus.npc_mood_changed.emit(npc_id, old_mood, new_mood)

# === INTERACTION ===

func interact(player: Player) -> void:
	if is_busy:
		EventBus.notification_requested.emit(npc_data.get("name", "NPC") + " is busy right now.", "info", 2.0)
		return

	if dialogue_cooldown > 0:
		EventBus.notification_requested.emit(npc_data.get("name", "NPC") + " doesn't want to talk right now.", "info", 2.0)
		return

	start_conversation(player)

func start_conversation(player: Player) -> void:
	is_talking = true
	dialogue_cooldown = DIALOGUE_COOLDOWN_TIME
	conversation_started.emit()

	GameManager.enter_dialogue()
	EventBus.npc_conversation_started.emit(npc_id)

	# Face the player
	if sprite:
		sprite.flip_h = player.global_position.x < global_position.x

	# Build dialogue based on relationship and mood
	var dialogue = _build_dialogue()
	EventBus.dialogue_requested.emit(npc_id, dialogue)

func end_conversation() -> void:
	is_talking = false
	conversation_ended.emit()

	GameManager.exit_dialogue()
	EventBus.npc_conversation_ended.emit(npc_id)

	# Improve relationship slightly for talking
	NPCManager.modify_relationship(npc_id, 1, "Had a conversation")

func _build_dialogue() -> String:
	var relationship = NPCManager.get_relationship_level(npc_id)
	var rel_name = NPCManager.get_relationship_name(npc_id)
	var personality = npc_data.get("personality", [])
	var name = npc_data.get("name", "NPC")

	var greetings = _get_greetings(relationship, personality)
	var topics = _get_conversation_topics(relationship)

	# Return a dialogue ID that the dialogue system will use
	return "greeting_" + current_mood

func _get_greetings(relationship: int, personality: Array) -> Array[String]:
	var greetings: Array[String] = []

	if relationship >= 75:
		greetings.append("My dear friend! So wonderful to see you!")
		greetings.append("There you are! I was hoping you'd come by.")
	elif relationship >= 50:
		greetings.append("Good to see you again!")
		greetings.append("Hey there, friend!")
	elif relationship >= 25:
		greetings.append("Oh, hello there.")
		greetings.append("Nice to see you.")
	elif relationship >= 0:
		greetings.append("Yes? Can I help you?")
		greetings.append("Hello.")
	elif relationship >= -25:
		greetings.append("What do you want?")
		greetings.append("Oh. It's you.")
	else:
		greetings.append("You have some nerve showing your face here.")
		greetings.append("Leave me alone.")

	return greetings

func _get_conversation_topics(relationship: int) -> Array[String]:
	var topics: Array[String] = []
	var backstory = npc_data.get("backstory", "")
	var occupation = npc_data.get("occupation", "")
	var likes = npc_data.get("likes", [])
	var secrets = npc_data.get("secrets", [])

	# Basic topics
	topics.append("weather")
	topics.append("work")

	if relationship >= 25:
		topics.append("hobbies")
		topics.append("city_news")

	if relationship >= 50:
		topics.append("personal_life")
		topics.append("opinions")

	if relationship >= 75:
		topics.append("deep_thoughts")
		if secrets.size() > 0:
			topics.append("secrets")

	return topics

# === GIFT SYSTEM ===

func receive_gift(item_id: String, player: Player) -> void:
	var result = NPCManager.give_gift(npc_id, item_id)

	if result["success"]:
		# Play reaction animation
		match result["reaction"]:
			"loved":
				_play_reaction("love")
				EventBus.notification_requested.emit(npc_data.get("name", "NPC") + " loved your gift!", "info", 3.0)
			"hated":
				_play_reaction("angry")
				EventBus.notification_requested.emit(npc_data.get("name", "NPC") + " didn't like that at all...", "warning", 3.0)
			_:
				_play_reaction("neutral")
				EventBus.notification_requested.emit(npc_data.get("name", "NPC") + " accepted your gift.", "info", 3.0)

		player.remove_item(item_id)

func _play_reaction(reaction: String) -> void:
	if animation_player and animation_player.has_animation("react_" + reaction):
		animation_player.play("react_" + reaction)

# === UTILITY ===

func get_display_name() -> String:
	return npc_data.get("name", "Unknown")

func get_title() -> String:
	return npc_data.get("title", "")

func get_full_title() -> String:
	var title = get_title()
	if title != "":
		return get_display_name() + " - " + title
	return get_display_name()

func is_available_for_romance() -> bool:
	var relationship = NPCManager.get_relationship_level(npc_id)
	var personality = npc_data.get("personality", [])
	return relationship >= 75 and "romantic" in personality

func get_save_data() -> Dictionary:
	return {
		"npc_id": npc_id,
		"position": {"x": global_position.x, "y": global_position.y},
		"current_mood": current_mood,
		"current_activity": current_activity,
		"current_location": current_location
	}

func load_save_data(data: Dictionary) -> void:
	var pos = data.get("position", {})
	if pos.has("x") and pos.has("y"):
		global_position = Vector2(pos["x"], pos["y"])

	current_mood = data.get("current_mood", "neutral")
	current_activity = data.get("current_activity", "")
	current_location = data.get("current_location", "")
