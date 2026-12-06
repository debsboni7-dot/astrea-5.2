extends SceneTree

const SCENE_PATH := "res://game/world/test_astrea.tscn"
const OUTPUT_PATH := "res://artifacts/astrea-preview.png"
const SETTLE_FRAMES := 90

func _initialize() -> void:
    call_deferred("_capture")

func _capture() -> void:
    var packed_scene := load(SCENE_PATH) as PackedScene
    if packed_scene == null:
        push_error("Impossible de charger la scène : " + SCENE_PATH)
        quit(1)
        return

    var scene := packed_scene.instantiate()
    if scene == null:
        push_error("Impossible d'instancier la scène ASTREA.")
        quit(1)
        return

    root.add_child(scene)

    for frame in range(SETTLE_FRAMES):
        await process_frame

    var output_dir := ProjectSettings.globalize_path("res://artifacts")
    var mkdir_error := DirAccess.make_dir_recursive_absolute(output_dir)
    if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
        push_error("Impossible de créer le dossier artifacts. Code : " + str(mkdir_error))
        quit(1)
        return

    var image := root.get_texture().get_image()
    if image == null or image.is_empty():
        push_error("La capture d'écran est vide.")
        quit(1)
        return

    var save_error := image.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
    if save_error != OK:
        push_error("Échec de l'enregistrement PNG. Code : " + str(save_error))
        quit(1)
        return

    print("ASTREA_VISUAL_CAPTURE_OK: " + OUTPUT_PATH)
    quit(0)
