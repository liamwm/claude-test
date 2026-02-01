extends Node
## Economy Manager - Handles all economic systems in Veridian City

# Economic Constants
const BASE_WAGE_PER_HOUR: float = 15.0
const INFLATION_RATE: float = 0.001  # Per month
const TAX_RATE: float = 0.15
const RENT_DUE_DAY: int = 1

# Market Data
var item_base_prices: Dictionary = {}
var current_prices: Dictionary = {}
var price_history: Dictionary = {}  # item_id -> Array of past prices
var supply_levels: Dictionary = {}
var demand_levels: Dictionary = {}

# Stock Market
var companies: Dictionary = {}
var stock_prices: Dictionary = {}
var stock_history: Dictionary = {}

# Property Market
var properties: Dictionary = {}
var rent_prices: Dictionary = {}

# Economic Indicators
var inflation_index: float = 1.0
var unemployment_rate: float = 0.05
var average_income: float = 2500.0  # Monthly
var gdp: float = 1000000.0
var economic_health: float = 0.75  # 0-1 scale

# District Economic Data
var district_prosperity: Dictionary = {}
var district_crime_rates: Dictionary = {}

# Job Market
var available_jobs: Array[Dictionary] = []
var job_categories: Dictionary = {
	"service": {"base_wage": 12.0, "skill_req": "charisma"},
	"retail": {"base_wage": 14.0, "skill_req": "charisma"},
	"food": {"base_wage": 13.0, "skill_req": "cooking"},
	"technical": {"base_wage": 25.0, "skill_req": "technical"},
	"medical": {"base_wage": 40.0, "skill_req": "medicine"},
	"legal": {"base_wage": 45.0, "skill_req": "law"},
	"creative": {"base_wage": 18.0, "skill_req": "creativity"},
	"labor": {"base_wage": 16.0, "skill_req": "strength"},
	"business": {"base_wage": 30.0, "skill_req": "business"},
	"government": {"base_wage": 28.0, "skill_req": "intelligence"},
	"criminal": {"base_wage": 20.0, "skill_req": "stealth"}  # Underground economy
}

func _ready() -> void:
	EventBus.day_changed.connect(_on_day_changed)
	EventBus.month_changed.connect(_on_month_changed)
	EventBus.hour_changed.connect(_on_hour_changed)

func initialize_economy() -> void:
	_initialize_items()
	_initialize_companies()
	_initialize_properties()
	_initialize_jobs()
	_initialize_districts()

func _initialize_items() -> void:
	# Food items
	item_base_prices = {
		# Basic Foods
		"bread": 3.0,
		"milk": 2.5,
		"eggs": 4.0,
		"cheese": 6.0,
		"meat": 12.0,
		"fish": 10.0,
		"vegetables": 5.0,
		"fruit": 4.0,
		"coffee": 8.0,
		"tea": 6.0,

		# Prepared Foods
		"sandwich": 8.0,
		"salad": 10.0,
		"soup": 7.0,
		"pizza": 15.0,
		"sushi": 25.0,
		"fine_dining_meal": 75.0,

		# Beverages
		"water_bottle": 1.5,
		"soda": 2.0,
		"beer": 5.0,
		"wine": 20.0,
		"spirits": 35.0,

		# Household Items
		"soap": 3.0,
		"cleaning_supplies": 8.0,
		"toilet_paper": 5.0,
		"light_bulb": 4.0,
		"batteries": 6.0,

		# Clothing
		"basic_shirt": 25.0,
		"basic_pants": 35.0,
		"dress": 60.0,
		"suit": 200.0,
		"shoes": 80.0,
		"winter_coat": 150.0,

		# Electronics
		"phone": 800.0,
		"laptop": 1200.0,
		"tablet": 500.0,
		"television": 600.0,
		"gaming_console": 450.0,

		# Tools & Equipment
		"basic_tools": 50.0,
		"garden_tools": 75.0,
		"cooking_equipment": 100.0,
		"art_supplies": 40.0,
		"music_instrument": 300.0,

		# Luxury Items
		"jewelry": 500.0,
		"watch": 250.0,
		"perfume": 80.0,
		"artwork": 1000.0,
		"antique": 2000.0,

		# Services (per session/visit)
		"haircut": 30.0,
		"spa_treatment": 100.0,
		"gym_membership_monthly": 50.0,
		"medical_checkup": 150.0,
		"legal_consultation": 200.0,

		# Transportation
		"bus_ticket": 2.5,
		"train_ticket": 5.0,
		"taxi_ride": 15.0,
		"bicycle": 300.0,
		"motorcycle": 8000.0,
		"car_economy": 25000.0,
		"car_luxury": 75000.0,

		# Real Estate (monthly rent)
		"apartment_studio": 800.0,
		"apartment_1bed": 1200.0,
		"apartment_2bed": 1800.0,
		"house_small": 2500.0,
		"house_large": 4000.0,
		"penthouse": 8000.0,

		# Raw Materials (for crafting/business)
		"wood": 20.0,
		"metal": 30.0,
		"fabric": 15.0,
		"electronic_components": 50.0,
		"chemicals": 40.0
	}

	# Initialize current prices and supply/demand
	for item_id in item_base_prices:
		current_prices[item_id] = item_base_prices[item_id]
		supply_levels[item_id] = 1.0  # 1.0 = normal supply
		demand_levels[item_id] = 1.0  # 1.0 = normal demand
		price_history[item_id] = []

