extends Node
## Audio Manager - Handles all audio playback in the game

# Audio buses
const MASTER_BUS = "Master"
const MUSIC_BUS = "Music"
const SFX_BUS = "SFX"
const AMBIENT_BUS = "Ambient"
const UI_BUS = "UI"

# Volume settings (0.0 to 1.0)
var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0
var ambient_volume: float = 0.7
var ui_volume: float = 1.0

# Audio players
var music_player: AudioStreamPlayer
var ambient_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var ui_player: AudioStreamPlayer

# Current state
var current_music_track: String = ""
var current_ambient_track: String = ""
var music_fade_tween: Tween

# Music tracks by context
var music_tracks: Dictionary = {
	"menu": "res://assets/audio/music/menu_theme.ogg",
	"downtown": "res://assets/audio/music/downtown_bustle.ogg",
	"harbor": "res://assets/audio/music/harbor_breeze.ogg",
	"old_town": "res://assets/audio/music/old_town_memories.ogg",
	"university": "res://assets/audio/music/academic_pursuits.ogg",
	"industrial": "res://assets/audio/music/factory_rhythm.ogg",
	"market": "res://assets/audio/music/market_melody.ogg",
	"arts": "res://assets/audio/music/artistic_expression.ogg",
	"hillside": "res://assets/audio/music/wealthy_waltz.ogg",
	"slums": "res://assets/audio/music/struggling_hope.ogg",
	"night": "res://assets/audio/music/night_jazz.ogg",
	"tension": "res://assets/audio/music/tension_rising.ogg",
	"peaceful": "res://assets/audio/music/peaceful_moment.ogg",
	"celebration": "res://assets/audio/music/festival_joy.ogg"
}

# Ambient sounds by context
var ambient_tracks: Dictionary = {
	"downtown": "res://assets/audio/ambient/city_traffic.ogg",
	"harbor": "res://assets/audio/ambient/harbor_waves.ogg",
	"old_town": "res://assets/audio/ambient/quiet_streets.ogg",
	"university": "res://assets/audio/ambient/campus_chatter.ogg",
	"industrial": "res://assets/audio/ambient/factory_hum.ogg",
	"market": "res://assets/audio/ambient/market_crowd.ogg",
	"arts": "res://assets/audio/ambient/street_music.ogg",
	"hillside": "res://assets/audio/ambient/birds_garden.ogg",
	"slums": "res://assets/audio/ambient/distant_sirens.ogg",
	"interior": "res://assets/audio/ambient/indoor_quiet.ogg",
	"rain": "res://assets/audio/ambient/rain.ogg",
	"night": "res://assets/audio/ambient/night_crickets.ogg"
}

# Sound effects
var sfx_library: Dictionary = {
	# UI Sounds
	"ui_click": "res://assets/audio/sfx/ui_click.ogg",
	"ui_hover": "res://assets/audio/sfx/ui_hover.ogg",
	"ui_open": "res://assets/audio/sfx/ui_open.ogg",
	"ui_close": "res://assets/audio/sfx/ui_close.ogg",
	"ui_error": "res://assets/audio/sfx/ui_error.ogg",
	"ui_success": "res://assets/audio/sfx/ui_success.ogg",

	# Player Sounds
	"footstep_stone": "res://assets/audio/sfx/footstep_stone.ogg",
	"footstep_wood": "res://assets/audio/sfx/footstep_wood.ogg",
	"footstep_grass": "res://assets/audio/sfx/footstep_grass.ogg",
	"door_open": "res://assets/audio/sfx/door_open.ogg",
	"door_close": "res://assets/audio/sfx/door_close.ogg",

	# Interaction Sounds
	"pickup_item": "res://assets/audio/sfx/pickup_item.ogg",
	"drop_item": "res://assets/audio/sfx/drop_item.ogg",
	"coins": "res://assets/audio/sfx/coins.ogg",
	"purchase": "res://assets/audio/sfx/purchase.ogg",
	"craft": "res://assets/audio/sfx/craft.ogg",

	# NPC Sounds
	"npc_greeting": "res://assets/audio/sfx/npc_greeting.ogg",
	"npc_happy": "res://assets/audio/sfx/npc_happy.ogg",
	"npc_angry": "res://assets/audio/sfx/npc_angry.ogg",
	"npc_sad": "res://assets/audio/sfx/npc_sad.ogg",

	# Environment Sounds
	"bell_tower": "res://assets/audio/sfx/bell_tower.ogg",
	"clock_chime": "res://assets/audio/sfx/clock_chime.ogg",
	"seagull": "res://assets/audio/sfx/seagull.ogg",
	"factory_whistle": "res://assets/audio/sfx/factory_whistle.ogg",

	# Notification Sounds
	"notification_info": "res://assets/audio/sfx/notification_info.ogg",
	"notification_warning": "res://assets/audio/sfx/notification_warning.ogg",
	"notification_quest": "res://assets/audio/sfx/notification_quest.ogg",
	"level_up": "res://assets/audio/sfx/level_up.ogg"
}

const MAX_SFX_PLAYERS = 8

func _ready() -> void:
	_setup_audio_players()
	_connect_signals()

func _setup_audio_players() -> void:
	# Main music player
	music_player = AudioStreamPlayer.new()
	music_player.bus = MUSIC_BUS
	add_child(music_player)

	# Ambient player
	ambient_player = AudioStreamPlayer.new()
	ambient_player.bus = AMBIENT_BUS
	add_child(ambient_player)

	# Pool of SFX players
	for i in range(MAX_SFX_PLAYERS):
		var player = AudioStreamPlayer.new()
		player.bus = SFX_BUS
		add_child(player)
		sfx_players.append(player)

	# UI sound player
	ui_player = AudioStreamPlayer.new()
	ui_player.bus = UI_BUS
	add_child(ui_player)

