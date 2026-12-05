extends RefCounted
class_name CombatSystem
# Pipeline de dégâts déterministe et testable hors scène.
static func apply_damage(current: float, incoming: float, defense: float = 0.0) -> float:
	return maxf(0.0, current - maxf(0.0, incoming - defense))
static func reaction(source: String, target: String, table: Dictionary) -> String:
	return str(table.get(source + "+" + target, "none"))
