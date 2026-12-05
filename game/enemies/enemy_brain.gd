extends CharacterBody3D
class_name AstreaEnemy
enum State { REST, PATROL, CHASE, ATTACK }
@export var target_path: NodePath
@export var max_health := 40.0
@export var detect_range := 9.0
@export var attack_range := 1.8
@export var patrol_radius := 3.0
@export var attack_damage := 8.0
var state := State.REST
var target: Node3D
var health := 40.0
var home := Vector3.ZERO
var attack_cooldown := 0.0
var alive := true

func _ready() -> void:
 target = get_node_or_null(target_path)
 health = max_health
 home = global_position

func _physics_process(delta: float) -> void:
 if not alive: return
 attack_cooldown = maxf(0.0, attack_cooldown - delta)
 if target == null: target = get_tree().get_first_node_in_group("player")
 if target == null: state = State.PATROL; return
 var distance := global_position.distance_to(target.global_position)
 if distance <= attack_range:
  state = State.ATTACK
  if attack_cooldown <= 0.0:
   if target.has_method("take_damage"): target.take_damage(attack_damage)
   attack_cooldown = 1.2
 elif distance <= detect_range:
  state = State.CHASE
  _move_toward(target.global_position, 2.4, delta)
 else:
  state = State.PATROL
  var offset := Vector3(sin(Time.get_ticks_msec() / 1800.0), 0, cos(Time.get_ticks_msec() / 1800.0)) * patrol_radius
  _move_toward(home + offset, 1.0, delta)

func _move_toward(point: Vector3, speed: float, delta: float) -> void:
 var direction := point - global_position
 direction.y = 0
 if direction.length() > 0.6:
  velocity.x = direction.normalized().x * speed
  velocity.z = direction.normalized().z * speed
  move_and_slide()

func take_damage(amount: float, element: String = "physical") -> void:
 if not alive: return
 health = CombatSystem.apply_damage(health, amount)
 if health <= 0.0:
  alive = false
  state = State.REST
  var quest: Dictionary = GameState.quests.get("first_hunt", {})
  if quest.get("state", "") == "active" and int(quest.get("step", 0)) == 1:
   quest.step = 2
  EventBus.quest_updated.emit("first_hunt", "enemy_defeated")
