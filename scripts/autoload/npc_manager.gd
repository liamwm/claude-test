extends Node
## NPC Manager - Manages all NPCs in Veridian City

# NPC Data Storage
var npc_templates: Dictionary = {}
var active_npcs: Dictionary = {}  # Currently spawned NPCs
var npc_relationships: Dictionary = {}  # player -> npc relationship data
var npc_schedules: Dictionary = {}
var npc_memories: Dictionary = {}  # NPCs remember interactions

# Personality Traits
const PERSONALITY_TRAITS: Array[String] = [
	"friendly", "reserved", "ambitious", "lazy", "honest", "deceptive",
	"generous", "greedy", "brave", "cowardly", "curious", "apathetic",
	"optimistic", "pessimistic", "romantic", "pragmatic", "artistic",
	"analytical", "rebellious", "traditional", "spiritual", "skeptical"
]

# Mood States
const MOOD_STATES: Array[String] = [
	"happy", "sad", "angry", "anxious", "excited", "bored",
	"tired", "energetic", "stressed", "relaxed", "loving", "lonely"
]

# Relationship Levels
const RELATIONSHIP_LEVELS: Dictionary = {
	-100: "Nemesis",
	-75: "Enemy",
	-50: "Hostile",
	-25: "Disliked",
	0: "Stranger",
	25: "Acquaintance",
	50: "Friend",
	75: "Close Friend",
	90: "Best Friend",
	100: "Soulmate"
}

func _ready() -> void:
	EventBus.hour_changed.connect(_on_hour_changed)
	EventBus.day_changed.connect(_on_day_changed)

func initialize_npcs() -> void:
	_create_npc_templates()
	_initialize_schedules()

