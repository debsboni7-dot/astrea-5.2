extends Node

# Bus central de signaux : les systèmes communiquent sans dépendance directe.
signal health_changed(current: float, maximum: float)
signal stamina_changed(current: float, maximum: float)
signal quest_updated(quest_id: String, state: String)
signal interaction_requested(target: Node)
signal dialogue_started(dialogue_id: String)
signal save_completed(slot: String)

func _ready() -> void:
	# Actions clavier définies en code pour garder le projet portable.
	_add_key_action("move_forward", [KEY_W, KEY_Z, KEY_UP])
	_add_key_action("move_back", [KEY_S, KEY_DOWN])
	_add_key_action("move_left", [KEY_A, KEY_Q, KEY_LEFT])
	_add_key_action("move_right", [KEY_D, KEY_RIGHT])
	_add_key_action("sprint", [KEY_SHIFT])
	_add_key_action("jump", [KEY_SPACE])
	_add_key_action("dodge", [KEY_CTRL])
	_add_key_action("attack", [KEY_J])
	_add_key_action("interact", [KEY_E])
	_add_key_action("inventory", [KEY_I])
	_add_key_action("ui_up", [KEY_UP, KEY_W])
	_add_key_action("ui_down", [KEY_DOWN, KEY_S])
	_add_key_action("ui_confirm", [KEY_ENTER, KEY_KP_ENTER, KEY_E])
	_add_key_action("equip", [KEY_F])
	_add_key_action("ui_cancel", [KEY_ESCAPE])
	_add_key_action("pause", [KEY_ESCAPE])

func _add_key_action(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for keycode in keys:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)
