extends Node3D
class_name PersistentChest
@export var chest_id := "first_hunt_chest"
@export var contents: Array[Dictionary] = [{"id":"herbe_astrea", "count":1}]
var is_open := false

func _ready() -> void:
 is_open = bool(GameState.chests.get(chest_id, false))

func interact() -> bool:
 if is_open: return false
 is_open = true
 GameState.chests[chest_id] = true
 for item in contents:
  var definition := _item_definition(str(item.get("id", "")))
  InventorySystem.add(GameState.inventory, str(item.get("id", "")), int(item.get("count", 1)), int(definition.get("stack", 99)))
 var quest: Dictionary = GameState.quests.get("first_hunt", {})
 if quest.get("state", "") == "active" and int(quest.get("step", 0)) == 2:
  quest.step = 3
 return true

func _item_definition(item_id: String) -> Dictionary:
 for entry in DataDB.load_json("res://data/items/items.json").get("items", []):
  if str(entry.get("id", "")) == item_id: return entry
 return {}
