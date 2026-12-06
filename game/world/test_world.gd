extends Node3D

var hud: Label
var pause_layer: Control
var player: CharacterBody3D
var npc: AstreaNPC
var chest: PersistentChest
var enemy: AstreaEnemy
var dialogue_layer: PanelContainer
var dialogue_speaker: Label
var dialogue_body: Label
var dialogue_choices: VBoxContainer
var inventory_layer: PanelContainer
var inventory_list: VBoxContainer
var inventory_description: Label
var dialogue_text := ""
var dialogue_choice_data: Array = []
var dialogue_selection := 0
var inventory_selection := 0
var clock_seconds := 0.0
var mobile_controls: CanvasLayer
var inventory_close_button: Button
var pause_status: Label
var pause_button: Button

func _ready() -> void:
 player = get_node("Player")
 var controls_script := load("res://game/ui/mobile_controls.gd")
 mobile_controls = CanvasLayer.new()
 mobile_controls.set_script(controls_script)
 add_child(mobile_controls)
 mobile_controls.player = player
 npc = AstreaNPC.new()
 npc.name = "GuideNPC"
 npc.position = Vector3(0, 0, -3)
 add_child(npc)
 npc.update_schedule(GameState.clock_minutes)
 _add_character_visual(npc, Color(0.86, 0.45, 0.62), Color(0.95, 0.79, 0.67))
 npc.dialogue_line.connect(_on_dialogue_line)
 enemy = AstreaEnemy.new()
 enemy.name = "TrainingEnemy"
 enemy.position = Vector3(0, 0.85, 5)
 enemy.target_path = NodePath("../Player")
 enemy.add_to_group("enemies")
 add_child(enemy)
 _add_character_visual(enemy, Color(0.48, 0.30, 0.24), Color(0.79, 0.56, 0.37))
 chest = PersistentChest.new()
 chest.name = "QuestChest"
 chest.position = Vector3(2, 0.55, 3)
 add_child(chest)
 _add_chest_visual(chest)
 _build_interface()
 _refresh_hud()

func _add_character_visual(character: Node3D, outfit: Color, skin: Color) -> void:
 var body := MeshInstance3D.new()
 var body_mesh := CapsuleMesh.new()
 body_mesh.radius = 0.38
 body_mesh.height = 1.55
 var material := StandardMaterial3D.new()
 material.albedo_color = outfit
 material.roughness = 0.85
 body_mesh.material = material
 body.mesh = body_mesh
 body.position = Vector3(0, 0.78, 0)
 character.add_child(body)
 var head := MeshInstance3D.new()
 var head_mesh := SphereMesh.new()
 head_mesh.radius = 0.25
 head_mesh.height = 0.5
 var head_material := StandardMaterial3D.new()
 head_material.albedo_color = skin
 head_mesh.material = head_material
 head.mesh = head_mesh
 head.position = Vector3(0, 1.72, 0)
 character.add_child(head)

func _add_chest_visual(target: Node3D) -> void:
 var box := MeshInstance3D.new()
 var mesh := BoxMesh.new()
 mesh.size = Vector3(1.1, 0.75, 0.75)
 var material := StandardMaterial3D.new()
 material.albedo_color = Color(0.43, 0.22, 0.12)
 material.roughness = 0.75
 mesh.material = material
 box.mesh = mesh
 target.add_child(box)
 var lid := MeshInstance3D.new()
 var lid_mesh := BoxMesh.new()
 lid_mesh.size = Vector3(1.16, 0.12, 0.8)
 var lid_material := StandardMaterial3D.new()
 lid_material.albedo_color = Color(0.72, 0.49, 0.23)
 lid_mesh.material = lid_material
 lid.mesh = lid_mesh
 lid.position.y = 0.42
 target.add_child(lid)

