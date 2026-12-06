extends CanvasLayer
class_name MobileControls

@export var show_on_desktop := false
var joystick_id := -1
var joystick_origin := Vector2.ZERO
var camera_touch_id := -1
var camera_last := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var sprint_toggle := false
var player: CharacterBody3D

func _ready() -> void:
 for action in ["move_left", "move_right", "move_forward", "move_back", "attack", "interact", "jump", "dodge", "sprint", "inventory", "pause", "equip"]:
  if not InputMap.has_action(action):
   InputMap.add_action(action)
 visible = show_on_desktop or bool(ProjectSettings.get_setting("astrea/mobile/show_controls_on_desktop", false)) or DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
 _build_controls()

func _build_controls() -> void:
 var root := Control.new()
 root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(root)
 var stick_base := Panel.new()
 stick_base.name = "Virtual Joystick Zone"
 stick_base.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 stick_base.position = Vector2(28, -196)
 stick_base.size = Vector2(156, 156)
 stick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
 var stick_style := StyleBoxFlat.new()
 stick_style.bg_color = Color(0.13, 0.20, 0.22, 0.22)
 stick_style.border_color = Color(0.88, 0.92, 0.86, 0.55)
 stick_style.set_border_width_all(2)
 stick_style.set_corner_radius_all(78)
 stick_base.add_theme_stylebox_override("panel", stick_style)
 root.add_child(stick_base)
 var stick_center := Label.new()
 stick_center.text = "◉"
 stick_center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 stick_center.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 stick_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 stick_center.add_theme_font_size_override("font_size", 45)
 stick_center.add_theme_color_override("font_color", Color(0.92, 0.95, 0.88, 0.74))
 stick_base.add_child(stick_center)
 var buttons := [
  {"label":"Attack", "action":"attack", "pos":Vector2(-198,-376)},
  {"label":"Interact", "action":"interact", "pos":Vector2(-198,-322)},
  {"label":"Jump", "action":"jump", "pos":Vector2(-198,-268)},
  {"label":"Dodge", "action":"dodge", "pos":Vector2(-198,-214)},
  {"label":"Sprint", "action":"sprint", "pos":Vector2(-198,-160)},
  {"label":"Inventory", "action":"inventory", "pos":Vector2(-198,-106)},
  {"label":"Pause", "action":"pause", "pos":Vector2(-198,-52)},
 ]
 for data in buttons:
  var button := Button.new()
  button.text = data.label
  button.size = Vector2(178, 48)
  button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_KEEP_SIZE)
  button.position = data.pos
  button.focus_mode = Control.FOCUS_NONE
  button.modulate = Color(1, 1, 1, 0.84)
  if data.action == "sprint":
   button.pressed.connect(_toggle_sprint)
  else:
   button.button_down.connect(_press.bind(data.action))
   button.button_up.connect(_release.bind(data.action))
  root.add_child(button)
 var hint := Label.new()
 hint.text = "Left: move  ·  Right: camera"
 hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 hint.position = Vector2(24, -28)
 root.add_child(hint)

func _press(action: String) -> void:
 Input.action_press(action)

func _toggle_sprint() -> void:
 sprint_toggle = not sprint_toggle
 if sprint_toggle:
  Input.action_press("sprint")
 else:
  Input.action_release("sprint")

func _release(action: String) -> void:
 Input.action_release(action)

func _input(event: InputEvent) -> void:
 if not visible:
  return
 if event is InputEventScreenTouch:
  if event.pressed:
   if event.position.x < get_viewport().get_visible_rect().size.x * 0.46 and joystick_id == -1:
    joystick_id = event.index
    joystick_origin = event.position
   elif event.position.y < get_viewport().get_visible_rect().size.y * 0.55:
    camera_touch_id = event.index
    camera_last = event.position
  else:
   if event.index == joystick_id:
    joystick_id = -1
    joystick_vector = Vector2.ZERO
    _release_movement()
   if event.index == camera_touch_id:
    camera_touch_id = -1
 elif event is InputEventScreenDrag:
  if event.index == joystick_id:
   joystick_vector = calculate_joystick_vector(joystick_origin, event.position, 90.0)
   _update_movement()
  elif event.index == camera_touch_id:
   var motion: Vector2 = event.position - camera_last
   camera_last = event.position
   if is_instance_valid(player):
    player.rotate_y(-motion.x * 0.006)
    var pivot := player.get_node_or_null("CameraPivot")
    if pivot:
     pivot.rotation.x = clampf(pivot.rotation.x - motion.y * 0.004, -0.55, 0.65)

func calculate_joystick_vector(origin: Vector2, current: Vector2, radius: float = 90.0) -> Vector2:
 if radius <= 0.0:
  return Vector2.ZERO
 return (current - origin).limit_length(radius) / radius

func _update_movement() -> void:
 Input.action_release("move_left"); Input.action_release("move_right")
 Input.action_release("move_forward"); Input.action_release("move_back")
 if joystick_vector.x < -0.16: Input.action_press("move_left")
 if joystick_vector.x > 0.16: Input.action_press("move_right")
 if joystick_vector.y < -0.16: Input.action_press("move_forward")
 if joystick_vector.y > 0.16: Input.action_press("move_back")

func _release_movement() -> void:
 for action in ["move_left", "move_right", "move_forward", "move_back"]:
  Input.action_release(action)