func _initialize_companies() -> void:
	companies = {
		"veridian_corp": {
			"name": "Veridian Corporation",
			"sector": "conglomerate",
			"base_value": 1000.0,
			"volatility": 0.02,
			"dividend_rate": 0.03
		},
		"ironworks_inc": {
			"name": "Ironworks Industries",
			"sector": "manufacturing",
			"base_value": 250.0,
			"volatility": 0.03,
			"dividend_rate": 0.02
		},
		"golden_harvest": {
			"name": "Golden Harvest Foods",
			"sector": "food",
			"base_value": 150.0,
			"volatility": 0.015,
			"dividend_rate": 0.04
		},
		"nexus_tech": {
			"name": "Nexus Technologies",
			"sector": "technology",
			"base_value": 500.0,
			"volatility": 0.05,
			"dividend_rate": 0.01
		},
		"healwell_medical": {
			"name": "Healwell Medical Group",
			"sector": "healthcare",
			"base_value": 300.0,
			"volatility": 0.02,
			"dividend_rate": 0.025
		},
		"crown_realty": {
			"name": "Crown Realty Trust",
			"sector": "real_estate",
			"base_value": 200.0,
			"volatility": 0.025,
			"dividend_rate": 0.05
		},
		"emerald_energy": {
			"name": "Emerald Energy Co",
			"sector": "utilities",
			"base_value": 180.0,
			"volatility": 0.015,
			"dividend_rate": 0.045
		},
		"silver_lining_bank": {
			"name": "Silver Lining Bank",
			"sector": "finance",
			"base_value": 400.0,
			"volatility": 0.03,
			"dividend_rate": 0.035
		}
	}

	# Initialize stock prices
	for company_id in companies:
		stock_prices[company_id] = companies[company_id]["base_value"]
		stock_history[company_id] = []

func _initialize_properties() -> void:
	properties = {
		# Downtown District
		"downtown_apt_101": {"district": "downtown", "type": "apartment_studio", "rent": 1000, "owner": "crown_realty", "occupied": false},
		"downtown_apt_102": {"district": "downtown", "type": "apartment_1bed", "rent": 1500, "owner": "crown_realty", "occupied": true},
		"downtown_penthouse": {"district": "downtown", "type": "penthouse", "rent": 10000, "owner": "crown_realty", "occupied": true},

		# Harbor District
		"harbor_apt_201": {"district": "harbor", "type": "apartment_1bed", "rent": 900, "owner": "npc_marina", "occupied": false},
		"harbor_warehouse": {"district": "harbor", "type": "commercial", "rent": 2000, "owner": "ironworks_inc", "occupied": true},

		# Old Town
		"oldtown_house_01": {"district": "old_town", "type": "house_small", "rent": 1800, "owner": "npc_elder", "occupied": true},
		"oldtown_shop": {"district": "old_town", "type": "commercial", "rent": 1500, "owner": "npc_merchant", "occupied": true},

		# University District
		"university_dorm": {"district": "university", "type": "apartment_studio", "rent": 600, "owner": "university", "occupied": true},
		"university_apt": {"district": "university", "type": "apartment_1bed", "rent": 850, "owner": "crown_realty", "occupied": false},

		# Industrial District
		"industrial_apt": {"district": "industrial", "type": "apartment_studio", "rent": 500, "owner": "ironworks_inc", "occupied": false},
		"factory_space": {"district": "industrial", "type": "industrial", "rent": 3000, "owner": "ironworks_inc", "occupied": true},

		# Residential Suburbs
		"suburbs_house_01": {"district": "suburbs", "type": "house_small", "rent": 2200, "owner": "crown_realty", "occupied": true},
		"suburbs_house_02": {"district": "suburbs", "type": "house_large", "rent": 3500, "owner": "npc_family", "occupied": true},

		# Hillside (Wealthy area)
		"hillside_mansion": {"district": "hillside", "type": "house_large", "rent": 8000, "owner": "npc_aristocrat", "occupied": true},
		"hillside_estate": {"district": "hillside", "type": "house_large", "rent": 12000, "owner": "veridian_corp", "occupied": true}
	}

