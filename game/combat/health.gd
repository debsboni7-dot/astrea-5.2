extends Node
signal changed(current: float, maximum: float)
@export var maximum := 100.0
var current := 100.0
func damage(amount: float, defense: float = 0.0) -> void:
	current = CombatSystem.apply_damage(current, amount, defense)
	changed.emit(current, maximum)
func heal(amount: float) -> void:
	current = minf(maximum, current + maxf(0.0, amount))
	changed.emit(current, maximum)
