extends Area3D
@export var damage := 10.0
@export var element := "physical"
func strike(target: Node) -> void:
	if target.has_method("damage"): target.damage(damage)
