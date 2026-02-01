extends Node
## Lore Manager - Handles all world-building, history, and cultural elements

# Discovered lore entries
var discovered_lore: Array[String] = []
var discovered_locations: Array[String] = []
var discovered_factions: Array[String] = []

# The complete lore database
var lore_entries: Dictionary = {}
var historical_events: Array[Dictionary] = []
var factions: Dictionary = {}
var religions: Dictionary = {}
var traditions: Dictionary = {}
var legends: Dictionary = {}

func initialize_lore() -> void:
	_create_history()
	_create_factions()
	_create_religions()
	_create_traditions()
	_create_legends()
	_create_lore_entries()

func _create_history() -> void:
	historical_events = [
		{
			"year": 0,
			"name": "The Founding",
			"description": "Veridian City was founded by Captain Elena Veridian and her crew of explorers who discovered the natural harbor."
		},
		{
			"year": 47,
			"name": "The First Treaty",
			"description": "The native Tidekeepers and settlers signed the Treaty of Three Waters, establishing shared governance of the harbor."
		},
		{
			"year": 156,
			"name": "The Green Gold Rush",
			"description": "Discovery of Verdantium deposits in the nearby hills sparked massive immigration and rapid city growth."
		},
		{
			"year": 234,
			"name": "The Guild Wars",
			"description": "Merchant guilds fought for control of trade routes. The conflict ended with the creation of the Council of Trades."
		},
		{
			"year": 312,
			"name": "The Great Fire",
			"description": "A catastrophic fire destroyed much of Old Town. The city was rebuilt with wider streets and stone buildings."
		},
		{
			"year": 445,
			"name": "The Tidekeeper Exile",
			"description": "The indigenous Tidekeepers were forced from the city center to the outskirts. A dark chapter in the city's history."
		},
		{
			"year": 567,
			"name": "The Industrial Revolution",
			"description": "Steam power transformed Veridian. Factories rose in the north, and the city's population exploded."
		},
		{
			"year": 623,
			"name": "The Workers' Uprising",
			"description": "Factory workers demanded better conditions. After violent clashes, the first labor laws were enacted."
		},
		{
			"year": 789,
			"name": "The Cultural Renaissance",
			"description": "Arts and sciences flourished. The university was founded, and the Arts District was established."
		},
		{
			"year": 891,
			"name": "The Corporate Consolidation",
			"description": "Veridian Corporation absorbed most major businesses. The Harrington family rose to prominence."
		},
		{
			"year": 1023,
			"name": "The Reform Era",
			"description": "Democratic reforms limited corporate power. The current city charter was established."
		},
		{
			"year": 1156,
			"name": "The Technological Age",
			"description": "Nexus Technologies brought the city into the modern era. The Digital District was planned."
		},
		{
			"year": 1247,
			"name": "Present Day",
			"description": "Veridian City struggles between its industrial past and uncertain future. Tensions simmer beneath the surface."
		}
	]

