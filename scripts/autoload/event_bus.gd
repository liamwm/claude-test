extends Node
## Global Event Bus for decoupled communication between game systems
## All game events are routed through this singleton

# Time Events
signal hour_changed(hour: int)
signal day_changed(day: int, day_name: String)
signal week_changed(week: int)
signal month_changed(month: int, month_name: String)
signal year_changed(year: int)
signal season_changed(season: String)

# Player Events
signal player_money_changed(old_amount: int, new_amount: int)
signal player_health_changed(old_value: float, new_value: float)
signal player_energy_changed(old_value: float, new_value: float)
signal player_hunger_changed(old_value: float, new_value: float)
signal player_happiness_changed(old_value: float, new_value: float)
signal player_skill_increased(skill_name: String, old_level: int, new_level: int)
signal player_entered_building(building_id: String)
signal player_exited_building(building_id: String)
signal player_entered_district(district_id: String)
signal player_job_changed(old_job: String, new_job: String)
signal player_promotion(job: String, old_rank: int, new_rank: int)
signal player_reputation_changed(faction: String, old_rep: int, new_rep: int)

# NPC Events
signal npc_spawned(npc_id: String)
signal npc_despawned(npc_id: String)
signal npc_relationship_changed(npc_id: String, old_level: int, new_level: int)
signal npc_conversation_started(npc_id: String)
signal npc_conversation_ended(npc_id: String)
signal npc_gift_given(npc_id: String, item_id: String, reaction: String)
signal npc_schedule_changed(npc_id: String, new_activity: String)
signal npc_mood_changed(npc_id: String, old_mood: String, new_mood: String)

# Economy Events
signal market_price_changed(item_id: String, old_price: float, new_price: float)
signal business_opened(business_id: String)
signal business_closed(business_id: String)
signal transaction_completed(buyer_id: String, seller_id: String, item_id: String, amount: int, price: float)
signal economic_event(event_type: String, data: Dictionary)
signal stock_price_changed(company: String, old_price: float, new_price: float)
signal property_purchased(property_id: String, buyer_id: String)
signal rent_due(property_id: String, amount: int)

# City Events
signal district_prosperity_changed(district_id: String, old_level: float, new_level: float)
signal crime_event(district_id: String, crime_type: String)
signal city_event_started(event_id: String)
signal city_event_ended(event_id: String)
signal weather_changed(old_weather: String, new_weather: String)
signal festival_started(festival_id: String)
signal festival_ended(festival_id: String)
signal election_started()
signal election_ended(winner: String)

# Quest/Story Events
signal quest_started(quest_id: String)
signal quest_updated(quest_id: String, objective_id: String)
signal quest_completed(quest_id: String)
signal quest_failed(quest_id: String)
signal lore_discovered(lore_id: String)
signal achievement_unlocked(achievement_id: String)

# UI Events
signal notification_requested(message: String, type: String, duration: float)
signal dialogue_requested(npc_id: String, dialogue_id: String)
signal menu_opened(menu_name: String)
signal menu_closed(menu_name: String)
signal tutorial_triggered(tutorial_id: String)

# System Events
signal game_saved()
signal game_loaded()
signal game_paused()
signal game_resumed()
signal settings_changed(setting_name: String, new_value: Variant)
