extends Node
# États de quête lisibles et sauvegardés dans GameState.
func start_quest(id: String) -> void:
 GameState.quests[id] = {"state": "active", "progress": 0, "step": 0}
 EventBus.quest_updated.emit(id, "active")

func advance(id: String, amount: int = 1) -> void:
 if not GameState.quests.has(id) or GameState.quests[id].state != "active": return
 GameState.quests[id].progress += maxi(0, amount)
 EventBus.quest_updated.emit(id, "active")

func complete(id: String, xp_reward: int = 0) -> void:
 if not GameState.quests.has(id): return
 GameState.quests[id].state = "completed"
 GameState.quests[id].step = 3
 GameState.add_xp(xp_reward)
 EventBus.quest_updated.emit(id, "completed")
