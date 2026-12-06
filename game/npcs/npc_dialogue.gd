extends Node3D
class_name AstreaNPC
signal dialogue_line(speaker: String, text: String, choices: Array)
@export var speaker_name := "Astrea"
@export var npc_id := "guide_astrea"
@export var dialogue_path := "res://data/dialogue.json"
var dialogue: Dictionary = {}
var node_id := ""
var in_dialogue := false
var schedule_target := Vector3.ZERO
var current_activity := "idle"
var _routine_initialized := false

func _ready() -> void:
 dialogue = DataDB.load_json(dialogue_path)

func routine_activity(minutes: int) -> String:
 var schedule: Array = DataDB.load_json("res://data/npcs/routine.json").get("schedule", [])
 var hour := int(minutes / 60) % 24
 for slot in schedule:
  var start := int(slot.get("from", 0)); var finish := int(slot.get("to", 0))
  if (start <= finish and hour >= start and hour < finish) or (start > finish and (hour >= start or hour < finish)):
   return str(slot.get("activity", "idle"))
 return "idle"

func schedule_position(activity: String) -> Vector3:
 match activity:
  "village_square": return Vector3(0, 0, -3)
  "home": return Vector3(12, 0, -15)
  _: return Vector3.ZERO

func update_schedule(minutes: int) -> void:
 current_activity = routine_activity(minutes)
 schedule_target = schedule_position(current_activity)
 _routine_initialized = true

func _process(delta: float) -> void:
 if not _routine_initialized:
  update_schedule(GameState.clock_minutes)
 var target := schedule_target
 target.y = global_position.y
 global_position = global_position.move_toward(target, 1.8 * delta)

func interact() -> void:
 var quest: Dictionary = GameState.quests.get("first_hunt", {})
 if quest.get("state", "") == "active" and int(quest.get("step", 0)) >= 3:
  QuestManager.complete("first_hunt", 50)
  InventorySystem.add(GameState.inventory, "herbe_astrea", 2, 20)
  _emit_line("Excellent work. Take these herbs as your reward.", [])
  return
 if quest.get("state", "") != "active":
  QuestManager.start_quest("first_hunt")
  GameState.quests.first_hunt.step = 1
 in_dialogue = true
 node_id = str(dialogue.get("start", ""))
 _show_node()

func choose(index: int) -> void:
 if not in_dialogue: return
 var n: Dictionary = dialogue.get("nodes", {}).get(node_id, {})
 var choices: Array = n.get("choices", [])
 if index < 0 or index >= choices.size(): return
 node_id = str(choices[index].get("next", ""))
 _show_node()

func _show_node() -> void:
 var n: Dictionary = dialogue.get("nodes", {}).get(node_id, {})
 if n.is_empty(): in_dialogue = false; return
 _emit_line(str(n.get("text", "")), n.get("choices", []))
 if bool(n.get("end", false)): in_dialogue = false

func _emit_line(text: String, choices: Array) -> void:
 dialogue_line.emit(speaker_name, text, choices)