func _build_interface() -> void:
 var canvas := CanvasLayer.new()
 canvas.process_mode = Node.PROCESS_MODE_ALWAYS
 add_child(canvas)
 var hud_panel := PanelContainer.new()
 hud_panel.name = "HUDPanel"
 hud_panel.anchor_right = 0.70
 hud_panel.offset_left = 14
 hud_panel.offset_top = 14
 hud_panel.offset_right = -8
 hud_panel.offset_bottom = 142
 var hud_style := StyleBoxFlat.new()
 hud_style.bg_color = Color(0.055, 0.085, 0.11, 0.82)
 hud_style.border_color = Color(0.62, 0.78, 0.76, 0.72)
 hud_style.set_border_width_all(1)
 hud_style.set_corner_radius_all(8)
 hud_style.content_margin_left = 12
 hud_style.content_margin_right = 12
 hud_style.content_margin_top = 8
 hud_style.content_margin_bottom = 8
 hud_panel.add_theme_stylebox_override("panel", hud_style)
 canvas.add_child(hud_panel)
 hud = Label.new()
 hud.name = "HUDText"
 hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 hud.add_theme_font_size_override("font_size", 17)
 hud.add_theme_color_override("font_color", Color(0.96, 0.98, 0.96))
 hud_panel.add_child(hud)

 dialogue_layer = PanelContainer.new()
 dialogue_layer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
 dialogue_layer.offset_top = -230
 dialogue_layer.offset_bottom = -24
 dialogue_layer.offset_left = 60
 dialogue_layer.offset_right = -60
 dialogue_layer.custom_minimum_size.y = 206
 var dialogue_column := VBoxContainer.new()
 dialogue_layer.add_child(dialogue_column)
 dialogue_speaker = Label.new()
 dialogue_speaker.add_theme_font_size_override("font_size", 23)
 dialogue_column.add_child(dialogue_speaker)
 dialogue_body = Label.new()
 dialogue_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 dialogue_column.add_child(dialogue_body)
 dialogue_choices = VBoxContainer.new()
 dialogue_column.add_child(dialogue_choices)
 canvas.add_child(dialogue_layer)
 dialogue_layer.hide()

 inventory_layer = PanelContainer.new()
 inventory_layer.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 inventory_layer.position = Vector2(-230, -220)
 inventory_layer.custom_minimum_size = Vector2(460, 440)
 var inventory_column := VBoxContainer.new()
 inventory_layer.add_child(inventory_column)
 var inventory_title := Label.new()
 inventory_title.text = "Inventaire — toucher un objet pour équiper / retirer"
 inventory_title.add_theme_font_size_override("font_size", 22)
 inventory_column.add_child(inventory_title)
 inventory_close_button = Button.new()
 inventory_close_button.text = "Fermer l’inventaire"
 inventory_close_button.custom_minimum_size.y = 48
 inventory_close_button.pressed.connect(func(): inventory_layer.hide())
 inventory_column.add_child(inventory_close_button)
 inventory_list = VBoxContainer.new()
 inventory_column.add_child(inventory_list)
 inventory_description = Label.new()
 inventory_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 inventory_column.add_child(inventory_description)
 var inventory_hint := Label.new()
 inventory_hint.text = "I : fermer | ↑/↓ : sélectionner"
 inventory_column.add_child(inventory_hint)
 canvas.add_child(inventory_layer)
 inventory_layer.hide()

 pause_layer = PanelContainer.new()
 pause_layer.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 pause_layer.custom_minimum_size = Vector2(340, 260)
 var column := VBoxContainer.new()
 pause_layer.add_child(column)
 var title := Label.new()
 title.text = "Pause — ASTREA"
 column.add_child(title)
 pause_status = Label.new()
 pause_status.text = ""
 column.add_child(pause_status)
 var save_button := Button.new()
 save_button.text = "Sauvegarder"
 save_button.pressed.connect(_save)
 column.add_child(save_button)
 var load_button := Button.new()
 load_button.text = "Charger"
 load_button.pressed.connect(_load)
 column.add_child(load_button)
 var resume_button := Button.new()
 pause_button = resume_button
 resume_button.text = "Reprendre"
 resume_button.pressed.connect(_toggle_pause)
 column.add_child(resume_button)
 for action_button in [save_button, load_button, resume_button]:
  action_button.custom_minimum_size.y = 48
 canvas.add_child(pause_layer)
 pause_layer.hide()

func _process(delta: float) -> void:
 clock_seconds += delta
 if clock_seconds >= 5.0:
  clock_seconds -= 5.0
  GameState.clock_minutes = (GameState.clock_minutes + 10) % 1440
  npc.update_schedule(GameState.clock_minutes)
  _refresh_hud()

