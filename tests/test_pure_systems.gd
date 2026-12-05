extends SceneTree
# Lanceur de tests sans framework externe.
var passed := 0
var failed := 0
func _initialize() -> void:
	_check(InventorySystem.add([], "potion", 5)[0].count == 5, "pile inventaire")
	var before := CombatSystem.apply_damage(100, 25, 5)
	_check(before == 80, "pipeline de dégâts")
	_check(CombatSystem.reaction("fire", "ice", {"fire+ice":"melt"}) == "melt", "réaction élémentaire")
	var quests := {"q":{"state":"active","progress":0}}
	quests.q.progress += 1
	_check(quests.q.progress == 1, "progression quête")
	print("Tests: %d réussis, %d échoués" % [passed, failed])
	quit(1 if failed else 0)
func _check(condition: bool, label: String) -> void:
	if condition: passed += 1; print("PASS: ", label)
	else: failed += 1; printerr("FAIL: ", label)