func _initialize_jobs() -> void:
	available_jobs = [
		# Service Jobs
		{"id": "barista", "title": "Barista", "category": "service", "employer": "cafe_luna", "wage": 14.0, "hours": "6-14", "skills_req": {"charisma": 1}},
		{"id": "waiter", "title": "Waiter/Waitress", "category": "service", "employer": "golden_fork", "wage": 12.0, "hours": "11-19", "skills_req": {"charisma": 2}},
		{"id": "bartender", "title": "Bartender", "category": "service", "employer": "moonlight_bar", "wage": 16.0, "hours": "18-2", "skills_req": {"charisma": 3}},

		# Retail Jobs
		{"id": "cashier", "title": "Cashier", "category": "retail", "employer": "quickmart", "wage": 13.0, "hours": "9-17", "skills_req": {"charisma": 1}},
		{"id": "sales_associate", "title": "Sales Associate", "category": "retail", "employer": "fashion_forward", "wage": 15.0, "hours": "10-18", "skills_req": {"charisma": 2, "persuasion": 1}},
		{"id": "store_manager", "title": "Store Manager", "category": "retail", "employer": "quickmart", "wage": 22.0, "hours": "8-17", "skills_req": {"charisma": 3, "business": 2}},

		# Food Industry
		{"id": "line_cook", "title": "Line Cook", "category": "food", "employer": "golden_fork", "wage": 14.0, "hours": "10-18", "skills_req": {"cooking": 2}},
		{"id": "chef", "title": "Chef", "category": "food", "employer": "le_magnifique", "wage": 28.0, "hours": "14-22", "skills_req": {"cooking": 5, "creativity": 3}},
		{"id": "baker", "title": "Baker", "category": "food", "employer": "sunrise_bakery", "wage": 16.0, "hours": "4-12", "skills_req": {"cooking": 3}},

		# Technical Jobs
		{"id": "it_support", "title": "IT Support", "category": "technical", "employer": "nexus_tech", "wage": 22.0, "hours": "9-17", "skills_req": {"technical": 2}},
		{"id": "programmer", "title": "Software Developer", "category": "technical", "employer": "nexus_tech", "wage": 35.0, "hours": "10-18", "skills_req": {"technical": 4, "intelligence": 3}},
		{"id": "engineer", "title": "Engineer", "category": "technical", "employer": "ironworks_inc", "wage": 32.0, "hours": "8-16", "skills_req": {"technical": 4, "intelligence": 3}},

		# Medical Jobs
		{"id": "receptionist_medical", "title": "Medical Receptionist", "category": "medical", "employer": "healwell_medical", "wage": 18.0, "hours": "8-16", "skills_req": {"charisma": 2}},
		{"id": "nurse", "title": "Nurse", "category": "medical", "employer": "healwell_medical", "wage": 35.0, "hours": "7-19", "skills_req": {"medicine": 4, "intelligence": 3}},
		{"id": "doctor", "title": "Doctor", "category": "medical", "employer": "healwell_medical", "wage": 65.0, "hours": "8-18", "skills_req": {"medicine": 7, "intelligence": 5}},

		# Creative Jobs
		{"id": "gallery_assistant", "title": "Gallery Assistant", "category": "creative", "employer": "veridian_gallery", "wage": 15.0, "hours": "10-18", "skills_req": {"art": 2}},
		{"id": "musician_venue", "title": "Venue Musician", "category": "creative", "employer": "moonlight_bar", "wage": 20.0, "hours": "20-1", "skills_req": {"music": 3}},
		{"id": "journalist", "title": "Journalist", "category": "creative", "employer": "veridian_times", "wage": 25.0, "hours": "9-17", "skills_req": {"creativity": 3, "intelligence": 3}},

		# Labor Jobs
		{"id": "warehouse_worker", "title": "Warehouse Worker", "category": "labor", "employer": "ironworks_inc", "wage": 16.0, "hours": "6-14", "skills_req": {"strength": 2}},
		{"id": "construction", "title": "Construction Worker", "category": "labor", "employer": "buildright_co", "wage": 20.0, "hours": "7-15", "skills_req": {"strength": 3}},
		{"id": "dock_worker", "title": "Dock Worker", "category": "labor", "employer": "harbor_authority", "wage": 18.0, "hours": "5-13", "skills_req": {"strength": 3}},

		# Business Jobs
		{"id": "accountant", "title": "Accountant", "category": "business", "employer": "silver_lining_bank", "wage": 30.0, "hours": "9-17", "skills_req": {"business": 3, "intelligence": 3}},
		{"id": "banker", "title": "Bank Teller", "category": "business", "employer": "silver_lining_bank", "wage": 20.0, "hours": "9-17", "skills_req": {"business": 2, "charisma": 2}},
		{"id": "executive", "title": "Executive Assistant", "category": "business", "employer": "veridian_corp", "wage": 28.0, "hours": "8-18", "skills_req": {"business": 3, "charisma": 3}},

		# Government Jobs
		{"id": "clerk", "title": "City Clerk", "category": "government", "employer": "city_hall", "wage": 22.0, "hours": "9-17", "skills_req": {"intelligence": 2}},
		{"id": "inspector", "title": "Building Inspector", "category": "government", "employer": "city_hall", "wage": 28.0, "hours": "8-16", "skills_req": {"intelligence": 3, "technical": 2}},
		{"id": "librarian", "title": "Librarian", "category": "government", "employer": "veridian_library", "wage": 20.0, "hours": "10-18", "skills_req": {"intelligence": 3}}
	]