func _create_npc_templates() -> void:
	npc_templates = {
		# === DOWNTOWN DISTRICT ===
		"mayor_blackwood": {
			"name": "Eleanor Blackwood",
			"title": "Mayor of Veridian City",
			"age": 52,
			"gender": "female",
			"occupation": "politician",
			"district": "downtown",
			"workplace": "city_hall",
			"home": "hillside_mansion",
			"personality": ["ambitious", "deceptive", "pragmatic"],
			"traits": {"charisma": 8, "intelligence": 7, "honesty": 3},
			"backstory": "Third-generation politician from old Veridian money. Publicly champions progress while privately serving corporate interests.",
			"secrets": ["Accepts bribes from Veridian Corp", "Had an affair with a council member"],
			"relationships": {"councilman_pierce": 60, "ceo_harrington": 80, "journalist_chen": -40},
			"schedule_type": "executive",
			"dialogue_style": "formal",
			"likes": ["power", "fine_wine", "classical_music"],
			"dislikes": ["journalists", "protests", "transparency"]
		},

		"ceo_harrington": {
			"name": "Victor Harrington",
			"title": "CEO of Veridian Corporation",
			"age": 61,
			"gender": "male",
			"occupation": "executive",
			"district": "downtown",
			"workplace": "veridian_tower",
			"home": "hillside_estate",
			"personality": ["ambitious", "greedy", "analytical"],
			"traits": {"charisma": 6, "intelligence": 9, "ruthlessness": 9},
			"backstory": "Built Veridian Corp from his father's small trading company into a megacorporation. Will do anything to maintain control.",
			"secrets": ["Embezzlement scheme", "Bribes city officials", "Covered up factory accident"],
			"relationships": {"mayor_blackwood": 75, "daughter_harrington": 40, "union_leader": -80},
			"schedule_type": "executive",
			"dialogue_style": "corporate",
			"likes": ["money", "control", "efficiency"],
			"dislikes": ["unions", "regulations", "his_conscience"]
		},

		"journalist_chen": {
			"name": "Mei Chen",
			"title": "Investigative Journalist",
			"age": 34,
			"gender": "female",
			"occupation": "journalist",
			"district": "downtown",
			"workplace": "veridian_times",
			"home": "downtown_apt_102",
			"personality": ["curious", "brave", "honest"],
			"traits": {"charisma": 6, "intelligence": 8, "persistence": 9},
			"backstory": "Award-winning journalist investigating corruption in Veridian City. Her articles have made powerful enemies.",
			"secrets": ["Has evidence against the mayor", "Receives anonymous tips from inside City Hall"],
			"relationships": {"mayor_blackwood": -50, "informant_pike": 70, "editor_jones": 55},
			"schedule_type": "journalist",
			"dialogue_style": "inquisitive",
			"likes": ["truth", "coffee", "books"],
			"dislikes": ["corruption", "censorship", "lies"]
		},

		# === HARBOR DISTRICT ===
		"captain_marina": {
			"name": "Rosa Marina",
			"title": "Harbor Master",
			"age": 48,
			"gender": "female",
			"occupation": "harbor_master",
			"district": "harbor",
			"workplace": "harbor_authority",
			"home": "harbor_apt_201",
			"personality": ["honest", "brave", "traditional"],
			"traits": {"charisma": 5, "strength": 7, "seamanship": 10},
			"backstory": "Former merchant captain who now runs the harbor. Knows every ship and smuggler in Veridian.",
			"secrets": ["Allows certain smugglers to operate for information", "Lost her husband to pirates"],
			"relationships": {"dock_workers": 70, "smuggler_vance": 20, "coast_guard": 60},
			"schedule_type": "harbor",
			"dialogue_style": "nautical",
			"likes": ["the_sea", "honest_work", "rum"],
			"dislikes": ["pirates", "corruption", "landlubbers"]
		},

		"smuggler_vance": {
			"name": "Derek Vance",
			"title": "\"Import/Export Specialist\"",
			"age": 38,
			"gender": "male",
			"occupation": "smuggler",
			"district": "harbor",
			"workplace": "the_rusty_anchor",
			"home": "harbor_warehouse",
			"personality": ["deceptive", "brave", "generous"],
			"traits": {"charisma": 7, "stealth": 8, "connections": 9},
			"backstory": "Charming smuggler who deals in everything from rare goods to information. Has a code: no drugs, no weapons.",
			"secrets": ["Works as informant for journalist Chen", "Smuggles refugees from war-torn regions"],
			"relationships": {"captain_marina": 30, "gang_leader": -20, "journalist_chen": 50},
			"schedule_type": "criminal",
			"dialogue_style": "charming",
			"likes": ["adventure", "money", "helping_underdogs"],
			"dislikes": ["violence", "drug_dealers", "betrayal"]
		},

		# === OLD TOWN DISTRICT ===
		"elder_thorne": {
			"name": "Aldric Thorne",
			"title": "Historian & Keeper of the Archives",
			"age": 78,
			"gender": "male",
			"occupation": "historian",
			"district": "old_town",
			"workplace": "veridian_archives",
			"home": "oldtown_house_01",
			"personality": ["curious", "traditional", "honest"],
			"traits": {"charisma": 4, "intelligence": 10, "wisdom": 10},
			"backstory": "Last keeper of the old ways. Knows the true history of Veridian, including secrets the powerful want buried.",
			"secrets": ["Knows the location of the Founder's Vault", "Descendant of the original Veridian family"],
			"relationships": {"librarian": 80, "mayor_blackwood": -30, "professor_wells": 75},
			"schedule_type": "scholar",
			"dialogue_style": "wise",
			"likes": ["history", "books", "tea"],
			"dislikes": ["modernization", "forgotten_traditions", "noise"]
		},

		"fortune_teller_zara": {
			"name": "Madame Zara",
			"title": "Seer of the Mists",
			"age": 55,
			"gender": "female",
			"occupation": "fortune_teller",
			"district": "old_town",
			"workplace": "mystic_parlor",
			"home": "oldtown_shop",
			"personality": ["spiritual", "curious", "deceptive"],
			"traits": {"charisma": 8, "mysticism": 7, "perception": 9},
			"backstory": "Part charlatan, part genuine psychic. Even she isn't sure which is which anymore.",
			"secrets": ["Has genuine visions sometimes", "Former spy for a foreign nation"],
			"relationships": {"elder_thorne": 40, "skeptics": -30, "believers": 60},
			"schedule_type": "mystic",
			"dialogue_style": "mysterious",
			"likes": ["mysteries", "tea_leaves", "crystals"],
			"dislikes": ["skeptics", "bright_lights", "technology"]
		},

		# === UNIVERSITY DISTRICT ===
		"professor_wells": {
			"name": "Dr. James Wells",
			"title": "Professor of Economics",
			"age": 45,
			"gender": "male",
			"occupation": "professor",
			"district": "university",
			"workplace": "veridian_university",
			"home": "suburbs_house_01",
			"personality": ["analytical", "honest", "curious"],
			"traits": {"charisma": 5, "intelligence": 9, "teaching": 8},
			"backstory": "Renowned economist who predicted the last market crash. His research threatens corporate interests.",
			"secrets": ["Has proof of market manipulation by Veridian Corp", "Considering whistleblowing"],
			"relationships": {"elder_thorne": 65, "ceo_harrington": -60, "students": 70},
			"schedule_type": "professor",
			"dialogue_style": "academic",
			"likes": ["data", "truth", "teaching"],
			"dislikes": ["corruption", "willful_ignorance", "corporate_greed"]
		},

		"student_kai": {
			"name": "Kai Nakamura",
			"title": "Graduate Student & Activist",
			"age": 24,
			"gender": "nonbinary",
			"occupation": "student",
			"district": "university",
			"workplace": "veridian_university",
			"home": "university_dorm",
			"personality": ["rebellious", "optimistic", "brave"],
			"traits": {"charisma": 7, "intelligence": 6, "passion": 9},
			"backstory": "Idealistic student organizing protests against corporate influence in the city. Dreams of real change.",
			"secrets": ["Parents are wealthy but estranged", "Has connections to underground activists"],
			"relationships": {"professor_wells": 50, "student_activists": 80, "police": -40},
			"schedule_type": "student",
			"dialogue_style": "passionate",
			"likes": ["justice", "music", "coffee"],
			"dislikes": ["apathy", "inequality", "sellouts"]
		},

		# === MARKET DISTRICT ===
		"merchant_wong": {
			"name": "Liu Wong",
			"title": "Master Trader",
			"age": 62,
			"gender": "male",
			"occupation": "merchant",
			"district": "market",
			"workplace": "wongs_emporium",
			"home": "oldtown_shop",
			"personality": ["pragmatic", "generous", "traditional"],
			"traits": {"charisma": 7, "business": 10, "wisdom": 8},
			"backstory": "Third-generation merchant whose family has traded in Veridian for over a century. Knows everyone and everything about trade.",
			"secrets": ["Runs an underground network helping immigrants", "Has connections across the world"],
			"relationships": {"smuggler_vance": 40, "other_merchants": 70, "immigrants": 90},
			"schedule_type": "merchant",
			"dialogue_style": "wise_merchant",
			"likes": ["fair_deals", "family", "tea_ceremonies"],
			"dislikes": ["cheaters", "monopolies", "waste"]
		},

		"baker_agnes": {
			"name": "Agnes Muller",
			"title": "Owner of Sunrise Bakery",
			"age": 58,
			"gender": "female",
			"occupation": "baker",
			"district": "market",
			"workplace": "sunrise_bakery",
			"home": "suburbs_house_02",
			"personality": ["generous", "traditional", "optimistic"],
			"traits": {"charisma": 6, "cooking": 10, "kindness": 10},
			"backstory": "Beloved baker whose family recipes have fed Veridian for generations. The bakery is a community gathering place.",
			"secrets": ["Hides refugees in her basement", "Her late husband was a resistance fighter"],
			"relationships": {"neighborhood": 90, "merchant_wong": 70, "hungry_poor": 100},
			"schedule_type": "baker",
			"dialogue_style": "motherly",
			"likes": ["baking", "community", "children"],
			"dislikes": ["waste", "cruelty", "processed_food"]
		},

		# === ARTS DISTRICT ===
		"artist_rivera": {
			"name": "Sofia Rivera",
			"title": "Muralist & Activist Artist",
			"age": 32,
			"gender": "female",
			"occupation": "artist",
			"district": "arts",
			"workplace": "rivera_studio",
			"home": "arts_loft",
			"personality": ["creative", "rebellious", "passionate"],
			"traits": {"charisma": 6, "art": 10, "vision": 9},
			"backstory": "Her murals tell the stories of Veridian's forgotten people. The city keeps painting over them; she keeps painting new ones.",
			"secrets": ["Her art contains coded messages for activists", "Wanted for vandalism in three districts"],
			"relationships": {"student_kai": 70, "police": -50, "art_community": 85},
			"schedule_type": "artist",
			"dialogue_style": "artistic",
			"likes": ["expression", "justice", "colors"],
			"dislikes": ["censorship", "conformity", "gray_walls"]
		},

		"musician_jazz": {
			"name": "Marcus \"Jazz\" Johnson",
			"title": "Jazz Legend",
			"age": 67,
			"gender": "male",
			"occupation": "musician",
			"district": "arts",
			"workplace": "blue_note_club",
			"home": "arts_apartment",
			"personality": ["artistic", "optimistic", "generous"],
			"traits": {"charisma": 9, "music": 10, "wisdom": 8},
			"backstory": "Living legend who has played with the greats. His club is a haven for artists and dreamers.",
			"secrets": ["Helped hide dissidents during the old regime", "Knows the underground tunnels"],
			"relationships": {"art_community": 90, "elder_thorne": 60, "young_musicians": 80},
			"schedule_type": "musician",
			"dialogue_style": "cool",
			"likes": ["music", "stories", "good_whiskey"],
			"dislikes": ["silence", "selling_out", "forgetting_history"]
		},

		# === INDUSTRIAL DISTRICT ===
		"union_leader_kowalski": {
			"name": "Anna Kowalski",
			"title": "Union President",
			"age": 44,
			"gender": "female",
			"occupation": "union_leader",
			"district": "industrial",
			"workplace": "union_hall",
			"home": "industrial_apt",
			"personality": ["brave", "honest", "ambitious"],
			"traits": {"charisma": 8, "leadership": 9, "determination": 10},
			"backstory": "Rose from factory floor to union president. Fighting for workers' rights against Veridian Corp.",
			"secrets": ["Has evidence of safety violations", "Received death threats"],
			"relationships": {"workers": 90, "ceo_harrington": -90, "journalist_chen": 60},
			"schedule_type": "labor",
			"dialogue_style": "passionate",
			"likes": ["workers_rights", "solidarity", "her_family"],
			"dislikes": ["exploitation", "scabs", "corporate_greed"]
		},

		"foreman_pete": {
			"name": "Pete Ironside",
			"title": "Factory Foreman",
			"age": 51,
			"gender": "male",
			"occupation": "foreman",
			"district": "industrial",
			"workplace": "ironworks_factory",
			"home": "industrial_housing",
			"personality": ["pragmatic", "honest", "traditional"],
			"traits": {"charisma": 4, "strength": 7, "technical": 8},
			"backstory": "Been at the factory 30 years. Caught between loyalty to workers and orders from above.",
			"secrets": ["Witnessed the covered-up accident", "Considering going to the union"],
			"relationships": {"workers": 60, "management": 30, "union_leader": 40},
			"schedule_type": "factory",
			"dialogue_style": "working_class",
			"likes": ["honest_work", "safety", "his_crew"],
			"dislikes": ["shortcuts", "management_lies", "paperwork"]
		},

		# === SLUMS ===
		"street_kid_sam": {
			"name": "Sam (No Last Name)",
			"title": "Street Survivor",
			"age": 16,
			"gender": "male",
			"occupation": "street_kid",
			"district": "slums",
			"workplace": "the_streets",
			"home": "abandoned_building",
			"personality": ["brave", "loyal", "skeptical"],
			"traits": {"charisma": 5, "stealth": 7, "street_smarts": 9},
			"backstory": "Orphaned young, raised by the streets. Leads a small group of homeless kids. Fiercely protective.",
			"secrets": ["Knows secret passages throughout the city", "Witnessed a murder by a powerful figure"],
			"relationships": {"street_kids": 100, "baker_agnes": 70, "police": -60},
			"schedule_type": "street",
			"dialogue_style": "street_smart",
			"likes": ["loyalty", "freedom", "food"],
			"dislikes": ["authority", "pity", "promises"]
		},

		"doctor_free": {
			"name": "Dr. Amara Okafor",
			"title": "Street Doctor",
			"age": 39,
			"gender": "female",
			"occupation": "doctor",
			"district": "slums",
			"workplace": "free_clinic",
			"home": "clinic_back_room",
			"personality": ["generous", "brave", "honest"],
			"traits": {"charisma": 6, "medicine": 9, "compassion": 10},
			"backstory": "Left a prestigious hospital to serve those who can't afford care. Runs a free clinic in the slums.",
			"secrets": ["Sometimes obtains medicine through unofficial channels", "Treating a wanted fugitive"],
			"relationships": {"poor_community": 95, "smuggler_vance": 50, "hospital_admin": -40},
			"schedule_type": "doctor",
			"dialogue_style": "caring",
			"likes": ["helping_others", "medicine", "justice"],
			"dislikes": ["inequality", "bureaucracy", "turning_away_patients"]
		},

		# === HILLSIDE (WEALTHY) ===
		"heiress_harrington": {
			"name": "Victoria Harrington",
			"title": "Socialite & Secret Rebel",
			"age": 28,
			"gender": "female",
			"occupation": "socialite",
			"district": "hillside",
			"workplace": "charity_galas",
			"home": "hillside_mansion",
			"personality": ["rebellious", "generous", "romantic"],
			"traits": {"charisma": 8, "wealth": 10, "secret_conscience": 8},
			"backstory": "Daughter of the CEO, but secretly funds causes her father opposes. Living a double life.",
			"secrets": ["Anonymously funds the union", "Romantic relationship with an activist"],
			"relationships": {"ceo_harrington": 30, "student_kai": 80, "high_society": 50},
			"schedule_type": "socialite",
			"dialogue_style": "refined",
			"likes": ["art", "justice", "secret_rebellion"],
			"dislikes": ["her_family_legacy", "fake_people", "her_privilege"]
		},

		# === POLICE / AUTHORITY ===
		"detective_santos": {
			"name": "Detective Maria Santos",
			"title": "Homicide Detective",
			"age": 42,
			"gender": "female",
			"occupation": "detective",
			"district": "downtown",
			"workplace": "police_hq",
			"home": "suburbs_house_01",
			"personality": ["honest", "brave", "analytical"],
			"traits": {"charisma": 5, "intelligence": 8, "justice": 9},
			"backstory": "One of the few honest cops in a corrupt department. Struggles between duty and justice.",
			"secrets": ["Building a case against corrupt officials", "Her partner is on the take"],
			"relationships": {"honest_cops": 70, "criminals": -50, "journalist_chen": 55},
			"schedule_type": "detective",
			"dialogue_style": "direct",
			"likes": ["justice", "truth", "her_daughter"],
			"dislikes": ["corruption", "politics", "paperwork"]
		}
	}

	# Initialize relationships for player
	for npc_id in npc_templates:
		npc_relationships[npc_id] = {
			"level": 0,
			"interactions": 0,
			"gifts_given": [],
			"quests_completed": [],
			"last_interaction": "",
			"romance": false,
			"romance_level": 0
		}

		npc_memories[npc_id] = []