func _create_factions() -> void:
	factions = {
		"veridian_corp": {
			"name": "Veridian Corporation",
			"type": "corporation",
			"power": 9,
			"description": "The megacorporation that controls most of the city's economy. Led by CEO Victor Harrington.",
			"goals": ["Maintain economic control", "Expand influence", "Suppress unions"],
			"allies": ["city_government", "silver_lining_bank"],
			"enemies": ["workers_union", "truth_seekers"],
			"reputation_effects": {
				"positive": ["Access to corporate jobs", "Discounts at corp stores"],
				"negative": ["Union distrust", "Targeted by activists"]
			}
		},
		"workers_union": {
			"name": "United Workers Alliance",
			"type": "labor_union",
			"power": 6,
			"description": "Coalition of workers fighting for fair wages and safe conditions. Led by Anna Kowalski.",
			"goals": ["Workers' rights", "Fair wages", "Safe conditions"],
			"allies": ["truth_seekers", "free_clinic"],
			"enemies": ["veridian_corp"],
			"reputation_effects": {
				"positive": ["Worker solidarity", "Access to union benefits"],
				"negative": ["Corporate blacklisting"]
			}
		},
		"city_government": {
			"name": "City Council",
			"type": "government",
			"power": 7,
			"description": "The official governing body, currently under Mayor Blackwood. Rumored to be corporate-influenced.",
			"goals": ["Maintain order", "Economic growth", "Re-election"],
			"allies": ["veridian_corp", "police"],
			"enemies": ["underground"],
			"reputation_effects": {
				"positive": ["Government connections", "Easier permits"],
				"negative": ["Underground suspicion"]
			}
		},
		"truth_seekers": {
			"name": "The Truth Seekers",
			"type": "activist_group",
			"power": 3,
			"description": "Underground network of journalists, activists, and whistleblowers exposing corruption.",
			"goals": ["Expose corruption", "Inform the public", "Protect sources"],
			"allies": ["workers_union", "student_movement"],
			"enemies": ["veridian_corp", "city_government"],
			"reputation_effects": {
				"positive": ["Access to secret information", "Safe houses"],
				"negative": ["Government surveillance"]
			}
		},
		"merchants_guild": {
			"name": "Merchants' Guild",
			"type": "trade_association",
			"power": 5,
			"description": "Association of independent merchants and shop owners. Provides mutual support against corporate competition.",
			"goals": ["Protect small businesses", "Fair competition", "Community trade"],
			"allies": ["crafters_circle"],
			"enemies": ["veridian_corp"],
			"reputation_effects": {
				"positive": ["Better prices", "Trade secrets"],
				"negative": ["Corporate store hostility"]
			}
		},
		"tidekeepers": {
			"name": "The Tidekeepers",
			"type": "indigenous_group",
			"power": 2,
			"description": "Descendants of the original inhabitants. Keepers of old ways and forgotten knowledge.",
			"goals": ["Preserve traditions", "Reclaim sacred sites", "Cultural recognition"],
			"allies": ["elder_council"],
			"enemies": ["developers"],
			"reputation_effects": {
				"positive": ["Ancient knowledge", "Spiritual insights"],
				"negative": ["Viewed as outsider by some"]
			}
		},
		"underground": {
			"name": "The Underground",
			"type": "criminal_network",
			"power": 4,
			"description": "Loose network of smugglers, black market dealers, and those living outside the law.",
			"goals": ["Profit", "Avoid authorities", "Protect their own"],
			"allies": ["none_official"],
			"enemies": ["police"],
			"reputation_effects": {
				"positive": ["Black market access", "Safe passage"],
				"negative": ["Police attention"]
			}
		},
		"student_movement": {
			"name": "Veridian Student Alliance",
			"type": "activist_group",
			"power": 2,
			"description": "University students organizing for social change. Idealistic but growing in influence.",
			"goals": ["Social justice", "Educational reform", "Environmental protection"],
			"allies": ["truth_seekers", "workers_union"],
			"enemies": ["status_quo"],
			"reputation_effects": {
				"positive": ["Youth connections", "Protest support"],
				"negative": ["Seen as radical by conservatives"]
			}
		},
		"old_families": {
			"name": "The Founding Families",
			"type": "aristocracy",
			"power": 6,
			"description": "Descendants of the original settlers. Old money, old secrets, old grudges.",
			"goals": ["Maintain status", "Preserve legacy", "Control from shadows"],
			"allies": ["varies"],
			"enemies": ["new_money"],
			"reputation_effects": {
				"positive": ["High society access", "Historical secrets"],
				"negative": ["Viewed as elitist"]
			}
		},
		"arts_collective": {
			"name": "The Veridian Arts Collective",
			"type": "cultural_group",
			"power": 2,
			"description": "Artists, musicians, and performers dedicated to free expression and cultural preservation.",
			"goals": ["Artistic freedom", "Cultural events", "Community spaces"],
			"allies": ["student_movement", "merchants_guild"],
			"enemies": ["censors"],
			"reputation_effects": {
				"positive": ["Gallery access", "Performance opportunities"],
				"negative": ["Viewed as bohemian"]
			}
		}
	}

