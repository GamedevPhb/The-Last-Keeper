extends "res://puzzles/station.gd"
## Fishing trap on the north pier (GDD: sustento). Hold to haul it: fish, sometimes a bottle of water.

const WOOD := preload("res://materials/m_wood.tres")
const FISH_MIN := 1
const FISH_MAX := 2
const WATER_CHANCE := 0.5


func _init() -> void:
	unlock_id = "fishing"
	title = "Puxar a armadilha de pesca"
	hold_time = 2.5
	per_night = 2


func _prompt() -> String:
	return "%s (%d)" % [tr(title), uses_left()]


func _use(_by: Node) -> void:
	spend_use()
	var fish := randi_range(FISH_MIN, FISH_MAX)
	GameState.give("fish", fish, global_position + Vector3(0.0, 0.5, 0.0))
	var water := randf() < WATER_CHANCE
	if water:
		GameState.give("water", 1, global_position + Vector3(0.0, 0.5, 0.0))
	var line: String
	if fish == 1:
		line = "A armadilha traz %d peixe e uma garrafa d'água." if water else "A armadilha traz %d peixe."
	else:
		line = "A armadilha traz %d peixes e uma garrafa d'água." if water else "A armadilha traz %d peixes."
	GameState.play("clunk", global_position)
	GameState.say(tr(line) % fish)


func _build_body(root: Node3D) -> void:
	_box(root, Vector3(1.0, 0.5, 0.7), Vector3(0.0, 0.25, 0.0), WOOD)
