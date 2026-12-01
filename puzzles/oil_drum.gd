extends Marker3D
## The oil drum on the islet. Only a few cans are left in it.

var cans := 3

var _pickup: Interactable


func _ready() -> void:
	_pickup = Interactable.create("Pegar uma lata de óleo", 1.0, 0.6)
	_pickup.name = "Pickup"
	add_child(_pickup)
	_pickup.interacted.connect(_on_pickup)
	add_to_group("saveable")


func save_state() -> Dictionary:
	return {"cans": cans}


func load_state(data: Dictionary) -> void:
	cans = int(data.get("cans", cans))
	_pickup.enabled = cans > 0


func _on_pickup(_by: Node) -> void:
	if GameState.inventory.add("oil", 1) > 0:
		GameState.say("Inventário cheio. A lata fica no tambor.")
		return
	cans -= 1
	GameState.play("clunk", global_position)
	var carried: int = GameState.oil_cans
	if cans <= 0:
		_pickup.enabled = false
		GameState.say(tr("Lata de óleo (%d na mochila). Era a última do tambor.") % carried)
	else:
		GameState.say(tr("Lata de óleo (%d na mochila). Restam %d no tambor.") % [carried, cans])
