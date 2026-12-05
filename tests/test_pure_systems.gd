extends Node
# Suite headless autonome avec compteur et code de sortie exploitable par CI.
var passed := 0
var failed := 0
func _ready() -> void:
	_test_inventory()
	_test_damage_and_reactions()
	_test_quest()
	_test_save_roundtrip()
	print("Résultat des tests : %d réussis, %d échoués, %d au total" % [passed, failed, passed + failed])
	get_tree().quit(1 if failed > 0 else 0)

func _test_inventory() -> void:
	var items: Array = InventorySystem.add([], "potion", 105, 99)
	_check(items.size() == 2 and items[0].count == 99 and items[1].count == 6, "inventaire : création et plafond des piles")
	InventorySystem.add(items, "potion", 1, 99)
	_check(items[1].count == 7, "inventaire : fusion d’une pile existante")

func _test_damage_and_reactions() -> void:
	_check(is_equal_approx(CombatSystem.apply_damage(100, 25, 5), 80), "combat : calcul des dégâts et défense")
	_check(is_equal_approx(CombatSystem.apply_damage(10, 99), 0), "combat : points de vie bornés à zéro")
	_check(CombatSystem.reaction("fire", "ice", {"fire+ice": "melt"}) == "melt", "éléments : réaction feu-glace")

func _test_quest() -> void:
	QuestManager.start_quest("test_quest")
	QuestManager.advance("test_quest", 2)
	_check(GameState.quests.test_quest.progress == 2, "quête : démarrage et progression")
	QuestManager.complete("test_quest", 20)
	_check(GameState.quests.test_quest.state == "completed", "quête : achèvement")

func _test_save_roundtrip() -> void:
	GameState.inventory = [{"id": "herb", "count": 3}]
	GameState.chests = {"chest_test": true}
	GameState.xp = 42
	var path := "user://test_roundtrip.json"
	_check(SaveManager.save_game(path), "sauvegarde : écriture JSON")
	GameState.inventory.clear()
	GameState.chests.clear()
	GameState.xp = 0
	_check(SaveManager.load_game(path), "sauvegarde : lecture JSON")
	_check(GameState.inventory.size() == 1 and GameState.inventory[0].count == 3 and GameState.chests.chest_test and GameState.xp == 42, "sauvegarde : aller-retour d’état")

func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("PASS : ", label)
	else:
		failed += 1
		printerr("ÉCHEC : ", label)
