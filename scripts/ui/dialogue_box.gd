extends CanvasLayer
class_name DialogueBox
## Dialogue system for NPC conversations

@onready var dialogue_panel: Panel = $DialoguePanel
@onready var portrait: TextureRect = $DialoguePanel/Portrait
@onready var name_label: Label = $DialoguePanel/NameLabel
@onready var dialogue_text: RichTextLabel = $DialoguePanel/DialogueText
@onready var options_container: VBoxContainer = $DialoguePanel/OptionsContainer
@onready var continue_indicator: Label = $DialoguePanel/ContinueIndicator

# Dialogue state
var current_npc_id: String = ""
var current_dialogue: Dictionary = {}
var dialogue_queue: Array[Dictionary] = []
var is_active: bool = false
var is_typing: bool = false
var current_text: String = ""
var displayed_characters: int = 0

# Typing speed
const CHARACTERS_PER_SECOND: float = 50.0
var typing_timer: float = 0.0

# Dialogue data
var dialogue_database: Dictionary = {}

signal dialogue_ended()
signal option_selected(option_id: String)

func _ready() -> void:
	_load_dialogue_database()
	_connect_signals()
	hide_dialogue()

func _load_dialogue_database() -> void:
	# Base dialogue templates
	dialogue_database = {
		"greeting_happy": {
			"lines": [
				{"text": "Oh, what a wonderful surprise to see you!", "emotion": "happy"},
				{"text": "How can I help you today?", "emotion": "friendly"}
			],
			"options": [
				{"id": "chat", "text": "Just wanted to chat."},
				{"id": "ask_work", "text": "Tell me about your work."},
				{"id": "ask_rumors", "text": "Heard any interesting rumors?"},
				{"id": "give_gift", "text": "I have something for you."},
				{"id": "goodbye", "text": "I should go."}
			]
		},
		"greeting_neutral": {
			"lines": [
				{"text": "Hello there.", "emotion": "neutral"},
				{"text": "What brings you here?", "emotion": "neutral"}
			],
			"options": [
				{"id": "chat", "text": "Just wanted to talk."},
				{"id": "ask_work", "text": "What do you do?"},
				{"id": "ask_area", "text": "Tell me about this area."},
				{"id": "goodbye", "text": "Nothing, goodbye."}
			]
		},
		"greeting_sad": {
			"lines": [
				{"text": "*sigh* Oh, it's you.", "emotion": "sad"},
				{"text": "I'm not really in the mood to talk...", "emotion": "sad"}
			],
			"options": [
				{"id": "comfort", "text": "Is everything okay?"},
				{"id": "cheer_up", "text": "Maybe I can help cheer you up?"},
				{"id": "goodbye", "text": "I'll leave you alone."}
			]
		},
		"greeting_angry": {
			"lines": [
				{"text": "What do YOU want?", "emotion": "angry"}
			],
			"options": [
				{"id": "apologize", "text": "I'm sorry if I upset you."},
				{"id": "confront", "text": "What's your problem?"},
				{"id": "goodbye", "text": "Never mind."}
			]
		},

		# Response dialogues
		"chat_response": {
			"lines": [
				{"text": "It's nice to have someone to talk to.", "emotion": "happy"},
				{"text": "The weather has been quite pleasant lately, hasn't it?", "emotion": "neutral"}
			],
			"options": [
				{"id": "agree", "text": "Yes, it has been lovely."},
				{"id": "disagree", "text": "I prefer different weather."},
				{"id": "change_topic", "text": "So, about something else..."}
			]
		},
		"ask_rumors_response": {
			"lines": [
				{"text": "Well, I shouldn't gossip, but...", "emotion": "conspiratorial"},
				{"text": "I've heard some interesting things around town.", "emotion": "neutral"}
			],
			"options": [
				{"id": "tell_more", "text": "Go on, I'm listening."},
				{"id": "specific_rumor", "text": "Anything about [specific topic]?"},
				{"id": "nevermind", "text": "Actually, I don't want to gossip."}
			]
		},
		"goodbye_response": {
			"lines": [
				{"text": "Take care of yourself out there.", "emotion": "friendly"},
				{"text": "Until next time!", "emotion": "happy"}
			],
			"end_conversation": true
		},
		"comfort_response": {
			"lines": [
				{"text": "It's... it's just been a difficult time.", "emotion": "sad"},
				{"text": "Thank you for asking. It means a lot.", "emotion": "grateful"}
			],
			"relationship_change": 5,
			"options": [
				{"id": "listen", "text": "I'm here to listen."},
				{"id": "help", "text": "Is there anything I can do?"},
				{"id": "goodbye", "text": "I hope things get better."}
			]
		}
	}

func _connect_signals() -> void:
	EventBus.dialogue_requested.connect(_on_dialogue_requested)

func _process(delta: float) -> void:
	if not is_active:
		return

	if is_typing:
		typing_timer += delta
		var chars_to_show = int(typing_timer * CHARACTERS_PER_SECOND)
		if chars_to_show > displayed_characters:
			displayed_characters = mini(chars_to_show, current_text.length())
			if dialogue_text:
				dialogue_text.visible_characters = displayed_characters

			if displayed_characters >= current_text.length():
				is_typing = false
				_show_continue_indicator()