func _create_religions() -> void:
	religions = {
		"church_of_the_tides": {
			"name": "Church of the Eternal Tides",
			"type": "major_religion",
			"followers_percent": 45,
			"description": "The dominant faith, blending maritime traditions with spiritual beliefs. Worships the eternal cycle of tides.",
			"beliefs": [
				"Life flows like the tide - ebbing and flowing",
				"The sea gives and the sea takes",
				"Honor the deep and fear the storm"
			],
			"practices": [
				"Tide watching ceremonies at dawn",
				"Offerings to the harbor on holy days",
				"Water blessing for newborns"
			],
			"holidays": ["Tideturning (Spring)", "Deepwatch (Winter)", "Saltmass (Summer)"],
			"sacred_sites": ["The Old Lighthouse", "Harbor Temple", "Tidekeepers' Cove"]
		},
		"forge_faith": {
			"name": "The Forge Faith",
			"type": "industrial_religion",
			"followers_percent": 25,
			"description": "Born from the Industrial Revolution. Celebrates human industry, creation, and progress.",
			"beliefs": [
				"Through work, we forge our souls",
				"Creation is divine",
				"The machine is humanity's greatest achievement"
			],
			"practices": [
				"Blessing of new factories and machines",
				"Labor hymns sung during work",
				"Apprenticeship rituals"
			],
			"holidays": ["Founders' Day", "Harvest of Iron (Autumn)", "First Light (when factories reopen)"],
			"sacred_sites": ["The Original Forge", "Steam Cathedral", "Industrial Memorial"]
		},
		"old_ways": {
			"name": "The Old Ways",
			"type": "indigenous_spirituality",
			"followers_percent": 5,
			"description": "The original faith of the Tidekeepers. Nature-based spirituality focused on harmony with the land and sea.",
			"beliefs": [
				"All things are connected",
				"The land remembers",
				"Spirits dwell in all living things"
			],
			"practices": [
				"Seasonal ceremonies",
				"Spirit communication",
				"Herbal healing rituals"
			],
			"holidays": ["Solstices", "Equinoxes", "Ghost Moon (Darkember)"],
			"sacred_sites": ["The Sacred Grove (now city park)", "Standing Stones (Hillside)", "Hidden Caves"]
		},
		"rationalist_society": {
			"name": "The Rationalist Society",
			"type": "secular_philosophy",
			"followers_percent": 15,
			"description": "Not a religion per se, but a philosophical movement valuing reason, science, and evidence.",
			"beliefs": [
				"Truth is found through evidence",
				"Superstition is the enemy of progress",
				"Human potential is unlimited"
			],
			"practices": [
				"Scientific lectures",
				"Debate societies",
				"Educational outreach"
			],
			"holidays": ["Reason Day", "Science Week"],
			"sacred_sites": ["The University", "The Great Library", "Inventors' Hall"]
		}
	}

func _create_traditions() -> void:
	traditions = {
		"founding_day": {
			"name": "Founding Day",
			"month": 6,
			"day": 15,
			"description": "Celebrates the founding of Veridian City. Parades, speeches, and harbor celebrations.",
			"activities": ["Parade", "Fireworks", "Harbor Festival", "Historical Reenactments"],
			"special_foods": ["Founder's Feast", "Seafood Banquet", "Green Gold Cake"]
		},
		"night_of_lights": {
			"name": "Night of Lights",
			"month": 12,
			"day": 21,
			"description": "The winter solstice celebration. The entire city is illuminated with lanterns.",
			"activities": ["Lantern floating", "Gift giving", "Family gatherings", "Concert in the square"],
			"special_foods": ["Spiced wine", "Honey cakes", "Winter stew"]
		},
		"market_festival": {
			"name": "Grand Market Festival",
			"month": 9,
			"day": 1,
			"description": "Week-long celebration of trade and commerce. Merchants from far lands visit.",
			"activities": ["Trading", "Auctions", "Street performances", "Exotic goods sale"],
			"special_foods": ["International cuisines", "Festival treats"]
		},
		"remembrance_tide": {
			"name": "Remembrance Tide",
			"month": 11,
			"day": 11,
			"description": "A solemn day honoring those lost to the sea and in the city's conflicts.",
			"activities": ["Harbor ceremony", "Bell tolling", "Wreath laying", "Silent procession"],
			"special_foods": ["Simple fare", "Salt bread", "Memorial wine"]
		},
		"spring_awakening": {
			"name": "Spring Awakening Festival",
			"month": 4,
			"day": 1,
			"description": "Celebration of spring's arrival. Flowers, music, and new beginnings.",
			"activities": ["Flower parade", "Music festival", "Spring cleaning", "Matchmaking dance"],
			"special_foods": ["Fresh produce", "Flower teas", "Spring lamb"]
		},
		"workers_day": {
			"name": "Workers' Memorial Day",
			"month": 5,
			"day": 1,
			"description": "Honors the workers who built the city. Contested between labor and corporate interests.",
			"activities": ["Union marches", "Factory tours", "Labor speeches", "Corporate celebrations"],
			"special_foods": ["Workers' lunch", "Factory canteen specials"]
		},
		"arts_week": {
			"name": "Veridian Arts Week",
			"month": 8,
			"day": 15,
			"description": "A week celebrating the city's artistic heritage. Galleries open free, street art everywhere.",
			"activities": ["Gallery openings", "Street performances", "Art competitions", "Music concerts"],
			"special_foods": ["Artists' cafe specials", "Creative cocktails"]
		},
		"ghost_moon": {
			"name": "Ghost Moon",
			"month": 12,
			"day": 1,
			"description": "An old Tidekeeper tradition. The veil between worlds is thin. Some celebrate, others hide.",
			"activities": ["Ghost stories", "Costume wearing", "Séances", "Leaving offerings for spirits"],
			"special_foods": ["Soul cakes", "Bone broth", "Black bread"]
		}
	}

