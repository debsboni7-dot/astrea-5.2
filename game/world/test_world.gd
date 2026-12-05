extends Node3D
var hud: Label
var pause_layer: Control
var player: CharacterBody3D
var npc: AstreaNPC
var chest: PersistentChest
var enemy: AstreaEnemy
var clock_seconds := 0.0
var dialogue_text := ""

func _ready() -> void:
 player = get_node("Player")
 npc = AstreaNPC.new(); npc.name = "GuideNPC"; npc.position = Vector3(0, 1, -3); add_child(npc)
 npc.dialogue_line.connect(_on_dialogue_line)
 enemy = AstreaEnemy.new(); enemy.name = "TrainingEnemy"; enemy.position = Vector3(0, 1, 5); enemy.target_path = NodePath("../Player"); enemy.add_to_group("enemies"); add_child(enemy)
 chest = PersistentChest.new(); chest.name = "QuestChest"; chest.position = Vector3(2, 1, 3); add_child(chest)
 var canvas := CanvasLayer.new(); add_child(canvas)
 hud = Label.new(); hud.position = Vector2(18, 16); hud.add_theme_font_size_override("font_size", 20); canvas.add_child(hud)
 pause_layer = PanelContainer.new(); pause_layer.set_anchors_and_offsets_preset(Control.PRESET_CENTER); pause_layer.custom_minimum_size = Vector2(300, 180)
 var column := VBoxContainer.new(); pause_layer.add_child(column)
 var title := Label.new(); title.text = "Pause — ASTREA"; column.add_child(title)
 var save_button := Button.new(); save_button.text = "Sauvegarder"; save_button.pressed.connect(_save); column.add_child(save_button)
 var load_button := Button.new(); load_button.text = "Charger"; load_button.pressed.connect(_load); column.add_child(load_button)
 var resume_button := Button.new(); resume_button.text = "Reprendre"; resume_button.pressed.connect(_toggle_pause); column.add_child(resume_button)
 canvas.add_child(pause_layer); pause_layer.hide(); _refresh_hud()

func _process(delta: float) -> void:
 clock_seconds += delta
 if clock_seconds >= 5.0:
  clock_seconds = 0.0; GameState.clock_minutes = (GameState.clock_minutes + 10) % 1440; _refresh_hud()

func _unhandled_input(event: InputEvent) -> void:
 if event.is_action_pressed("pause"): _toggle_pause()
 elif event.is_action_pressed("interact"): _interact_nearest()
 elif event.is_action_pressed("inventory"): _refresh_hud()

func _interact_nearest() -> void:
 var nearest: Node3D = null; var best := 3.5
 for candidate in [npc, chest]:
  var d := player.global_position.distance_to(candidate.global_position)
  if d < best: nearest = candidate; best = d
 if nearest == npc:
  if npc.in_dialogue: npc.choose(0)
  else: npc.interact()
 elif nearest == chest: chest.interact()
 _refresh_hud()

func _on_dialogue_line(text: String, choices: Array) -> void:
 dialogue_text = text

func _toggle_pause() -> void:
 get_tree().paused = not get_tree().paused; pause_layer.visible = get_tree().paused; pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
func _save() -> void: SaveManager.save_game()
func _load() -> void: SaveManager.load_game(); _refresh_hud()
func _refresh_hud() -> void:
 if not is_instance_valid(hud): return
 var time := "%02d:%02d" % [GameState.clock_minutes / 60, GameState.clock_minutes % 60]
 var quest: Dictionary = GameState.quests.get("first_hunt", {"state":"inactive", "step":0})
 var hint := "E : interagir | J : attaquer | I : inventaire | Échap : pause"
 hud.text = "PV %d/%d   Endurance %d/%d   Astrea %s\nQuête : Première chasse — %s (%d/3)\n%s\n%s" % [int(player.hp), int(GameState.max_hp), int(player.stamina), int(player.max_stamina), time, str(quest.get("state", "inactive")), int(quest.get("step", 0)), dialogue_text, hint]
