extends Node
class_name QuestSystem
## Handles quests and objectives in the game

# Quest data structure
var active_quests: Dictionary = {}
var completed_quests: Array[String] = []
var failed_quests: Array[String] = []

# Quest templates
var quest_database: Dictionary = {
	# Main Story Quests
	"main_arrival": {
		"title": "New Beginnings",
		"description": "You've just arrived in Veridian City. Time to get your bearings and find a place to stay.",
		"type": "main",
		"objectives": [
			{"id": "explore_downtown", "description": "Explore Downtown District", "type": "visit_location", "target": "downtown", "completed": false},
			{"id": "talk_to_local", "description": "Talk to a local resident", "type": "talk_to_npc", "target": "any", "completed": false},
			{"id": "find_housing", "description": "Find a place to stay", "type": "visit_location", "target": "housing_office", "completed": false}
		],
		"rewards": {"money": 100, "experience": 50}
	},
	"main_first_job": {
		"title": "Making Ends Meet",
		"description": "You need money to survive. Find a job in the city.",
		"type": "main",
		"prerequisites": ["main_arrival"],
		"objectives": [
			{"id": "check_jobs", "description": "Check available job listings", "type": "interact", "target": "job_board", "completed": false},
			{"id": "apply_job", "description": "Apply for a job", "type": "action", "target": "apply_job", "completed": false},
			{"id": "first_shift", "description": "Complete your first work shift", "type": "action", "target": "work_shift", "completed": false}
		],
		"rewards": {"money": 200, "experience": 100}
	},

	# Side Quests
	"side_bakers_delivery": {
		"title": "Baker's Dozen",
		"description": "Agnes at the bakery needs help delivering bread to customers around the market district.",
		"type": "side",
		"giver": "baker_agnes",
		"objectives": [
			{"id": "get_bread", "description": "Pick up the bread from Agnes", "type": "get_item", "target": "bread_delivery", "amount": 1, "completed": false},
			{"id": "deliver_1", "description": "Deliver to the first customer", "type": "visit_location", "target": "market_stall_1", "completed": false},
			{"id": "deliver_2", "description": "Deliver to the second customer", "type": "visit_location", "target": "market_stall_2", "completed": false},
			{"id": "return", "description": "Return to Agnes", "type": "talk_to_npc", "target": "baker_agnes", "completed": false}
		],
		"rewards": {"money": 50, "experience": 25, "items": ["bread", "bread"], "reputation": {"baker_agnes": 10}}
	},
	"side_journalist_lead": {
		"title": "Following the Trail",
		"description": "Journalist Mei Chen is investigating corruption. She needs someone to gather information.",
		"type": "side",
		"giver": "journalist_chen",
		"prerequisites": ["friendship_chen_25"],
		"objectives": [
			{"id": "meet_informant", "description": "Meet with the anonymous informant at the harbor", "type": "visit_location", "target": "harbor_pier_3", "completed": false},
			{"id": "get_documents", "description": "Obtain the confidential documents", "type": "get_item", "target": "confidential_docs", "amount": 1, "completed": false},
			{"id": "avoid_detection", "description": "Leave without being noticed", "type": "action", "target": "stealth_exit", "completed": false},
			{"id": "deliver_docs", "description": "Deliver the documents to Mei Chen", "type": "give_item", "target": "journalist_chen", "item": "confidential_docs", "completed": false}
		],
		"rewards": {"money": 300, "experience": 150, "reputation": {"journalist_chen": 20, "truth_seekers": 15, "city_government": -10}}
	},
	"side_street_kids": {
		"title": "Hungry Hearts",
		"description": "Sam and the street kids need food. Help them without attracting attention.",
		"type": "side",
		"giver": "street_kid_sam",
		"objectives": [
			{"id": "get_food", "description": "Obtain food for the kids", "type": "get_item", "target": "food_bundle", "amount": 5, "completed": false},
			{"id": "deliver_food", "description": "Bring the food to Sam's hideout", "type": "visit_location", "target": "abandoned_building", "completed": false}
		],
		"rewards": {"experience": 75, "reputation": {"street_kid_sam": 25}, "unlock": "underground_access"}
	},

	# Faction Quests
	"faction_union_rally": {
		"title": "Solidarity Forever",
		"description": "The union is organizing a rally. Help spread the word and ensure it goes smoothly.",
		"type": "faction",
		"faction": "workers_union",
		"giver": "union_leader_kowalski",
		"prerequisites": ["reputation_workers_union_25"],
		"objectives": [
			{"id": "distribute_flyers", "description": "Distribute flyers in the industrial district", "type": "action", "target": "distribute", "amount": 10, "completed": false},
			{"id": "recruit_workers", "description": "Convince workers to attend", "type": "talk_to_npc", "target": "workers", "amount": 5, "completed": false},
			{"id": "attend_rally", "description": "Attend the rally", "type": "visit_location", "target": "union_hall", "completed": false}
		],
		"rewards": {"money": 150, "experience": 100, "reputation": {"workers_union": 30, "veridian_corp": -20}}
	},

	# Romance/Relationship Quests
	"romance_kai_first_date": {
		"title": "Coffee and Causes",
		"description": "Kai has agreed to meet you for coffee. Make a good impression.",
		"type": "romance",
		"target_npc": "student_kai",
		"prerequisites": ["friendship_kai_50"],
		"objectives": [
			{"id": "meet_kai", "description": "Meet Kai at the university cafe", "type": "visit_location", "target": "university_cafe", "completed": false},
			{"id": "conversation", "description": "Have a meaningful conversation", "type": "dialogue", "target": "romance_kai_date_1", "completed": false},
			{"id": "gift", "description": "Give Kai a thoughtful gift (optional)", "type": "give_item", "target": "student_kai", "optional": true, "completed": false}
		],
		"rewards": {"experience": 50, "reputation": {"student_kai": 25}, "unlock": "romance_kai_path"}
	},

	# Mystery Quests
	"mystery_founders_treasure": {
		"title": "The Founder's Legacy",
		"description": "Rumors speak of Captain Veridian's lost treasure. Can you uncover the truth?",
		"type": "mystery",
		"objectives": [
			{"id": "research_history", "description": "Research the city's founding at the archives", "type": "visit_location", "target": "veridian_archives", "completed": false},
			{"id": "talk_to_elder", "description": "Speak with Elder Thorne about the old legends", "type": "talk_to_npc", "target": "elder_thorne", "completed": false},
			{"id": "find_first_clue", "description": "Discover the first clue", "type": "interact", "target": "lighthouse_plaque", "completed": false},
			{"id": "decode_message", "description": "Decode the hidden message", "type": "puzzle", "target": "founder_cipher", "completed": false},
			{"id": "find_treasure", "description": "Locate the treasure", "type": "visit_location", "target": "founders_vault", "completed": false}
		],
		"rewards": {"money": 10000, "experience": 500, "items": ["founders_compass"], "lore": ["legend_founders_treasure_solved"]}
	}
}