func _input(event: InputEvent) -> void:
	if not is_active:
		return

	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		if is_typing:
			# Skip to end of current text
			is_typing = false
			displayed_characters = current_text.length()
			if dialogue_text:
				dialogue_text.visible_characters = -1
			_show_continue_indicator()
		elif dialogue_queue.size() > 0:
			# Show next line
			_show_next_line()
		elif options_container and options_container.get_child_count() == 0:
			# No more lines and no options, end dialogue
			_end_dialogue()

func _on_dialogue_requested(npc_id: String, dialogue_id: String) -> void:
	start_dialogue(npc_id, dialogue_id)

func start_dialogue(npc_id: String, dialogue_id: String) -> void:
	current_npc_id = npc_id
	is_active = true

	# Get NPC data
	var npc_data = NPCManager.get_npc_template(npc_id)
	if name_label:
		name_label.text = npc_data.get("name", "???")

	# Load dialogue
	current_dialogue = dialogue_database.get(dialogue_id, dialogue_database["greeting_neutral"])

	# Queue up lines
	dialogue_queue.clear()
	for line in current_dialogue.get("lines", []):
		dialogue_queue.append(line)

	show_dialogue()
	_show_next_line()

func show_dialogue() -> void:
	if dialogue_panel:
		dialogue_panel.visible = true
		# Animate in
		dialogue_panel.modulate.a = 0
		var tween = create_tween()
		tween.tween_property(dialogue_panel, "modulate:a", 1.0, 0.2)

func hide_dialogue() -> void:
	if dialogue_panel:
		dialogue_panel.visible = false
	is_active = false
	current_npc_id = ""

func _show_next_line() -> void:
	if dialogue_queue.is_empty():
		_show_options()
		return

	var line = dialogue_queue.pop_front()
	current_text = line.get("text", "")

	if dialogue_text:
		dialogue_text.text = current_text
		dialogue_text.visible_characters = 0

	displayed_characters = 0
	typing_timer = 0.0
	is_typing = true

	_hide_continue_indicator()
	_hide_options()

	# Update portrait emotion
	var emotion = line.get("emotion", "neutral")
	_update_portrait(emotion)

func _show_options() -> void:
	if not options_container:
		return

	# Clear existing options
	for child in options_container.get_children():
		child.queue_free()

	var options = current_dialogue.get("options", [])
	if options.is_empty():
		# Check for end conversation flag
		if current_dialogue.get("end_conversation", false):
			_end_dialogue()
		return

	# Create option buttons
	for option in options:
		var button = Button.new()
		button.text = option.get("text", "...")
		button.pressed.connect(_on_option_pressed.bind(option.get("id", "")))
		options_container.add_child(button)

	options_container.visible = true

	# Focus first option
	if options_container.get_child_count() > 0:
		options_container.get_child(0).grab_focus()

func _hide_options() -> void:
	if options_container:
		options_container.visible = false

func _show_continue_indicator() -> void:
	if continue_indicator:
		continue_indicator.visible = true
		# Animate
		var tween = create_tween().set_loops()
		tween.tween_property(continue_indicator, "modulate:a", 0.5, 0.5)
		tween.tween_property(continue_indicator, "modulate:a", 1.0, 0.5)

func _hide_continue_indicator() -> void:
	if continue_indicator:
		continue_indicator.visible = false

func _update_portrait(emotion: String) -> void:
	# Would load different portraits based on emotion
	# For now, just tint
	if portrait:
		match emotion:
			"happy":
				portrait.modulate = Color(1.0, 1.0, 0.8)
			"sad":
				portrait.modulate = Color(0.7, 0.7, 0.9)
			"angry":
				portrait.modulate = Color(1.0, 0.7, 0.7)
			_:
				portrait.modulate = Color.WHITE

func _on_option_pressed(option_id: String) -> void:
	option_selected.emit(option_id)
	_handle_option(option_id)

func _handle_option(option_id: String) -> void:
	# Handle relationship changes
	var rel_change = current_dialogue.get("relationship_change", 0)
	if rel_change != 0:
		NPCManager.modify_relationship(current_npc_id, rel_change, "Dialogue choice")

	# Load response dialogue
	var response_id = option_id + "_response"
	if dialogue_database.has(response_id):
		current_dialogue = dialogue_database[response_id]
		dialogue_queue.clear()
		for line in current_dialogue.get("lines", []):
			dialogue_queue.append(line)
		_show_next_line()
	elif option_id == "goodbye":
		current_dialogue = dialogue_database["goodbye_response"]
		dialogue_queue.clear()
		for line in current_dialogue.get("lines", []):
			dialogue_queue.append(line)
		_show_next_line()
	elif option_id == "give_gift":
		_end_dialogue()
		EventBus.menu_opened.emit("gift_select")
	else:
		# Generic response
		_end_dialogue()

func _end_dialogue() -> void:
	if current_npc_id != "":
		var npc = NPCManager.active_npcs.get(current_npc_id)
		if npc and is_instance_valid(npc):
			npc.end_conversation()

	# Apply any pending relationship changes
	var rel_change = current_dialogue.get("relationship_change", 0)
	if rel_change != 0:
		NPCManager.modify_relationship(current_npc_id, rel_change, "Conversation ended")

	hide_dialogue()
	dialogue_ended.emit()
	GameManager.exit_dialogue()

func add_dialogue(dialogue_id: String, dialogue_data: Dictionary) -> void:
	dialogue_database[dialogue_id] = dialogue_data
