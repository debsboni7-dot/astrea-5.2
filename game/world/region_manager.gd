extends Node
signal region_requested(region_id: String)
var current_region := "astrea"
# Interface préparée pour le streaming; le chargement effectif des chunks reste à implémenter.
func transition_to(region_id: String) -> void:
	current_region = region_id
	region_requested.emit(region_id)