func _initialize_schedules() -> void:
	# Schedule templates define where NPCs are at different times
	npc_schedules = {
		"executive": {
			"weekday": {
				"0-6": "home_sleeping",
				"6-7": "home_morning_routine",
				"7-8": "commuting",
				"8-12": "workplace_office",
				"12-13": "lunch_upscale",
				"13-18": "workplace_office",
				"18-19": "commuting",
				"19-21": "dinner_upscale",
				"21-24": "home_evening"
			},
			"weekend": {
				"0-9": "home_sleeping",
				"9-12": "home_morning",
				"12-14": "brunch_upscale",
				"14-18": "golf_club",
				"18-22": "social_event",
				"22-24": "home_evening"
			}
		},
		"worker": {
			"weekday": {
				"0-5": "home_sleeping",
				"5-6": "home_morning_routine",
				"6-7": "commuting",
				"7-12": "workplace",
				"12-13": "lunch_break",
				"13-17": "workplace",
				"17-18": "commuting",
				"18-20": "home_dinner",
				"20-22": "local_bar",
				"22-24": "home_sleeping"
			},
			"weekend": {
				"0-8": "home_sleeping",
				"8-10": "home_morning",
				"10-14": "errands",
				"14-18": "home_relaxing",
				"18-23": "local_bar",
				"23-24": "home_sleeping"
			}
		},
		"student": {
			"weekday": {
				"0-7": "home_sleeping",
				"7-8": "commuting",
				"8-12": "university_classes",
				"12-13": "cafeteria",
				"13-16": "university_classes",
				"16-18": "library",
				"18-19": "commuting",
				"19-21": "home_studying",
				"21-24": "home_socializing"
			},
			"weekend": {
				"0-10": "home_sleeping",
				"10-12": "brunch_casual",
				"12-16": "studying_coffee_shop",
				"16-20": "socializing",
				"20-24": "party"
			}
		},
		"merchant": {
			"weekday": {
				"0-5": "home_sleeping",
				"5-6": "home_morning_routine",
				"6-7": "commuting",
				"7-8": "shop_setup",
				"8-18": "shop_working",
				"18-19": "shop_closing",
				"19-20": "commuting",
				"20-22": "home_dinner",
				"22-24": "home_sleeping"
			},
			"weekend": {
				"0-6": "home_sleeping",
				"6-7": "home_morning_routine",
				"7-14": "shop_working",
				"14-15": "shop_closing",
				"15-18": "home_relaxing",
				"18-22": "family_time",
				"22-24": "home_sleeping"
			}
		},
		"criminal": {
			"weekday": {
				"0-4": "criminal_activity",
				"4-12": "hideout_sleeping",
				"12-14": "hideout_planning",
				"14-18": "scouting",
				"18-20": "dinner_low_profile",
				"20-24": "criminal_activity"
			},
			"weekend": {
				"0-4": "criminal_activity",
				"4-14": "hideout_sleeping",
				"14-20": "leisure_underground",
				"20-24": "criminal_activity"
			}
		},
		"artist": {
			"weekday": {
				"0-2": "creating_art",
				"2-10": "home_sleeping",
				"10-12": "coffee_shop",
				"12-18": "studio_working",
				"18-20": "gallery_networking",
				"20-24": "creating_art"
			},
			"weekend": {
				"0-3": "art_show",
				"3-11": "home_sleeping",
				"11-13": "brunch_artistic",
				"13-18": "street_art",
				"18-24": "art_show"
			}
		}
	}

