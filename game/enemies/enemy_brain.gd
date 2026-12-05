extends CharacterBody3D
# Machine d’état minimale en placeholder; déplacement complexe à venir.
enum State { IDLE, PATROL, CHASE, ATTACK }
@export var target_path: NodePath
@export var detect_range := 10.0
var state := State.IDLE
var target: Node3D
func _ready() -> void: target = get_node_or_null(target_path)
func _physics_process(_delta: float) -> void:
	if target == null: return
	var distance := global_position.distance_to(target.global_position)
	state = State.CHASE if distance < detect_range else State.PATROL
	if state == State.CHASE:
		velocity = (target.global_position - global_position).normalized() * 2.0
		move_and_slide()