func _unhandled_input(event: InputEvent) -> void:
 if event.is_action_pressed("pause"):
  if GameState.dialogue_open:
   _close_dialogue()
  else:
   _toggle_pause()
  get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed("inventory"):
  if inventory_layer.visible:
   inventory_layer.hide()
  else:
   inventory_selection = 0
   _refresh_inventory()
   inventory_layer.show()
  get_viewport().set_input_as_handled()
  return
 if inventory_layer.visible:
  if event.is_action_pressed("ui_up"):
   inventory_selection = maxi(0, inventory_selection - 1)
   _refresh_inventory()
  elif event.is_action_pressed("ui_down"):
   inventory_selection = mini(GameState.inventory.size(), inventory_selection + 1)
   _refresh_inventory()
  elif event.is_action_pressed("equip"):
   _toggle_selected_equipment()
  get_viewport().set_input_as_handled()
  return
 if GameState.dialogue_open:
  if event.is_action_pressed("ui_up"):
   dialogue_selection = posmod(dialogue_selection - 1, maxi(1, dialogue_choice_data.size()))
   _refresh_dialogue_choices()
  elif event.is_action_pressed("ui_down"):
   dialogue_selection = posmod(dialogue_selection + 1, maxi(1, dialogue_choice_data.size()))
   _refresh_dialogue_choices()
  elif event.is_action_pressed("ui_confirm") or event.is_action_pressed("interact"):
   if not dialogue_choice_data.is_empty():
    npc.choose(dialogue_selection)
   else:
    _close_dialogue()
   get_viewport().set_input_as_handled()
  return
 if event.is_action_pressed("interact"):
  _interact_nearest()
  get_viewport().set_input_as_handled()
 elif event.is_action_pressed("attack"):
  _refresh_hud()

func _interact_nearest() -> void:
 var nearest: Node3D = null
 var best := 3.5
 for candidate in [npc, chest]:
  var distance := player.global_position.distance_to(candidate.global_position)
  if distance < best:
   nearest = candidate
   best = distance
 if nearest == npc:
  if npc.in_dialogue:
   if not dialogue_choice_data.is_empty():
    npc.choose(dialogue_selection)
  else:
   npc.interact()
 elif nearest == chest:
  chest.interact()
  _refresh_inventory()
 _refresh_hud()

func _on_dialogue_line(speaker: String, text: String, choices: Array) -> void:
 dialogue_speaker.text = speaker
 dialogue_body.text = text
 dialogue_choice_data = choices
 dialogue_selection = 0
 GameState.dialogue_open = true
 dialogue_layer.visible = true
 _refresh_dialogue_choices()
 _refresh_hud()

func _refresh_dialogue_choices() -> void:
 for child in dialogue_choices.get_children():
  dialogue_choices.remove_child(child)
  child.queue_free()
 for index in range(dialogue_choice_data.size()):
  var choice: Dictionary = dialogue_choice_data[index]
  var button := Button.new()
  button.text = ("▶ " if index == dialogue_selection else "  ") + str(choice.get("text", "Continuer"))
  button.focus_mode = Control.FOCUS_NONE
  button.custom_minimum_size.y = 44
  button.pressed.connect(_choose_dialogue.bind(index))
  dialogue_choices.add_child(button)

func _choose_dialogue(index: int) -> void:
 dialogue_selection = index
 npc.choose(index)

func _close_dialogue() -> void:
 GameState.dialogue_open = false
 dialogue_layer.hide()
 dialogue_choice_data.clear()

func _refresh_inventory() -> void:
 if not is_instance_valid(inventory_list):
  return
 for child in inventory_list.get_children():
  inventory_list.remove_child(child)
  child.queue_free()
 var rows: Array[Dictionary] = []
 for entry in GameState.inventory:
  rows.append(entry)
 var weapon_id := str(GameState.equipment.get("weapon", ""))
 var armor_id := str(GameState.equipment.get("armor", ""))
 for slot in ["weapon", "armor"]:
  var item_id := str(GameState.equipment.get(slot, ""))
  if not item_id.is_empty() and not _inventory_contains(item_id):
   rows.append({"id": item_id, "count": 0, "equipped": true})
 inventory_selection = clampi(inventory_selection, 0, rows.size())
 for index in range(rows.size()):
  var row: Dictionary = rows[index]
  var item_id := str(row.get("id", ""))
  var definition := InventorySystem.definition(item_id)
  var equipped := item_id == weapon_id or item_id == armor_id
  var item_button := Button.new()
  item_button.text = ("▶ " if index == inventory_selection else "  ") + str(definition.get("name", item_id)) + (" [équipé]" if equipped else " ×%d" % int(row.get("count", 0)))
  item_button.custom_minimum_size.y = 44
  item_button.pressed.connect(_select_inventory_item.bind(index))
  inventory_list.add_child(item_button)
 if rows.is_empty():
  var empty_label := Label.new()
  empty_label.text = "Aucun objet"
  inventory_list.add_child(empty_label)
 if inventory_selection < rows.size():
  var selected_id := str(rows[inventory_selection].get("id", ""))
  var detail := InventorySystem.definition(selected_id)
  inventory_description.text = str(detail.get("description", ""))
  if selected_id == weapon_id or selected_id == armor_id:
   inventory_description.text += "\nÉquipement actif"
 else:
  inventory_description.text = "Équipement : %s / %s" % [weapon_id if not weapon_id.is_empty() else "aucun", armor_id if not armor_id.is_empty() else "aucune"]