func _connect_signals() -> void:
	EventBus.player_entered_district.connect(_on_player_entered_district)
	EventBus.hour_changed.connect(_on_hour_changed)
	EventBus.notification_requested.connect(_on_notification)

func _on_player_entered_district(district_id: String) -> void:
	play_music_for_district(district_id)
	play_ambient_for_district(district_id)

func _on_hour_changed(hour: int) -> void:
	# Switch to night music at night
	if hour == 20:
		play_music("night", 3.0)
		play_ambient("night")
	elif hour == 6:
		# Return to district music in the morning
		if GameManager.current_district != "":
			play_music_for_district(GameManager.current_district)
			play_ambient_for_district(GameManager.current_district)

func _on_notification(_message: String, type: String, _duration: float) -> void:
	match type:
		"info":
			play_sfx("notification_info")
		"warning":
			play_sfx("notification_warning")
		"quest":
			play_sfx("notification_quest")

func play_music(track_id: String, fade_time: float = 1.0) -> void:
	if track_id == current_music_track:
		return

	var track_path = music_tracks.get(track_id, "")
	if track_path == "":
		return

	# Check if the file exists (for development)
	if not ResourceLoader.exists(track_path):
		push_warning("Music track not found: " + track_path)
		return

	current_music_track = track_id

	# Fade out current music
	if music_player.playing:
		if music_fade_tween:
			music_fade_tween.kill()

		music_fade_tween = create_tween()
		music_fade_tween.tween_property(music_player, "volume_db", -40.0, fade_time)
		music_fade_tween.tween_callback(_start_new_music.bind(track_path, fade_time))
	else:
		_start_new_music(track_path, fade_time)

func _start_new_music(track_path: String, fade_time: float) -> void:
	var stream = load(track_path)
	if stream:
		music_player.stream = stream
		music_player.volume_db = -40.0
		music_player.play()

		if music_fade_tween:
			music_fade_tween.kill()

		music_fade_tween = create_tween()
		music_fade_tween.tween_property(music_player, "volume_db", linear_to_db(music_volume), fade_time)

func stop_music(fade_time: float = 1.0) -> void:
	if not music_player.playing:
		return

	if music_fade_tween:
		music_fade_tween.kill()

	music_fade_tween = create_tween()
	music_fade_tween.tween_property(music_player, "volume_db", -40.0, fade_time)
	music_fade_tween.tween_callback(music_player.stop)

	current_music_track = ""

func play_ambient(track_id: String) -> void:
	if track_id == current_ambient_track:
		return

	var track_path = ambient_tracks.get(track_id, "")
	if track_path == "":
		return

	if not ResourceLoader.exists(track_path):
		push_warning("Ambient track not found: " + track_path)
		return

	current_ambient_track = track_id
	var stream = load(track_path)
	if stream:
		ambient_player.stream = stream
		ambient_player.volume_db = linear_to_db(ambient_volume)
		ambient_player.play()

func stop_ambient() -> void:
	ambient_player.stop()
	current_ambient_track = ""

func play_sfx(sfx_id: String, volume_scale: float = 1.0) -> void:
	var sfx_path = sfx_library.get(sfx_id, "")
	if sfx_path == "":
		return

	if not ResourceLoader.exists(sfx_path):
		return  # Silently fail for missing SFX during development

	var stream = load(sfx_path)
	if not stream:
		return

	# Find an available SFX player
	var player = _get_available_sfx_player()
	if player:
		player.stream = stream
		player.volume_db = linear_to_db(sfx_volume * volume_scale)
		player.play()

func play_ui_sound(sfx_id: String) -> void:
	var sfx_path = sfx_library.get(sfx_id, "")
	if sfx_path == "":
		return

	if not ResourceLoader.exists(sfx_path):
		return

	var stream = load(sfx_path)
	if stream:
		ui_player.stream = stream
		ui_player.volume_db = linear_to_db(ui_volume)
		ui_player.play()

func _get_available_sfx_player() -> AudioStreamPlayer:
	for player in sfx_players:
		if not player.playing:
			return player

	# If all are playing, return the first one (will interrupt)
	return sfx_players[0]

func play_music_for_district(district_id: String) -> void:
	if TimeManager.is_night():
		play_music("night")
	elif music_tracks.has(district_id):
		play_music(district_id)
	else:
		play_music("peaceful")

func play_ambient_for_district(district_id: String) -> void:
	if ambient_tracks.has(district_id):
		play_ambient(district_id)

func set_master_volume(volume: float) -> void:
	master_volume = clampf(volume, 0.0, 1.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(MASTER_BUS), linear_to_db(master_volume))

func set_music_volume(volume: float) -> void:
	music_volume = clampf(volume, 0.0, 1.0)
	music_player.volume_db = linear_to_db(music_volume)

func set_sfx_volume(volume: float) -> void:
	sfx_volume = clampf(volume, 0.0, 1.0)

func set_ambient_volume(volume: float) -> void:
	ambient_volume = clampf(volume, 0.0, 1.0)
	ambient_player.volume_db = linear_to_db(ambient_volume)

func set_ui_volume(volume: float) -> void:
	ui_volume = clampf(volume, 0.0, 1.0)

func get_volumes() -> Dictionary:
	return {
		"master": master_volume,
		"music": music_volume,
		"sfx": sfx_volume,
		"ambient": ambient_volume,
		"ui": ui_volume
	}
