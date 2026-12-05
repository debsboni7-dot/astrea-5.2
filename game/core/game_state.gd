extends Node
# État de partie partagé et sérialisable.
var level := 1
var xp := 0
var inventory: Array[Dictionary] = []
var equipment := {"weapon": "", "armor": ""}
var quests: Dictionary = {}
var chests: Dictionary = {}

func add_xp(amount: int) -> void:
	xp += maxi(0, amount)
	while xp >= level * 100:
		xp -= level * 100
		level += 1

func to_dict() -> Dictionary:
	return {"level": level, "xp": xp, "inventory": inventory, "equipment": equipment, "quests": quests, "chests": chests}

func from_dict(data: Dictionary) -> void:
	level = int(data.get("level", 1)); xp = int(data.get("xp", 0))
	inventory = data.get("inventory", [])
	equipment = data.get("equipment", {"weapon": "", "armor": ""})
	quests = data.get("quests", {}); chests = data.get("chests", {})
