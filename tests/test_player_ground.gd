extends SceneTree

func _initialize() -> void:
 _run.call_deferred()

func _run() -> void:
 var packed: PackedScene = load("res://game/world/test_astrea.tscn")
 var world := packed.instantiate()
 root.add_child(world)
 await process_frame
 var player: CharacterBody3D = world.get_node("Player")
 for _frame in range(180):
  await physics_frame
 var ok := player.global_position.y >= 0.6 and player.is_on_floor()
 if ok:
  print("PASS : joueur posé sur le sol après 180 pas physiques (y=%.3f)" % player.global_position.y)
 else:
  printerr("ÉCHEC : collision sol, y=%.3f, au_sol=%s" % [player.global_position.y, player.is_on_floor()])
 quit(0 if ok else 1)
