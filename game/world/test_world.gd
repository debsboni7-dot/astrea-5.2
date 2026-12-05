extends Node3D
# Interface de validation de la tranche ; les interactions complètes restent à venir.
var hud: Label
var pause_layer: Control
var clock_seconds := 0.0

func _ready() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	hud = Label.new()
	hud.position = Vector2(18, 16)
	hud.add_theme_font_size_override("font_size", 20)
	canvas.add_child(hud)
	pause_layer = PanelContainer.new()
	pause_layer.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	pause_layer.custom_minimum_size = Vector2(300, 180)
	var column := VBoxContainer.new()
	pause_layer.add_child(column)
	var title := Label.new()
	title.text = "Pause — ASTREA"
	column.add_child(title)
	var save_button := Button.new()
	save_button.text = "Sauvegarder"
	save_button.pressed.connect(_save)
	column.add_child(save_button)
	var load_button := Button.new()
	load_button.text = "Charger"
	load_button.pressed.connect(_load)
	column.add_child(load_button)
	var resume_button := Button.new()
	resume_button.text = "Reprendre"
	resume_button.pressed.connect(_toggle_pause)
	column.add_child(resume_button)
	canvas.add_child(pause_layer)
	pause_layer.hide()
	QuestManager.start_quest("first_hunt")
	_refresh_hud()

func _process(delta: float) -> void:
	clock_seconds += delta
	if clock_seconds >= 5.0:
		clock_seconds = 0.0
		GameState.clock_minutes = (GameState.clock_minutes + 10) % 1440
		_refresh_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
	elif event.is_action_pressed("interact"):
		QuestManager.advance("first_hunt")
		if GameState.quests.first_hunt.progress >= 1:
			QuestManager.complete("first_hunt", 50)
		_refresh_hud()
	elif event.is_action_pressed("inventory"):
		_refresh_hud()

func _toggle_pause() -> void:
	get_tree().paused = not get_tree().paused
	pause_layer.visible = get_tree().paused
	pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS

func _save() -> void:
	SaveManager.save_game()

func _load() -> void:
	SaveManager.load_game()
	_refresh_hud()

func _refresh_hud() -> void:
	var time := "%02d:%02d" % [GameState.clock_minutes / 60, GameState.clock_minutes % 60]
	var quest_state: Dictionary = GameState.quests.get("first_hunt", {"state": "inactive", "progress": 0})
	hud.text = "PV %d/%d   Endurance %d/100   Astrea %s\nQuête : Première chasse — %s (%d/1)\nE : progresser (test) | I : inventaire (état) | Échap : pause" % [int(GameState.player_hp), int(GameState.max_hp), int(100.0), time, str(quest_state.get("state", "inactive")), int(quest_state.get("progress", 0))]