func _on_hour_changed(hour: int) -> void:
	_update_npc_locations(hour)
	_update_npc_moods()

func _on_day_changed(_day: int, day_name: String) -> void:
	_reset_daily_interactions()

func _update_npc_locations(_hour: int) -> void:
	for npc_id in active_npcs:
		var npc = active_npcs[npc_id]
		if npc and is_instance_valid(npc):
			npc.update_schedule()

func _update_npc_moods() -> void:
	for npc_id in active_npcs:
		var npc = active_npcs[npc_id]
		if npc and is_instance_valid(npc):
			npc.update_mood()

func _reset_daily_interactions() -> void:
	for npc_id in npc_templates:
		if npc_memories.has(npc_id):
			# NPCs forget minor interactions after a while
			var memories = npc_memories[npc_id]
			var filtered = memories.filter(func(m): return m.get("important", false))
			npc_memories[npc_id] = filtered

func get_npc_template(npc_id: String) -> Dictionary:
	return npc_templates.get(npc_id, {})

func get_relationship_level(npc_id: String) -> int:
	if npc_relationships.has(npc_id):
		return npc_relationships[npc_id]["level"]
	return 0

func get_relationship_name(npc_id: String) -> String:
	var level = get_relationship_level(npc_id)
	var closest_threshold = 0
	var result = "Stranger"

	for threshold in RELATIONSHIP_LEVELS:
		if level >= threshold and threshold >= closest_threshold:
			closest_threshold = threshold
			result = RELATIONSHIP_LEVELS[threshold]

	return result

