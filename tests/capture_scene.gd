extends SceneTree

func _initialize() -> void:
 call_deferred("_capture")

func _capture() -> void:
 var packed := load("res://game/world/test_astrea.tscn") as PackedScene
 var scene := packed.instantiate()
 root.add_child(scene)
 var camera := Camera3D.new()
 camera.position = Vector3(12, 9, 16)
 camera.look_at(Vector3(2, 0, -5), Vector3.UP)
 camera.current = true
 scene.add_child(camera)
 for frame in range(30):
  await process_frame
 var image := root.get_texture().get_image()
 if image == null or image.is_empty():
  push_error("Capture viewport vide")
  quit(1)
  return
 var path := "/mnt/user-data/outputs/astrea-preview.png"
 var result := image.save_png(path)
 print("ASTREA_CAPTURE=%s size=%dx%d err=%d" % [path, image.get_width(), image.get_height(), result])
 quit(0 if result == OK else 1)
