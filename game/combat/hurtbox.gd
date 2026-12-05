extends Area3D
@export var health_node: NodePath
func receive_damage(amount: float) -> void:
	var health := get_node_or_null(health_node)
	if health and health.has_method("damage"): health.damage(amount)