func modify_relationship(npc_id: String, amount: int, reason: String = "") -> void:
	if not npc_relationships.has(npc_id):
		return

	var old_level = npc_relationships[npc_id]["level"]
	npc_relationships[npc_id]["level"] = clampi(old_level + amount, -100, 100)
	npc_relationships[npc_id]["interactions"] += 1

	if reason != "":
		add_memory(npc_id, reason, amount > 0)

	if old_level != npc_relationships[npc_id]["level"]:
		EventBus.npc_relationship_changed.emit(npc_id, old_level, npc_relationships[npc_id]["level"])

func add_memory(npc_id: String, memory: String, positive: bool, important: bool = false) -> void:
	if not npc_memories.has(npc_id):
		npc_memories[npc_id] = []

	npc_memories[npc_id].append({
		"text": memory,
		"positive": positive,
		"important": important,
		"day": TimeManager.current_day,
		"month": TimeManager.current_month,
		"year": TimeManager.current_year
	})

func give_gift(npc_id: String, item_id: String) -> Dictionary:
	if not npc_templates.has(npc_id):
		return {"success": false, "reaction": "unknown_npc"}

	var npc = npc_templates[npc_id]
	var reaction = "neutral"
	var relationship_change = 0

	if item_id in npc.get("likes", []):
		reaction = "loved"
		relationship_change = 15
	elif item_id in npc.get("dislikes", []):
		reaction = "hated"
		relationship_change = -10
	else:
		reaction = "neutral"
		relationship_change = 5

	modify_relationship(npc_id, relationship_change, "Received gift: " + item_id)
	npc_relationships[npc_id]["gifts_given"].append(item_id)

	EventBus.npc_gift_given.emit(npc_id, item_id, reaction)

	return {"success": true, "reaction": reaction, "relationship_change": relationship_change}

