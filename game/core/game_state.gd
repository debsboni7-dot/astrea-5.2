extends Node
# État de partie partagé et sérialisable.
var level := 1
var xp := 0
var inventory: Array[Dictionary] = []
var equipment := {"weapon": "", "armor": ""}
var quests: Dictionary = {}
var chests: Dictionary = {}
var player_hp := 100.0
var max_hp := 100.0
var clock_minutes := 8 * 60
var dialogue_open := false

func add_xp(amount: int) -> void:
	xp += maxi(0, amount)
	while xp >= level * 100:
		xp -= level * 100
		level += 1

func to_dict() -> Dictionary:
	return {"level": level, "xp": xp, "inventory": inventory, "equipment": equipment, "quests": quests, "chests": chests, "player_hp": player_hp, "max_hp": max_hp, "clock_minutes": clock_minutes}

func from_dict(data: Dictionary) -> void:
	level = int(data.get("level", 1))
	xp = int(data.get("xp", 0))
	inventory.clear()
	for entry in data.get("inventory", []):
		if entry is Dictionary:
			inventory.append(entry.duplicate(true))
	equipment = data.get("equipment", {"weapon": "", "armor": ""})
	quests = data.get("quests", {})
	chests = data.get("chests", {})
	player_hp = float(data.get("player_hp", 100.0))
	max_hp = float(data.get("max_hp", 100.0))
	clock_minutes = int(data.get("clock_minutes", 480))
