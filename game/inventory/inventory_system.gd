extends RefCounted
class_name InventorySystem

static func add(items: Array, id: String, count: int, max_stack: int = 99) -> Array:
	var left := maxi(0, count)
	for stack in items:
		if str(stack.get("id", "")) == id and int(stack.get("count", 0)) < max_stack:
			var moved := mini(left, max_stack - int(stack.count))
			stack.count += moved
			left -= moved
		if left == 0:
			return items
	while left > 0 and max_stack > 0:
		var moved := mini(left, max_stack)
		items.append({"id": id, "count": moved})
		left -= moved
	return items

static func definition(item_id: String) -> Dictionary:
	for entry in DataDB.load_json("res://data/items/items.json").get("items", []):
		if str(entry.get("id", "")) == item_id:
			return entry
	return {}

static func equip(items: Array, equipment: Dictionary, item_id: String) -> bool:
	var item := definition(item_id)
	var slot := str(item.get("type", ""))
	if slot not in ["weapon", "armor"]:
		return false
	var found := false
	for stack in items:
		if str(stack.get("id", "")) == item_id and int(stack.get("count", 0)) > 0:
			found = true
			break
	if not found:
		return false
	var previous := str(equipment.get(slot, ""))
	if previous == item_id:
		return true
	if not previous.is_empty():
		add(items, previous, 1, 99)
	equipment[slot] = item_id
	for index in range(items.size() - 1, -1, -1):
		if str(items[index].get("id", "")) == item_id:
			items[index].count -= 1
			if int(items[index].count) <= 0:
				items.remove_at(index)
			break
	return true

static func unequip(items: Array, equipment: Dictionary, slot: String) -> bool:
	if slot not in ["weapon", "armor"]:
		return false
	var item_id := str(equipment.get(slot, ""))
	if item_id.is_empty():
		return false
	add(items, item_id, 1, 99)
	equipment[slot] = ""
	return true

static func equipment_stat(equipment: Dictionary, stat: String) -> float:
	var total := 0.0
	for slot in ["weapon", "armor"]:
		var item_id := str(equipment.get(slot, ""))
		if not item_id.is_empty():
			total += float(definition(item_id).get(stat, 0.0))
	return total