func start_romance(npc_id: String) -> bool:
	if not npc_relationships.has(npc_id):
		return false

	if npc_relationships[npc_id]["level"] < 75:
		return false  # Need to be close friends first

	npc_relationships[npc_id]["romance"] = true
	npc_relationships[npc_id]["romance_level"] = 1
	add_memory(npc_id, "Started romantic relationship", true, true)
	return true

func get_npcs_in_location(location_id: String) -> Array[String]:
	var result: Array[String] = []
	for npc_id in active_npcs:
		var npc = active_npcs[npc_id]
		if npc and is_instance_valid(npc) and npc.current_location == location_id:
			result.append(npc_id)
	return result

func get_npcs_in_district(district_id: String) -> Array[String]:
	var result: Array[String] = []
	for npc_id in npc_templates:
		if npc_templates[npc_id].get("district", "") == district_id:
			result.append(npc_id)
	return result

func register_active_npc(npc_id: String, npc_node: Node2D) -> void:
	active_npcs[npc_id] = npc_node
	EventBus.npc_spawned.emit(npc_id)

func unregister_npc(npc_id: String) -> void:
	if active_npcs.has(npc_id):
		active_npcs.erase(npc_id)
		EventBus.npc_despawned.emit(npc_id)

func get_save_data() -> Dictionary:
	return {
		"relationships": npc_relationships,
		"memories": npc_memories
	}

func load_save_data(data: Dictionary) -> void:
	npc_relationships = data.get("relationships", npc_relationships)
	npc_memories = data.get("memories", npc_memories)
