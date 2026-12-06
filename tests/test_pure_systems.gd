extends Node
var passed := 0
var failed := 0
func _ready() -> void:
 _test_mobile_joystick()
 _test_inventory()
 _test_equipment()
 _test_damage_and_reactions()
 _test_quest()
 _test_save_roundtrip()
 _test_npc_dialogue_and_routine()
 _test_enemy_state_damage()
 _test_chest_persistence()
 _test_playable_quest_flow()
 print("Résultat des tests : %d réussis, %d échoués, %d au total" % [passed, failed, passed + failed])
 get_tree().quit(1 if failed > 0 else 0)
func _test_mobile_joystick() -> void:
 var vector := MobileControls.new().calculate_joystick_vector(Vector2.ZERO, Vector2(45, -45), 90.0)
 _check(vector.distance_to(Vector2(0.5, -0.5)) < 0.001, "mobile : vecteur joystick proportionnel")
 var capped := MobileControls.new().calculate_joystick_vector(Vector2.ZERO, Vector2(180, 0), 90.0)
 _check(capped == Vector2.RIGHT, "mobile : joystick plafonné au rayon")
 _check(MobileControls.new().calculate_joystick_vector(Vector2.ZERO, Vector2.ONE, 0.0) == Vector2.ZERO, "mobile : rayon nul sans mouvement")

func _test_inventory() -> void:
 var items: Array = InventorySystem.add([], "potion", 105, 99)
 _check(items.size() == 2 and items[0].count == 99 and items[1].count == 6, "inventaire : piles")
 InventorySystem.add(items, "potion", 1, 99)
 _check(items[1].count == 7, "inventaire : fusion de pile")

func _test_equipment() -> void:
 var items: Array = [{"id":"epee_essai", "count":1}, {"id":"armure_cuir", "count":1}]
 var equipment := {"weapon":"", "armor":""}
 _check(InventorySystem.equip(items, equipment, "epee_essai"), "équipement : lame équipée")
 _check(items.size() == 1 and equipment.weapon == "epee_essai", "équipement : retrait du sac")
 _check(is_equal_approx(20.0 + InventorySystem.equipment_stat(equipment, "attack"), 32.0), "équipement : bonus d’attaque")
 _check(is_equal_approx(CombatSystem.apply_damage(100, 20, InventorySystem.equipment_stat({"weapon":"", "armor":"armure_cuir"}, "defense")), 86), "équipement : défense appliquée aux dégâts")
 _check(InventorySystem.unequip(items, equipment, "weapon") and items.size() == 2, "équipement : retrait restaure l’objet")
 _check(not InventorySystem.equip(items, equipment, "objet_inconnu"), "équipement : refuse objet sans emplacement")

func _test_damage_and_reactions() -> void:
 _check(is_equal_approx(CombatSystem.apply_damage(100, 25, 5), 80), "combat : défense")
 _check(is_equal_approx(CombatSystem.apply_damage(10, 99), 0), "combat : bornes PV")
 _check(CombatSystem.reaction("fire", "ice", {"fire+ice": "melt"}) == "melt", "éléments : réaction")
func _test_quest() -> void:
 QuestManager.start_quest("test_quest")
 QuestManager.advance("test_quest", 2)
 _check(GameState.quests.test_quest.progress == 2, "quête : progression")
 QuestManager.complete("test_quest", 20)
 _check(GameState.quests.test_quest.state == "completed", "quête : achèvement")
func _test_save_roundtrip() -> void:
 GameState.inventory = [{"id":"herb", "count":3}]
 GameState.chests = {"chest_test":true}
 GameState.xp = 42
 var path := "user://test_roundtrip.json"
 _check(SaveManager.save_game(path), "sauvegarde : écriture")
 GameState.inventory.clear(); GameState.chests.clear(); GameState.xp = 0
 _check(SaveManager.load_game(path), "sauvegarde : lecture")
 _check(GameState.inventory.size() == 1 and GameState.inventory[0].count == 3 and GameState.chests.chest_test and GameState.xp == 42, "sauvegarde : aller-retour")
