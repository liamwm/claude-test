extends Node
## Time Management System - Controls the flow of time in Veridian City

signal time_tick(minutes: int)

# Time Constants
const MINUTES_PER_HOUR: int = 60
const HOURS_PER_DAY: int = 24
const DAYS_PER_WEEK: int = 7
const DAYS_PER_MONTH: int = 28
const MONTHS_PER_YEAR: int = 12
const REAL_SECONDS_PER_GAME_MINUTE: float = 1.0  # 1 real second = 1 game minute

# Current Time
var current_minute: int = 0
var current_hour: int = 8  # Start at 8 AM
var current_day: int = 1
var current_week: int = 1
var current_month: int = 1
var current_year: int = 1247  # Veridian Calendar

# Time tracking
var time_accumulator: float = 0.0
var time_paused: bool = false
var time_scale: float = 1.0

# Day names (Veridian week)
const DAY_NAMES: Array[String] = [
	"Solday",      # Day of the Sun - rest day
	"Moonsday",    # Day of the Moon - new beginnings
	"Ironday",     # Day of Industry
	"Marketday",   # Traditional market day
	"Craftday",    # Day of artisans
	"Coinday",     # Day of commerce
	"Starday"      # Day of celebration
]

# Month names (Veridian calendar)
const MONTH_NAMES: Array[String] = [
	"Frostmere",   # Winter month 1
	"Snowveil",    # Winter month 2
	"Thawbreak",   # Winter month 3
	"Bloomrise",   # Spring month 1
	"Greenward",   # Spring month 2
	"Sunpeak",     # Spring month 3
	"Highsun",     # Summer month 1
	"Goldtide",    # Summer month 2
	"Harvestmoon", # Summer month 3
	"Amberfall",   # Autumn month 1
	"Leafwane",    # Autumn month 2
	"Darkember"    # Autumn month 3
]

# Seasons
const SEASONS: Dictionary = {
	1: "Winter", 2: "Winter", 3: "Winter",
	4: "Spring", 5: "Spring", 6: "Spring",
	7: "Summer", 8: "Summer", 9: "Summer",
	10: "Autumn", 11: "Autumn", 12: "Autumn"
}

var _last_season: String = ""

func _ready() -> void:
	_last_season = get_current_season()

func _process(delta: float) -> void:
	if time_paused or not GameManager.is_playing():
		return

	time_accumulator += delta * time_scale

	if time_accumulator >= REAL_SECONDS_PER_GAME_MINUTE:
		time_accumulator -= REAL_SECONDS_PER_GAME_MINUTE
		advance_minute()

func advance_minute() -> void:
	current_minute += 1
	time_tick.emit(current_minute)

	if current_minute >= MINUTES_PER_HOUR:
		current_minute = 0
		advance_hour()

func advance_hour() -> void:
	var old_hour = current_hour
	current_hour += 1

	if current_hour >= HOURS_PER_DAY:
		current_hour = 0
		advance_day()

	EventBus.hour_changed.emit(current_hour)

func advance_day() -> void:
	var old_day = current_day
	current_day += 1

	if current_day > DAYS_PER_MONTH:
		current_day = 1
		advance_month()

	# Check for new week
	if (old_day - 1) / DAYS_PER_WEEK != (current_day - 1) / DAYS_PER_WEEK:
		current_week = ((current_day - 1) / DAYS_PER_WEEK) + 1
		EventBus.week_changed.emit(current_week)

	GameManager.increment_stat("days_played")
	EventBus.day_changed.emit(current_day, get_day_name())

func advance_month() -> void:
	var old_month = current_month
	current_month += 1
	current_week = 1

	if current_month > MONTHS_PER_YEAR:
		current_month = 1
		advance_year()

	EventBus.month_changed.emit(current_month, get_month_name())

	# Check for season change
	var new_season = get_current_season()
	if new_season != _last_season:
		_last_season = new_season
		EventBus.season_changed.emit(new_season)

func advance_year() -> void:
	current_year += 1
	EventBus.year_changed.emit(current_year)

func reset_time() -> void:
	current_minute = 0
	current_hour = 8
	current_day = 1
	current_week = 1
	current_month = 4  # Start in Bloomrise (Spring)
	current_year = 1247
	time_accumulator = 0.0
	_last_season = get_current_season()

func get_day_name() -> String:
	return DAY_NAMES[(current_day - 1) % DAYS_PER_WEEK]

func get_month_name() -> String:
	return MONTH_NAMES[current_month - 1]

func get_current_season() -> String:
	return SEASONS[current_month]

func get_time_string() -> String:
	var hour_12 = current_hour % 12
	if hour_12 == 0:
		hour_12 = 12
	var am_pm = "AM" if current_hour < 12 else "PM"
	return "%d:%02d %s" % [hour_12, current_minute, am_pm]

func get_date_string() -> String:
	return "%s, %d %s, %d" % [get_day_name(), current_day, get_month_name(), current_year]

func get_full_datetime_string() -> String:
	return "%s - %s" % [get_date_string(), get_time_string()]

func is_daytime() -> bool:
	return current_hour >= 6 and current_hour < 20

func is_night() -> bool:
	return not is_daytime()

func is_business_hours() -> bool:
	return current_hour >= 9 and current_hour < 18

func is_weekend() -> bool:
	var day_index = (current_day - 1) % DAYS_PER_WEEK
	return day_index == 0 or day_index == 6  # Solday or Starday

func get_time_of_day() -> String:
	if current_hour >= 5 and current_hour < 9:
		return "early_morning"
	elif current_hour >= 9 and current_hour < 12:
		return "morning"
	elif current_hour >= 12 and current_hour < 14:
		return "noon"
	elif current_hour >= 14 and current_hour < 17:
		return "afternoon"
	elif current_hour >= 17 and current_hour < 20:
		return "evening"
	elif current_hour >= 20 and current_hour < 23:
		return "night"
	else:
		return "late_night"

func set_time_scale(scale: float) -> void:
	time_scale = clampf(scale, 0.1, 10.0)

func pause_time() -> void:
	time_paused = true

func resume_time() -> void:
	time_paused = false

func skip_hours(hours: int) -> void:
	for i in range(hours):
		for j in range(MINUTES_PER_HOUR):
			advance_minute()

func get_save_data() -> Dictionary:
	return {
		"minute": current_minute,
		"hour": current_hour,
		"day": current_day,
		"week": current_week,
		"month": current_month,
		"year": current_year
	}

func load_save_data(data: Dictionary) -> void:
	current_minute = data.get("minute", 0)
	current_hour = data.get("hour", 8)
	current_day = data.get("day", 1)
	current_week = data.get("week", 1)
	current_month = data.get("month", 4)
	current_year = data.get("year", 1247)
	_last_season = get_current_season()
