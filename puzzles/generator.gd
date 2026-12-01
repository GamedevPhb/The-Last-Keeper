extends Marker3D
## Generator in the shed. The four valves must be opened in the order the logbook gives,
## then the tank keeps it alive until the fuel runs out.

const BEACON := preload("res://world/beacon.gd")
const LABELS := ["A", "B", "C", "D"]
const FUEL_BURN := 1.0 / 480.0 ## per second, times the night factor (night 1: about 14.5 real minutes per can)
const TANK_FULL := 0.9 ## the tank refuses a can above this
const BARRELS := [Vector3(-23.3, 0.9, 13.4), Vector3(-23.3, 0.9, 14.6), Vector3(-23.3, 0.9, 15.8)]

var order: Array = [0, 1, 2, 3]
var fuel := 0.0
var running := false

var _progress := 0
var _valves: Array[Interactable] = []
var _lights: Array[StandardMaterial3D] = []
var _tank: Interactable


func _ready() -> void:
	add_to_group("generator")
	add_to_group("saveable")
	order.shuffle()
	for i in LABELS.size():
		_valves.append(_add_valve(i))
	_tank = _add("FuelIn", Vector3(0.4, -0.3, 0.0), "", 1.5, 0.3)
	_tank.interacted.connect(_on_refuel)
	for i in BARRELS.size():
		var barrel := _add("Barrel%d" % i, Vector3.ZERO, "Pegar combustível", 1.0, 0.45)
		barrel.global_position = BARRELS[i]
		barrel.interacted.connect(_on_barrel.bind(barrel))


func _process(delta: float) -> void:
	_tank.prompt = tr("Abastecer o gerador (%d%%)") % roundi(fuel * 100.0)
	if running:
		fuel -= FUEL_BURN * GameState.night_factor() * (1.0 + 0.5 * GameState.progress()) * delta
		if fuel <= 0.0:
			fuel = 0.0
			_stop("O gerador parou: acabou o combustível.")


func save_state() -> Dictionary:
	var barrels: Array = []
	for i in BARRELS.size():
		barrels.append(get_node("Barrel%d" % i).enabled)
	return {"order": order, "fuel": fuel, "running": running, "barrels": barrels}


func load_state(data: Dictionary) -> void:
	order = data.get("order", order).map(func(i: float) -> int: return int(i))
	fuel = data.get("fuel", 0.0)
	running = data.get("running", false)
	var barrels: Array = data.get("barrels", [])
	for i in mini(barrels.size(), BARRELS.size()):
		get_node("Barrel%d" % i).enabled = barrels[i]
	for mat in _lights:
		mat.albedo_color = Color(0.2, 0.6, 0.2) if running else Color(0.6, 0.15, 0.1)
	_progress = 0
	_sync_valves()


func valve_order_text() -> String:
	return ", ".join(order.map(func(i: int) -> String: return LABELS[i]))


## Chalk on the shed wall above the valves (`puzzles/hint_plate.gd`, source = this station).
func hint_title() -> String:
	return tr("PARTIDA\n1. TANQUE CHEIO\n2. VÁLVULAS %s") % " · ".join(order.map(func(i: int) -> String: return LABELS[i]))


func hint_text() -> String:
	return tr("Giz na parede, letra do vigia 9: \"Partida: combustível no tanque primeiro (barris atrás do galpão). Depois as válvulas, nesta ordem: %s. Errou uma, a pressão cai e recomeça da primeira.\"") % valve_order_text()


func _add(node_name: String, pos: Vector3, prompt_text: String, hold: float, radius: float) -> Interactable:
	var item := Interactable.create(prompt_text, hold, radius)
	item.name = node_name
	item.position = pos
	add_child(item)
	return item


func _add_valve(index: int) -> Interactable:
	var valve := _add("Valve%s" % LABELS[index], Vector3(-0.85, 0.7, -0.9 + 0.6 * index), tr("Válvula %s") % LABELS[index], 0.0, 0.22)
	var wheel := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.09
	cylinder.bottom_radius = 0.09
	cylinder.height = 0.12
	cylinder.radial_segments = 8
	wheel.mesh = cylinder
	wheel.rotation_degrees = Vector3(0, 0, 90)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.6, 0.15, 0.1)
	wheel.material_override = mat
	valve.add_child(wheel)
	_lights.append(mat)
	var label := Label3D.new()
	label.text = LABELS[index]
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED # valve letters, not words
	label.pixel_size = 0.004
	label.font_size = 48
	label.position = Vector3(0.12, 0.2, 0.0)
	label.rotation_degrees = Vector3(0, 90, 0)
	label.modulate = Color(1, 0.9, 0.6)
	valve.add_child(label)
	valve.interacted.connect(_on_valve.bind(index))
	return valve


func _on_valve(_by: Node, index: int) -> void:
	if running:
		GameState.say("O gerador já está funcionando.")
	elif index == order[_progress]:
		_lights[index].albedo_color = Color(0.2, 0.6, 0.2)
		GameState.play("switch", global_position)
		_progress += 1
		_sync_valves()
		if _progress == order.size():
			_start()
	else:
		GameState.play("jam", global_position)
		GameState.say("A pressão cai. Recomece as válvulas (a ordem está no giz da parede).")
		_reset()


func _start() -> void:
	if fuel <= 0.0:
		GameState.say("As válvulas abrem, mas o tanque está vazio. Há barris atrás do galpão.")
		_reset()
		return
	running = true
	GameState.generator_started = true
	GameState.generator_on = true
	GameState.play("gen_start", global_position)
	GameState.say("O gerador ronca e pega.")
	_sync_valves()


func _stop(message: String) -> void:
	running = false
	GameState.generator_on = false
	GameState.say(message)
	_reset()


func _reset() -> void:
	_progress = 0
	for mat in _lights:
		mat.albedo_color = Color(0.6, 0.15, 0.1)
	_sync_valves()


## A valve already opened in the sequence (or all of them while the generator runs) is no
## longer offered; a wrong valve, an empty tank or the generator stopping re-enables them all.
func _sync_valves() -> void:
	var opened: Array = order.slice(0, _progress)
	for i in _valves.size():
		_valves[i].enabled = not running and not opened.has(i)


func _on_refuel(_by: Node) -> void:
	if fuel >= TANK_FULL:
		GameState.say(tr("O tanque do gerador está cheio (%d%%). Guarde a lata.") % roundi(fuel * 100.0))
		return
	if GameState.fuel_cans < 1:
		if GameState.oil_cans > 0:
			GameState.say("Sem combustível. Óleo é da lâmpada; o gerador usa combustível (barris atrás do galpão).")
		else:
			GameState.say("Sem lata de combustível. Os barris ficam atrás do galpão.")
		return
	GameState.fuel_cans -= 1
	var before := fuel
	fuel = 1.0
	GameState.play("clunk", global_position)
	var left: int = GameState.fuel_cans
	GameState.say(tr("Combustível +%d%% (tanque 100%%) · %s.") % [roundi((fuel - before) * 100.0), BEACON.cans_left_text(left)])


func _on_barrel(_by: Node, barrel: Interactable) -> void:
	if GameState.inventory.add("fuel", 1) > 0:
		GameState.say("Inventário cheio. Abra espaço para a lata.")
		return
	barrel.enabled = false
	GameState.play("clunk", barrel.global_position)
	GameState.say(tr("Lata de combustível (%d na mochila). Vai no tanque do gerador.") % GameState.fuel_cans)