signal quest_started(quest_id: String)
signal quest_updated(quest_id: String, objective_id: String)
signal quest_completed(quest_id: String)
signal quest_failed(quest_id: String)

func _ready() -> void:
	_connect_signals()

func _connect_signals() -> void:
	EventBus.player_entered_district.connect(_on_location_visited)
	EventBus.player_entered_building.connect(_on_building_entered)
	EventBus.npc_conversation_ended.connect(_on_npc_talked)

func start_quest(quest_id: String) -> bool:
	if quest_id in active_quests or quest_id in completed_quests:
		return false

	if not quest_database.has(quest_id):
		return false

	var quest = quest_database[quest_id].duplicate(true)

	# Check prerequisites
	var prereqs = quest.get("prerequisites", [])
	for prereq in prereqs:
		if prereq.begins_with("friendship_"):
			# Check NPC friendship level
			var parts = prereq.split("_")
			var npc_id = parts[1]
			var required_level = int(parts[2])
			if NPCManager.get_relationship_level(npc_id) < required_level:
				return false
		elif prereq.begins_with("reputation_"):
			# Check faction reputation
			var parts = prereq.split("_")
			var faction_id = parts[1]
			var required_level = int(parts[2])
			# Would check faction reputation here
			pass
		elif prereq not in completed_quests:
			return false

	active_quests[quest_id] = quest
	quest_started.emit(quest_id)
	EventBus.quest_started.emit(quest_id)
	EventBus.notification_requested.emit("New Quest: " + quest["title"], "quest", 4.0)

	return true