func _test_npc_dialogue_and_routine() -> void:
 var npc := AstreaNPC.new(); add_child(npc)
 _check(npc.routine_activity(480) == "village_square", "NPC : routine jour JSON")
 _check(npc.routine_activity(1320) == "home", "NPC : routine nuit JSON")
 npc.update_schedule(480)
 _check(npc.current_activity == "village_square" and npc.schedule_target == Vector3(0, 0, -3), "NPC : destination place du village")
 npc.update_schedule(1320)
 _check(npc.current_activity == "home" and npc.schedule_target == Vector3(12, 0, -15), "NPC : destination maison la nuit")
 var emitted: Array = []
 npc.dialogue_line.connect(func(speaker: String, text: String, choices: Array): emitted.append({"speaker":speaker, "text":text, "choices":choices}))
 npc.interact(); _check(npc.dialogue.has("nodes") and npc.dialogue.get("start") == "hello", "dialogue : chargement JSON")
 _check(npc.in_dialogue and npc.node_id == "hello" and not emitted.is_empty() and emitted[0].text.contains("Bienvenue"), "NPC : interaction et première réplique")
 npc.choose(1); _check(npc.node_id == "farewell" and not npc.in_dialogue and emitted.size() == 2, "dialogue : avancer et terminer")
 npc.queue_free()
func _test_enemy_state_damage() -> void:
 var enemy := AstreaEnemy.new(); add_child(enemy)
 enemy.take_damage(15, "fire"); _check(is_equal_approx(enemy.health, 25), "ennemi : dégâts CombatSystem")
 enemy.take_damage(99, "ice"); _check(not enemy.alive and enemy.health == 0, "ennemi : mort à zéro PV")
 enemy.queue_free()
func _test_chest_persistence() -> void:
 GameState.chests.erase("test_persistent"); GameState.inventory.clear()
 var chest := PersistentChest.new(); chest.chest_id = "test_persistent"; chest.contents = [{"id":"herbe_astrea", "count":2}]; add_child(chest)
 _check(chest.interact(), "coffre : ouverture")
 _check(not chest.interact() and GameState.inventory.size() == 1 and GameState.inventory[0].count == 2, "coffre : butin non dupliqué")
 var path := "user://test_chest_roundtrip.json"; _check(SaveManager.save_game(path), "coffre : sauvegarde")
 GameState.chests.erase("test_persistent"); _check(SaveManager.load_game(path), "coffre : chargement")
 var restored := PersistentChest.new(); restored.chest_id = "test_persistent"; add_child(restored)
 _check(restored.is_open and not restored.interact(), "coffre : ouvert après rechargement")
 chest.queue_free(); restored.queue_free()
func _test_playable_quest_flow() -> void:
 GameState.inventory.clear(); GameState.chests.erase("first_hunt_chest"); GameState.quests.erase("first_hunt")
 var npc := AstreaNPC.new(); add_child(npc); npc.interact(); npc.choose(0)
 _check(GameState.quests.first_hunt.step == 1, "quête : départ dialogue")
 var enemy := AstreaEnemy.new(); add_child(enemy); enemy.take_damage(99)
 _check(GameState.quests.first_hunt.step == 2, "quête : ennemi vaincu")
 var chest := PersistentChest.new(); add_child(chest); chest.interact()
 _check(GameState.quests.first_hunt.step == 3 and GameState.inventory.size() == 1, "quête : coffre et butin")
 npc.interact()
 _check(GameState.quests.first_hunt.state == "completed" and GameState.inventory.size() == 1 and GameState.inventory[0].count == 3, "quête : récompense de remise")
 npc.queue_free(); enemy.queue_free(); chest.queue_free()
func _check(condition: bool, label: String) -> void:
 if condition:
  passed += 1; print("PASS : ", label)
 else:
  failed += 1; printerr("ÉCHEC : ", label)
