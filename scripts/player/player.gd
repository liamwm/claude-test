extends CharacterBody2D
class_name Player
## Player character controller with needs, skills, and inventory

# Movement
const WALK_SPEED: float = 200.0
const RUN_SPEED: float = 350.0
const ACCELERATION: float = 800.0
const FRICTION: float = 1000.0

# Player Identity
var player_name: String = "Player"
var background: String = "working_class"
var money: int = 1000

# Needs (0-100)
var health: float = 100.0
var energy: float = 100.0
var hunger: float = 100.0
var happiness: float = 75.0
var social: float = 50.0
var hygiene: float = 100.0

# Need decay rates (per game hour)
var need_decay_rates: Dictionary = {
	"energy": 2.0,
	"hunger": 3.0,
	"social": 1.0,
	"hygiene": 1.5,
	"happiness": 0.5
}

# Skills (1-10)
var skills: Dictionary = {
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

# Skill experience (for leveling up)
var skill_experience: Dictionary = {}

# Inventory
var inventory: Array[Dictionary] = []
var max_inventory_slots: int = 20

# Job
var current_job: Dictionary = {}
var job_performance: float = 0.5
var days_employed: int = 0

# Faction reputation (-100 to 100)
var faction_reputation: Dictionary = {}

# State
var current_location: String = ""
var is_running: bool = false
var can_interact: bool = true
var interaction_target: Node2D = null

# Components
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var interaction_area: Area2D = $InteractionArea
@onready var camera: Camera2D = $Camera2D

signal need_critical(need_name: String, value: float)
signal skill_leveled_up(skill_name: String, new_level: int)
signal money_changed(old_amount: int, new_amount: int)
signal inventory_changed()

func _ready() -> void:
	GameManager.register_player(self)
	_initialize_skill_experience()
	_connect_signals()

func _initialize_skill_experience() -> void:
	for skill_name in skills:
		skill_experience[skill_name] = 0.0

func _connect_signals() -> void:
	EventBus.hour_changed.connect(_on_hour_changed)
	if interaction_area:
		interaction_area.body_entered.connect(_on_interaction_area_entered)
		interaction_area.body_exited.connect(_on_interaction_area_exited)

func _physics_process(delta: float) -> void:
	if not GameManager.can_player_move():
		velocity = Vector2.ZERO
		return

	var input_dir = _get_input_direction()
	is_running = Input.is_action_pressed("sprint") and energy > 10

	var target_speed = RUN_SPEED if is_running else WALK_SPEED

	if input_dir != Vector2.ZERO:
		velocity = velocity.move_toward(input_dir * target_speed, ACCELERATION * delta)
		_update_animation("walk" if not is_running else "run", input_dir)

		if is_running:
			energy -= 0.1  # Drain energy while running
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
		_update_animation("idle", Vector2.ZERO)

	move_and_slide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and can_interact and interaction_target:
		_interact_with_target()

	if event.is_action_pressed("inventory"):
		EventBus.menu_opened.emit("inventory")

	if event.is_action_pressed("journal"):
		EventBus.menu_opened.emit("journal")

	if event.is_action_pressed("map"):
		EventBus.menu_opened.emit("map")

func _get_input_direction() -> Vector2:
	var dir = Vector2.ZERO
	dir.x = Input.get_axis("move_left", "move_right")
	dir.y = Input.get_axis("move_up", "move_down")
	return dir.normalized()

func _update_animation(anim_name: String, direction: Vector2) -> void:
	if not animation_player:
		return

	var dir_suffix = ""
	if direction != Vector2.ZERO:
		if abs(direction.x) > abs(direction.y):
			dir_suffix = "_right" if direction.x > 0 else "_left"
		else:
			dir_suffix = "_down" if direction.y > 0 else "_up"

		# Flip sprite for left/right
		if sprite:
			sprite.flip_h = direction.x < 0

	var full_anim = anim_name + dir_suffix
	if animation_player.has_animation(full_anim):
		animation_player.play(full_anim)
	elif animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func _on_hour_changed(_hour: int) -> void:
	_decay_needs()

func _decay_needs() -> void:
	for need_name in need_decay_rates:
		var decay = need_decay_rates[need_name]
		match need_name:
			"energy":
				modify_energy(-decay)
			"hunger":
				modify_hunger(-decay)
			"social":
				modify_social(-decay)
			"hygiene":
				modify_hygiene(-decay)
			"happiness":
				# Happiness affected by other needs
				var need_factor = (energy + hunger + social + hygiene) / 400.0
				modify_happiness(-decay * (2.0 - need_factor))

func _on_interaction_area_entered(body: Node2D) -> void:
	if body.is_in_group("interactable"):
		interaction_target = body
		EventBus.notification_requested.emit("Press E to interact", "info", 2.0)

func _on_interaction_area_exited(body: Node2D) -> void:
	if body == interaction_target:
		interaction_target = null

func _interact_with_target() -> void:
	if not interaction_target:
		return

	if interaction_target.has_method("interact"):
		interaction_target.interact(self)

# === NEED MODIFIERS ===

func modify_health(amount: float) -> void:
	var old = health
	health = clampf(health + amount, 0.0, 100.0)
	if health != old:
		EventBus.player_health_changed.emit(old, health)
		if health <= 20:
			need_critical.emit("health", health)

func modify_energy(amount: float) -> void:
	var old = energy
	energy = clampf(energy + amount, 0.0, 100.0)
	if energy != old:
		EventBus.player_energy_changed.emit(old, energy)
		if energy <= 20:
			need_critical.emit("energy", energy)

func modify_hunger(amount: float) -> void:
	var old = hunger
	hunger = clampf(hunger + amount, 0.0, 100.0)
	if hunger != old:
		EventBus.player_hunger_changed.emit(old, hunger)
		if hunger <= 20:
			need_critical.emit("hunger", hunger)
			# Low hunger affects health
			modify_health(-1.0)

func modify_happiness(amount: float) -> void:
	var old = happiness
	happiness = clampf(happiness + amount, 0.0, 100.0)
	if happiness != old:
		EventBus.player_happiness_changed.emit(old, happiness)

func modify_social(amount: float) -> void:
	var old = social
	social = clampf(social + amount, 0.0, 100.0)
	if social != old and social <= 20:
		need_critical.emit("social", social)
		modify_happiness(-0.5)

func modify_hygiene(amount: float) -> void:
	var old = hygiene
	hygiene = clampf(hygiene + amount, 0.0, 100.0)
	if hygiene != old and hygiene <= 20:
		need_critical.emit("hygiene", hygiene)

# === MONEY ===

func add_money(amount: int) -> void:
	var old = money
	money += amount
	money_changed.emit(old, money)
	EventBus.player_money_changed.emit(old, money)
	GameManager.increment_stat("total_money_earned", amount)

func spend_money(amount: int) -> bool:
	if money >= amount:
		var old = money
		money -= amount
		money_changed.emit(old, money)
		EventBus.player_money_changed.emit(old, money)
		return true
	return false

func can_afford(amount: int) -> bool:
	return money >= amount

# === SKILLS ===

func add_skill_experience(skill_name: String, amount: float) -> void:
	if not skills.has(skill_name):
		return

	skill_experience[skill_name] += amount

	# Check for level up (100 XP per level, scaling)
	var current_level = skills[skill_name]
	var xp_needed = current_level * 100.0

	if skill_experience[skill_name] >= xp_needed and current_level < 10:
		skill_experience[skill_name] -= xp_needed
		skills[skill_name] += 1
		skill_leveled_up.emit(skill_name, skills[skill_name])
		EventBus.player_skill_increased.emit(skill_name, current_level, skills[skill_name])
		EventBus.notification_requested.emit(skill_name.capitalize() + " increased to " + str(skills[skill_name]) + "!", "info", 3.0)

func get_skill_level(skill_name: String) -> int:
	return skills.get(skill_name, 0)

# === INVENTORY ===

func add_item(item_id: String, quantity: int = 1) -> bool:
	# Check for existing stack
	for item in inventory:
		if item["id"] == item_id:
			item["quantity"] += quantity
			inventory_changed.emit()
			return true

	# Add new item
	if inventory.size() < max_inventory_slots:
		inventory.append({"id": item_id, "quantity": quantity})
		inventory_changed.emit()
		return true

	return false  # Inventory full

func remove_item(item_id: String, quantity: int = 1) -> bool:
	for i in range(inventory.size()):
		if inventory[i]["id"] == item_id:
			inventory[i]["quantity"] -= quantity
			if inventory[i]["quantity"] <= 0:
				inventory.remove_at(i)
			inventory_changed.emit()
			return true
	return false

func has_item(item_id: String, quantity: int = 1) -> bool:
	for item in inventory:
		if item["id"] == item_id and item["quantity"] >= quantity:
			return true
	return false

func get_item_count(item_id: String) -> int:
	for item in inventory:
		if item["id"] == item_id:
			return item["quantity"]
	return 0

# === JOB ===

func set_job(job: Dictionary) -> void:
	var old_job = current_job.get("id", "")
	current_job = job
	days_employed = 0
	job_performance = 0.5
	EventBus.player_job_changed.emit(old_job, job.get("id", ""))

func quit_job() -> void:
	var old_job = current_job.get("id", "")
	current_job = {}
	days_employed = 0
	EventBus.player_job_changed.emit(old_job, "")

func work_shift() -> int:
	if current_job.is_empty():
		return 0

	# Calculate earnings based on wage, skill, and performance
	var base_wage = current_job.get("wage", 0.0)
	var skill_req = EconomyManager.job_categories.get(current_job.get("category", ""), {}).get("skill_req", "")
	var skill_level = skills.get(skill_req, 1)
	var wage = EconomyManager.calculate_wage(base_wage, skill_level, days_employed / 30)

	# Performance affects earnings
	wage *= (0.8 + job_performance * 0.4)

	var earnings = int(wage * 8)  # 8 hour shift
	add_money(earnings)

	# Gain experience in relevant skill
	add_skill_experience(skill_req, 5.0)

	# Energy cost
	modify_energy(-30.0)

	# Update performance based on needs
	var need_factor = (energy + hunger + happiness) / 300.0
	job_performance = clampf(job_performance + (need_factor - 0.5) * 0.1, 0.0, 1.0)

	days_employed += 1

	return earnings

# === REPUTATION ===

func modify_faction_reputation(faction_id: String, amount: int) -> void:
	if not faction_reputation.has(faction_id):
		faction_reputation[faction_id] = 0

	var old = faction_reputation[faction_id]
	faction_reputation[faction_id] = clampi(old + amount, -100, 100)
	EventBus.player_reputation_changed.emit(faction_id, old, faction_reputation[faction_id])

func get_faction_reputation(faction_id: String) -> int:
	return faction_reputation.get(faction_id, 0)

# === LOCATION ===

func enter_location(location_id: String) -> void:
	current_location = location_id
	EventBus.player_entered_building.emit(location_id)

func exit_location() -> void:
	var old = current_location
	current_location = ""
	EventBus.player_exited_building.emit(old)

# === SAVE/LOAD ===

func get_save_data() -> Dictionary:
	return {
		"name": player_name,
		"background": background,
		"money": money,
		"position": {"x": global_position.x, "y": global_position.y},
		"needs": {
			"health": health,
			"energy": energy,
			"hunger": hunger,
			"happiness": happiness,
			"social": social,
			"hygiene": hygiene
		},
		"skills": skills,
		"skill_experience": skill_experience,
		"inventory": inventory,
		"current_job": current_job,
		"job_performance": job_performance,
		"days_employed": days_employed,
		"faction_reputation": faction_reputation,
		"current_location": current_location
	}

func load_save_data(data: Dictionary) -> void:
	player_name = data.get("name", "Player")
	background = data.get("background", "working_class")
	money = data.get("money", 1000)

	var pos = data.get("position", {})
	if pos.has("x") and pos.has("y"):
		global_position = Vector2(pos["x"], pos["y"])

	var needs = data.get("needs", {})
	health = needs.get("health", 100.0)
	energy = needs.get("energy", 100.0)
	hunger = needs.get("hunger", 100.0)
	happiness = needs.get("happiness", 75.0)
	social = needs.get("social", 50.0)
	hygiene = needs.get("hygiene", 100.0)

	skills = data.get("skills", skills)
	skill_experience = data.get("skill_experience", skill_experience)
	inventory = data.get("inventory", [])
	current_job = data.get("current_job", {})
	job_performance = data.get("job_performance", 0.5)
	days_employed = data.get("days_employed", 0)
	faction_reputation = data.get("faction_reputation", {})
	current_location = data.get("current_location", "")