func complete_objective(quest_id: String, objective_id: String) -> void:
	if quest_id not in active_quests:
		return

	var quest = active_quests[quest_id]
	for objective in quest["objectives"]:
		if objective["id"] == objective_id and not objective["completed"]:
			objective["completed"] = true
			quest_updated.emit(quest_id, objective_id)
			EventBus.quest_updated.emit(quest_id, objective_id)
			EventBus.notification_requested.emit("Objective complete: " + objective["description"], "info", 3.0)
			_check_quest_completion(quest_id)
			break

func _check_quest_completion(quest_id: String) -> void:
	if quest_id not in active_quests:
		return

	var quest = active_quests[quest_id]
	var all_complete = true

	for objective in quest["objectives"]:
		if not objective.get("optional", false) and not objective["completed"]:
			all_complete = false
			break

	if all_complete:
		_complete_quest(quest_id)

func _complete_quest(quest_id: String) -> void:
	if quest_id not in active_quests:
		return

	var quest = active_quests[quest_id]

	# Give rewards
	var rewards = quest.get("rewards", {})
	if rewards.has("money") and GameManager.player:
		GameManager.player.add_money(rewards["money"])
	if rewards.has("items") and GameManager.player:
		for item_id in rewards["items"]:
			GameManager.player.add_item(item_id)
	if rewards.has("reputation"):
		for npc_id in rewards["reputation"]:
			NPCManager.modify_relationship(npc_id, rewards["reputation"][npc_id], "Quest reward")
	if rewards.has("lore"):
		for lore_id in rewards["lore"]:
			LoreManager.discover_lore(lore_id)

	completed_quests.append(quest_id)
	active_quests.erase(quest_id)

	quest_completed.emit(quest_id)
	EventBus.quest_completed.emit(quest_id)
	EventBus.notification_requested.emit("Quest Complete: " + quest["title"], "quest", 5.0)

func fail_quest(quest_id: String) -> void:
	if quest_id not in active_quests:
		return

	var quest = active_quests[quest_id]
	failed_quests.append(quest_id)
	active_quests.erase(quest_id)

	quest_failed.emit(quest_id)
	EventBus.quest_failed.emit(quest_id)
	EventBus.notification_requested.emit("Quest Failed: " + quest["title"], "warning", 5.0)

func _on_location_visited(location_id: String) -> void:
	for quest_id in active_quests:
		var quest = active_quests[quest_id]
		for objective in quest["objectives"]:
			if objective["type"] == "visit_location" and objective["target"] == location_id:
				complete_objective(quest_id, objective["id"])

func _on_building_entered(building_id: String) -> void:
	_on_location_visited(building_id)

func _on_npc_talked(npc_id: String) -> void:
	for quest_id in active_quests:
		var quest = active_quests[quest_id]
		for objective in quest["objectives"]:
			if objective["type"] == "talk_to_npc":
				if objective["target"] == npc_id or objective["target"] == "any":
					complete_objective(quest_id, objective["id"])

func get_active_quests() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for quest_id in active_quests:
		var quest = active_quests[quest_id].duplicate()
		quest["id"] = quest_id
		result.append(quest)
	return result

func get_quest_info(quest_id: String) -> Dictionary:
	if active_quests.has(quest_id):
		return active_quests[quest_id]
	elif quest_database.has(quest_id):
		return quest_database[quest_id]
	return {}

func is_quest_active(quest_id: String) -> bool:
	return quest_id in active_quests

func is_quest_completed(quest_id: String) -> bool:
	return quest_id in completed_quests

func get_save_data() -> Dictionary:
	return {
		"active_quests": active_quests,
		"completed_quests": completed_quests,
		"failed_quests": failed_quests
	}

func load_save_data(data: Dictionary) -> void:
	active_quests = data.get("active_quests", {})
	completed_quests = data.get("completed_quests", [])
	failed_quests = data.get("failed_quests", [])