func _initialize_districts() -> void:
	district_prosperity = {
		"downtown": 0.85,
		"harbor": 0.60,
		"old_town": 0.55,
		"university": 0.70,
		"industrial": 0.45,
		"suburbs": 0.75,
		"hillside": 0.95,
		"market": 0.65,
		"arts": 0.60,
		"slums": 0.25
	}

	district_crime_rates = {
		"downtown": 0.15,
		"harbor": 0.35,
		"old_town": 0.20,
		"university": 0.10,
		"industrial": 0.40,
		"suburbs": 0.08,
		"hillside": 0.05,
		"market": 0.25,
		"arts": 0.18,
		"slums": 0.60
	}

func _on_hour_changed(hour: int) -> void:
	_fluctuate_prices()
	_update_stock_prices()

func _on_day_changed(day: int, _day_name: String) -> void:
	_update_supply_demand()
	_process_daily_economy()

	if day == RENT_DUE_DAY:
		_process_rent()

func _on_month_changed(month: int, _month_name: String) -> void:
	_apply_inflation()
	_update_economic_indicators()
	_pay_dividends()

func _fluctuate_prices() -> void:
	for item_id in current_prices:
		var base = item_base_prices[item_id]
		var supply_factor = 1.0 / maxf(supply_levels[item_id], 0.1)
		var demand_factor = demand_levels[item_id]
		var random_factor = randf_range(0.98, 1.02)

		var new_price = base * supply_factor * demand_factor * inflation_index * random_factor
		new_price = snappedf(new_price, 0.01)

		var old_price = current_prices[item_id]
		if abs(new_price - old_price) / old_price > 0.05:  # Only emit if >5% change
			EventBus.market_price_changed.emit(item_id, old_price, new_price)

		current_prices[item_id] = new_price

func _update_stock_prices() -> void:
	for company_id in companies:
		var company = companies[company_id]
		var volatility = company["volatility"]
		var change = randf_range(-volatility, volatility)

		# Factor in economic health
		change += (economic_health - 0.5) * 0.01

		var old_price = stock_prices[company_id]
		var new_price = old_price * (1.0 + change)
		new_price = maxf(new_price, 1.0)  # Minimum $1
		new_price = snappedf(new_price, 0.01)

		stock_prices[company_id] = new_price
		stock_history[company_id].append(new_price)
		if stock_history[company_id].size() > 365:  # Keep 1 year of history
			stock_history[company_id].pop_front()

		if abs(new_price - old_price) / old_price > 0.02:  # >2% change
			EventBus.stock_price_changed.emit(company_id, old_price, new_price)

func _update_supply_demand() -> void:
	# Seasonal effects on supply/demand
	var season = TimeManager.get_current_season()

	match season:
		"Winter":
			supply_levels["vegetables"] = 0.7
			supply_levels["fruit"] = 0.6
			demand_levels["winter_coat"] = 1.5
			demand_levels["coffee"] = 1.3
		"Spring":
			supply_levels["vegetables"] = 1.2
			supply_levels["fruit"] = 1.1
			demand_levels["winter_coat"] = 0.5
			demand_levels["garden_tools"] = 1.4
		"Summer":
			supply_levels["vegetables"] = 1.4
			supply_levels["fruit"] = 1.5
			demand_levels["water_bottle"] = 1.5
			demand_levels["beer"] = 1.3
		"Autumn":
			supply_levels["vegetables"] = 1.1
			supply_levels["fruit"] = 1.2
			demand_levels["winter_coat"] = 1.2