func _create_legends() -> void:
	legends = {
		"founders_treasure": {
			"name": "Captain Veridian's Lost Treasure",
			"type": "treasure_legend",
			"description": "They say Captain Elena Veridian hid a vast treasure somewhere in the city before her death. Many have searched; none have found it.",
			"clues": ["The lighthouse keeper knows", "Follow the tide at dawn", "The old map in the archives"],
			"truth": "The treasure is real - hidden in the forgotten tunnels beneath Old Town."
		},
		"tidekeeper_curse": {
			"name": "The Tidekeeper's Curse",
			"type": "supernatural_legend",
			"description": "When the Tidekeepers were exiled, their elder placed a curse on the city: 'The waters will remember.'",
			"clues": ["Unexplained flooding in certain areas", "Whispers in the harbor at night"],
			"truth": "The curse is metaphorical - but the Tidekeepers did sabotage the old drainage system."
		},
		"underground_city": {
			"name": "The City Below",
			"type": "mystery_legend",
			"description": "Rumors persist of a vast underground city beneath Veridian - home to outcasts, criminals, and secrets.",
			"clues": ["Homeless people disappear into walls", "Sounds from beneath the streets"],
			"truth": "The tunnels are real - an extensive network of old mines, sewers, and secret passages."
		},
		"green_gold_monster": {
			"name": "The Verdantium Beast",
			"type": "monster_legend",
			"description": "Miners spoke of a creature in the Verdantium mines - a beast that guards the richest deposits.",
			"clues": ["Miners who went too deep never returned", "Strange sounds in the old mines"],
			"truth": "There's something in those mines - perhaps a natural gas phenomenon, perhaps something else."
		},
		"ghost_ship": {
			"name": "The Eternal Return",
			"type": "supernatural_legend",
			"description": "On foggy nights, sailors claim to see Captain Veridian's original ship sailing into the harbor.",
			"clues": ["Fog rolls in before sightings", "Those who see it have good fortune... or terrible"],
			"truth": "Unknown - the sightings are consistent enough to be troubling."
		},
		"secret_society": {
			"name": "The Founders' Circle",
			"type": "conspiracy_legend",
			"description": "A secret society of the original founding families, said to truly control the city.",
			"clues": ["Strange symbols on old buildings", "Powerful people meeting in secret"],
			"truth": "The society exists - though their power is waning in the modern age."
		}
	}