func _inventory_contains(item_id: String) -> bool:
 for item in GameState.inventory:
  if str(item.get("id", "")) == item_id and int(item.get("count", 0)) > 0:
   return true
 return false

func _select_inventory_item(index: int) -> void:
 inventory_selection = index
 _toggle_selected_equipment()

func _toggle_selected_equipment() -> void:
 var rows: Array[Dictionary] = []
 for entry in GameState.inventory:
  rows.append(entry)
 for slot in ["weapon", "armor"]:
  var item_id := str(GameState.equipment.get(slot, ""))
  if not item_id.is_empty() and not _inventory_contains(item_id):
   rows.append({"id": item_id, "count": 0, "equipped": true})
 if inventory_selection < rows.size():
  var item_id := str(rows[inventory_selection].get("id", ""))
  var item_type := str(InventorySystem.definition(item_id).get("type", ""))
  if item_id == str(GameState.equipment.get(item_type, "")):
   InventorySystem.unequip(GameState.inventory, GameState.equipment, item_type)
  else:
   InventorySystem.equip(GameState.inventory, GameState.equipment, item_id)
 _refresh_inventory()
 _refresh_hud()

func _toggle_pause() -> void:
 get_tree().paused = not get_tree().paused
 pause_layer.visible = get_tree().paused
 if get_tree().paused:
  mobile_controls.visible = false
 else:
  mobile_controls.visible = true
 if get_tree().paused:
  pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS

func _on_mobile_button(action: String) -> void:
 if action == "pause":
  _toggle_pause()
 elif action == "inventory":
  if inventory_layer.visible: inventory_layer.hide()
  else: inventory_selection = 0; _refresh_inventory(); inventory_layer.show()
 elif action == "interact":
  _interact_nearest()
 elif action == "attack":
  var target := get_tree().get_first_node_in_group("enemies")
  if target != null and player.global_position.distance_to(target.global_position) < 3.0:
   target.take_damage(player.attack_damage(), "physical")
  _refresh_hud()
 elif action in ["jump", "dodge"]:
  Input.action_press(action)

func _save() -> void:
 pause_status.text = "Partie sauvegardée." if SaveManager.save_game() else "Échec de sauvegarde."

func _load() -> void:
 var loaded := SaveManager.load_game()
 pause_status.text = "Partie chargée." if loaded else "Aucune sauvegarde valide."
 if loaded:
  player.hp = GameState.player_hp
  npc.update_schedule(GameState.clock_minutes)
  _refresh_inventory()
  _refresh_hud()

func _refresh_hud() -> void:
 if not is_instance_valid(hud) or not is_instance_valid(player):
  return
 var time := "%02d:%02d" % [GameState.clock_minutes / 60, GameState.clock_minutes % 60]
 var quest: Dictionary = GameState.quests.get("first_hunt", {"state": "inactive", "step": 0})
 var hint := "Joystick : déplacement | Glisser à droite : caméra | E : interagir | J : attaquer | I : inventaire | Échap : pause"
 hud.text = "PV %d/%d   Défense %d   Attaque %d   Endurance %d/%d   Astrea %s\nQuête : Première chasse — %s (%d/3)\n%s" % [int(player.hp), int(GameState.max_hp), int(player.defense_rating()), int(player.attack_damage()), int(player.stamina), int(player.max_stamina), time, str(quest.get("state", "inactive")), int(quest.get("step", 0)), hint]
