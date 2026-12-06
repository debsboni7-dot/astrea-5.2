extends CharacterBody3D
@export var walk_speed := 5.0
@export var sprint_speed := 8.0
@export var jump_velocity := 4.5
@export var dodge_speed := 11.0
@export var max_stamina := 100.0
@export var stamina_drain := 22.0
@export var stamina_regen := 16.0
var stamina := 100.0
var dodge_left := 0.0
var hp := 100.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
 stamina = max_stamina
 hp = GameState.player_hp
 add_to_group("player")
 if not DisplayServer.is_touchscreen_available() and not OS.has_feature("mobile"):
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func attack_damage() -> float:
 return 20.0 + InventorySystem.equipment_stat(GameState.equipment, "attack")

func defense_rating() -> float:
 return InventorySystem.equipment_stat(GameState.equipment, "defense")

func take_damage(amount: float) -> void:
 hp = CombatSystem.apply_damage(hp, amount, defense_rating())
 GameState.player_hp = hp
 EventBus.health_changed.emit(hp, GameState.max_hp)

func _unhandled_input(event: InputEvent) -> void:
 if event.is_action_pressed("pause") and not DisplayServer.is_touchscreen_available() and not OS.has_feature("mobile"):
  Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
 if event.is_action_pressed("attack"):
  var enemy := get_tree().get_first_node_in_group("enemies")
  if enemy != null and global_position.distance_to(enemy.global_position) < 3.0:
   enemy.take_damage(attack_damage(), "physical")

func _physics_process(delta: float) -> void:
 if get_tree().paused:
  return
 if GameState.dialogue_open:
  velocity.x = 0.0; velocity.z = 0.0
  move_and_slide()
  return
 if not is_on_floor(): velocity.y -= gravity * delta
 elif Input.is_action_just_pressed("jump"): velocity.y = jump_velocity
 var axis := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
 var direction := (transform.basis * Vector3(axis.x, 0, axis.y)).normalized()
 # global_transform/look_at requires the node to be in the scene tree. Physics
 # callbacks can be invoked while a freshly-instantiated player is still detached.
 if direction.length_squared() > 0.01 and is_inside_tree():
  look_at(global_position + direction, Vector3.UP)
 if Input.is_action_just_pressed("dodge") and stamina >= 20.0:
  stamina -= 20.0; dodge_left = 0.22
 if dodge_left > 0.0:
  dodge_left -= delta; velocity.x = direction.x * dodge_speed; velocity.z = direction.z * dodge_speed
 else:
  var sprinting := Input.is_action_pressed("sprint") and stamina > 0.0 and direction.length_squared() > 0.0
  var speed := sprint_speed if sprinting else walk_speed
  if sprinting: stamina = maxf(0.0, stamina - stamina_drain * delta)
  else: stamina = minf(max_stamina, stamina + stamina_regen * delta)
  velocity.x = direction.x * speed; velocity.z = direction.z * speed
 EventBus.stamina_changed.emit(stamina, max_stamina)
 move_and_slide()