func _create_lore_entries() -> void:
	lore_entries = {
		# City Districts
		"district_downtown": {
			"title": "Downtown District",
			"category": "locations",
			"text": "The beating heart of Veridian City. Glass towers house corporations while street-level shops cater to workers. The contrast between gleaming corporate headquarters and cramped apartments tells the story of the city's inequality."
		},
		"district_harbor": {
			"title": "Harbor District",
			"category": "locations",
			"text": "Where Veridian was born. The old harbor still functions, though it shares space with modern container shipping. Fishermen, sailors, and dockers give the area its rough but honest character. The Rusty Anchor tavern has served sailors for three centuries."
		},
		"district_old_town": {
			"title": "Old Town",
			"category": "locations",
			"text": "The historic heart, rebuilt after the Great Fire. Cobblestone streets, old stone buildings, and the original archives. Here the Tidekeepers once lived alongside settlers. Now it's a mix of history and poverty."
		},
		"district_university": {
			"title": "University District",
			"category": "locations",
			"text": "Home to Veridian University, founded during the Cultural Renaissance. Coffee shops, bookstores, and student housing surround the ivy-covered campus. Ideas flow as freely as the cheap beer."
		},
		"district_industrial": {
			"title": "Industrial District",
			"category": "locations",
			"text": "The factories that made Veridian wealthy. Smokestacks and warehouses dominate the skyline. Working-class housing crowds against factory walls. The air tastes of metal and ambition."
		},
		"district_market": {
			"title": "Market District",
			"category": "locations",
			"text": "The Grand Market has operated continuously for over a thousand years. Merchants from across the world trade goods while local vendors sell produce. The sounds, smells, and colors overwhelm newcomers."
		},
		"district_arts": {
			"title": "Arts District",
			"category": "locations",
			"text": "Converted warehouses now house galleries and studios. Musicians play on corners, murals cover every surface, and creativity is the only currency that matters. Gentrification threatens what artists built."
		},
		"district_hillside": {
			"title": "Hillside",
			"category": "locations",
			"text": "Where the wealthy live, looking down on the city they own. Mansions and estates hide behind walls and gates. Old money and new money pretend to coexist while competing for status."
		},
		"district_slums": {
			"title": "The Narrows",
			"category": "locations",
			"text": "What the city doesn't want to see. Poverty, desperation, but also community and resilience. Those who live here look out for each other because no one else will. The Free Clinic is often their only medical care."
		},

		# Important Items
		"item_verdantium": {
			"title": "Verdantium",
			"category": "items",
			"text": "The 'Green Gold' that funded Veridian's growth. This rare mineral has unusual properties - slightly luminescent, incredibly durable, and valuable beyond measure. The mines are nearly exhausted now."
		},
		"item_founders_compass": {
			"title": "The Founder's Compass",
			"category": "items",
			"text": "Captain Veridian's legendary compass. Said to always point toward what the holder truly seeks. Its location is unknown - possibly lost, possibly hidden."
		},

		# Cultural Elements
		"culture_food": {
			"title": "Veridian Cuisine",
			"category": "culture",
			"text": "A blend of maritime tradition and immigrant influence. Seafood dominates, but each district has its specialties. Agnes's bakery in the Market District is legendary, while the Harbor serves the freshest fish."
		},
		"culture_music": {
			"title": "Veridian Music",
			"category": "culture",
			"text": "From sea shanties to factory songs to modern jazz, music runs through the city's veins. The Blue Note Club in the Arts District is sacred ground for musicians."
		},
		"culture_language": {
			"title": "Veridian Slang",
			"category": "culture",
			"text": "Locals speak with distinctive phrases: 'Tide's turning' means change is coming. 'Deep water' means trouble. 'Harbor honest' means straightforward. Outsiders are called 'dry-foots.'"
		}
	}

func discover_lore(lore_id: String) -> bool:
	if lore_id in discovered_lore:
		return false

	discovered_lore.append(lore_id)
	EventBus.lore_discovered.emit(lore_id)
	return true

func is_lore_discovered(lore_id: String) -> bool:
	return lore_id in discovered_lore

func get_lore_entry(lore_id: String) -> Dictionary:
	return lore_entries.get(lore_id, {})

func get_discovered_lore() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for lore_id in discovered_lore:
		if lore_entries.has(lore_id):
			var entry = lore_entries[lore_id].duplicate()
			entry["id"] = lore_id
			result.append(entry)
	return result

func get_faction(faction_id: String) -> Dictionary:
	return factions.get(faction_id, {})

func get_all_factions() -> Dictionary:
	return factions

func get_religion(religion_id: String) -> Dictionary:
	return religions.get(religion_id, {})

func get_tradition(tradition_id: String) -> Dictionary:
	return traditions.get(tradition_id, {})

func get_legend(legend_id: String) -> Dictionary:
	return legends.get(legend_id, {})

func get_historical_events() -> Array[Dictionary]:
	return historical_events

func get_current_festivals() -> Array[Dictionary]:
	var current_month = TimeManager.current_month
	var current_day = TimeManager.current_day
	var active: Array[Dictionary] = []

	for tradition_id in traditions:
		var tradition = traditions[tradition_id]
		if tradition["month"] == current_month:
			# Festival lasts 3 days around the main day
			if abs(tradition["day"] - current_day) <= 1:
				active.append(tradition)

	return active

func get_save_data() -> Dictionary:
	return {
		"discovered_lore": discovered_lore,
		"discovered_locations": discovered_locations,
		"discovered_factions": discovered_factions
	}

func load_save_data(data: Dictionary) -> void:
	discovered_lore = data.get("discovered_lore", [])
	discovered_locations = data.get("discovered_locations", [])
	discovered_factions = data.get("discovered_factions", [])