func _process_daily_economy() -> void:
	# Random economic events
	if randf() < 0.05:  # 5% chance per day
		_trigger_economic_event()

func _trigger_economic_event() -> void:
	var events = [
		{"type": "market_boom", "effect": "positive", "magnitude": 0.1},
		{"type": "market_crash", "effect": "negative", "magnitude": -0.1},
		{"type": "supply_shortage", "effect": "negative", "magnitude": -0.05},
		{"type": "new_trade_deal", "effect": "positive", "magnitude": 0.05},
		{"type": "labor_strike", "effect": "negative", "magnitude": -0.08},
		{"type": "technological_breakthrough", "effect": "positive", "magnitude": 0.07}
	]

	var event = events[randi() % events.size()]
	economic_health = clampf(economic_health + event["magnitude"], 0.1, 1.0)
	EventBus.economic_event.emit(event["type"], event)

func _process_rent() -> void:
	for property_id in properties:
		var prop = properties[property_id]
		if prop["occupied"]:
			EventBus.rent_due.emit(property_id, prop["rent"])

func _apply_inflation() -> void:
	inflation_index *= (1.0 + INFLATION_RATE)

func _update_economic_indicators() -> void:
	# Update unemployment based on economic health
	unemployment_rate = 0.03 + (1.0 - economic_health) * 0.12

	# Update GDP
	gdp *= (0.99 + economic_health * 0.02)

	# Update average income
	average_income = 2500.0 * inflation_index * economic_health

func _pay_dividends() -> void:
	# Dividends are paid quarterly (months 3, 6, 9, 12)
	if TimeManager.current_month in [3, 6, 9, 12]:
		pass  # Player stock holdings would receive dividends here

func get_item_price(item_id: String) -> float:
	return current_prices.get(item_id, 0.0)

func get_stock_price(company_id: String) -> float:
	return stock_prices.get(company_id, 0.0)

func buy_stock(company_id: String, shares: int) -> Dictionary:
	if not company_id in stock_prices:
		return {"success": false, "message": "Company not found"}

	var total_cost = stock_prices[company_id] * shares
	return {"success": true, "cost": total_cost, "price_per_share": stock_prices[company_id]}

func sell_stock(company_id: String, shares: int) -> Dictionary:
	if not company_id in stock_prices:
		return {"success": false, "message": "Company not found"}

	var total_value = stock_prices[company_id] * shares
	return {"success": true, "value": total_value, "price_per_share": stock_prices[company_id]}

func get_available_jobs_for_skills(skills: Dictionary) -> Array[Dictionary]:
	var suitable_jobs: Array[Dictionary] = []

	for job in available_jobs:
		var qualified = true
		for skill_name in job["skills_req"]:
			if skills.get(skill_name, 0) < job["skills_req"][skill_name]:
				qualified = false
				break

		if qualified:
			suitable_jobs.append(job)

	return suitable_jobs

func calculate_wage(base_wage: float, skill_level: int, years_experience: int) -> float:
	var skill_bonus = base_wage * (skill_level - 1) * 0.05
	var experience_bonus = base_wage * years_experience * 0.03
	return (base_wage + skill_bonus + experience_bonus) * inflation_index

func get_district_prosperity(district_id: String) -> float:
	return district_prosperity.get(district_id, 0.5)

func get_district_crime_rate(district_id: String) -> float:
	return district_crime_rates.get(district_id, 0.2)

func get_save_data() -> Dictionary:
	return {
		"current_prices": current_prices,
		"stock_prices": stock_prices,
		"stock_history": stock_history,
		"inflation_index": inflation_index,
		"economic_health": economic_health,
		"district_prosperity": district_prosperity,
		"properties": properties
	}

func load_save_data(data: Dictionary) -> void:
	current_prices = data.get("current_prices", current_prices)
	stock_prices = data.get("stock_prices", stock_prices)
	stock_history = data.get("stock_history", stock_history)
	inflation_index = data.get("inflation_index", 1.0)
	economic_health = data.get("economic_health", 0.75)
	district_prosperity = data.get("district_prosperity", district_prosperity)
	properties = data.get("properties", properties)
