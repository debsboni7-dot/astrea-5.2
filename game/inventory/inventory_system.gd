extends RefCounted
# Piles simples: fusionner d’abord, puis créer une nouvelle entrée.
static func add(items: Array, id: String, count: int, max_stack: int = 99) -> Array:
	var left := maxi(0, count)
	for stack in items:
		if stack.id == id and int(stack.count) < max_stack:
			var moved := mini(left, max_stack - int(stack.count)); stack.count += moved; left -= moved
		if left == 0: return items
	while left > 0:
		var moved := mini(left, max_stack); items.append({"id":id, "count":moved}); left -= moved
	return items
