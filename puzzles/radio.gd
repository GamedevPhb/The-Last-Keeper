extends Marker3D
## Radio desk: tune the call in, compare the ship's claim with the register, then decide.
## Some ships lie about their cargo, more of them as the night wears on, and letting
## a ship dock while the lighthouse is dark wrecks it.

const FREQS := [88.1, 91.5, 94.3, 97.7, 101.2]
const CARGOS := ["café", "carvão", "sal", "lã", "peixe", "tijolos"]
## Real seconds (delta), not game minutes; the phone rings the whole time.
const CALL_TIMEOUT := 30.0
## Answering from the portable makes the ship wait this much longer, once per call.
const ANSWER_EXTENSION := 30.0
const BEARINGS := ["N", "NE", "L", "SE", "S", "SO", "O", "NO"]

var _freq := 0
var _call := {}
var _contact := false
var _ringing := false
var _until_next := 20.0
var _next_bearing := "" ## rolled ahead so the watchtower can announce it
var _count := 0
var _queue: Array = []
var _tune: Interactable
var _authorize: Interactable
var _refuse: Interactable
var _logbook: Interactable
var _base: Interactable


func _ready() -> void:
	_tune = _add("Tune", -0.6, "", 0.0)
	_authorize = _add("Authorize", -0.2, "Autorizar atracação", 1.2)
	_refuse = _add("Refuse", 0.2, "Recusar a chamada", 0.0)
	_logbook = _add("Logbook", 0.6, "Ler o livro de registros", 0.0, 0.2)
	_tune.interacted.connect(_on_tune)
	_authorize.interacted.connect(func(_by: Node) -> void: _resolve(true))
	_refuse.interacted.connect(func(_by: Node) -> void: _resolve(false))
	_logbook.interacted.connect(_on_logbook)
	_base = _add("Base", -0.6, "", 0.0, 0.2)
	_base.interacted.connect(_on_base)
	add_to_group("radio_desk")


func _process(delta: float) -> void:
	var on := GameState.powered("radio")
	_base.enabled = GameState.radio_docked or GameState.has_radio
	_base.prompt = tr("Pegar o rádio portátil (bateria %d%%)") % roundi(GameState.radio_battery) if GameState.radio_docked else "Deixar o portátil na base para carregar"
	_tune.prompt = tr("Sintonizar (%.1f MHz)") % FREQS[_freq] if on else "Rádio sem energia"
	_authorize.enabled = on and _contact
	_refuse.enabled = on and _contact
	_sync_ring(on)
	if not on:
		return
	if _call.is_empty():
		_until_next -= delta
		if _until_next <= 0.0:
			_spawn_call()
	else:
		_call.left -= delta
		GameState.active_call = _call
		if _call.left <= 0.0:
			_lose("A chamada se perdeu na estática.", GameState.packed("- %s: perdida", [_call.call]))


func _add(node_name: String, x: float, prompt_text: String, hold: float, z := 0.5) -> Interactable:
	var item := Interactable.create(prompt_text, hold, 0.17)
	item.name = node_name
	item.position = Vector3(x, 0.0, z)
	add_child(item)
	return item


## Every third ship lies early in the night, every second one after midnight. Night 1 is the
## tutorial: the first call is honest and nobody lies before midnight (0 = no liars).
func _anomaly_every() -> int:
	if GameState.tutorial() and GameState.minutes < 24.0 * 60.0:
		return 0
	return 2 if GameState.progress() > 0.5 and not GameState.tutorial() else 3


func _spawn_call() -> void:
	if _queue.is_empty():
		_queue = GameState.SHIPS.duplicate()
		_queue.shuffle()
	var ship: Dictionary = _queue.pop_back()
	var bearing: String = _next_bearing if _next_bearing != "" else BEARINGS.pick_random()
	_next_bearing = ""
	_count += 1
	var claim: String = ship.register
	if _anomaly_every() > 0 and _count > 1 and _count % _anomaly_every() == 0:
		var others := CARGOS.duplicate()
		others.erase(ship.register)
		claim = others.pick_random()
	var timeout := CALL_TIMEOUT * (1.5 if GameState.tutorial() and _count == 1 else 1.0)
	# Never the frequency the desk is on, so every call rings before it is answered.
	_call = {"call": ship.call, "register": ship.register, "claim": claim, "freq": (_freq + 1 + randi() % (FREQS.size() - 1)) % FREQS.size(),
		"status": "incoming", "left": timeout, "total": timeout, "answered": false, "extended": false, "bearing": bearing, "seed": randi()}
	_until_next = randf_range(60.0, 90.0) * (1.0 - 0.45 * GameState.progress())
	GameState.active_call = _call
	_sync_ring(GameState.powered("radio"))
	if GameState.has_radio and GameState.radio_battery > 0.0:
		# The portable only beeps; the keeper decides whether to look (GDD 4.8).
		GameState.play("radio_beep", GameState.player.global_position if GameState.player else Vector3.INF)
	elif not GameState.has_radio:
		GameState.say("Rádio: há uma chamada na linha. Sintonize.")
	_check_contact()


## What the watchtower binoculars see: {"call", "bearing", "eta" (game minutes, 0 = on the line now)},
## or {} when no ship is coming (no radio power, so the schedule does not run).
func forecast() -> Dictionary:
	if not _call.is_empty():
		return {"call": _call.call, "bearing": _call.bearing, "eta": 0.0}
	if not GameState.powered("radio"):
		return {}
	if _queue.is_empty():
		_queue = GameState.SHIPS.duplicate()
		_queue.shuffle()
	if _next_bearing == "":
		_next_bearing = BEARINGS.pick_random() as String
	return {"call": _queue.back().call, "bearing": _next_bearing, "eta": maxf(_until_next, 0.0) / GameState.SECONDS_PER_MINUTE}


func _on_tune(_by: Node) -> void:
	if not GameState.powered("radio"):
		GameState.say("O rádio está sem energia. Ligue o disjuntor.")
		return
	_freq = (_freq + 1) % FREQS.size()
	GameState.play("static", global_position)
	if not _check_contact():
		GameState.say(tr("Estática em %.1f MHz.") % FREQS[_freq])


## The phone rings (non-positional, so it carries through the lighthouse) while a call is
## unanswered and the radio has power; the panel being open does not touch it.
func _sync_ring(on: bool) -> void:
	var want: bool = on and not _call.is_empty() and not _call.get("answered", false)
	if want != _ringing:
		_ringing = want
		GameState.ringing = want
		GameState.play("ring_start" if want else "ring_stop")


func _check_contact(announce := true) -> bool:
	_contact = not _call.is_empty() and _freq == _call.freq
	if _contact:
		_call.status = "contact"
		_call.answered = true
		if announce:
			GameState.say(tr("\"Aqui é o %s, pedimos atracação. Carga: %s.\"") % [_call.call, tr(_call.claim)])
	elif not _call.is_empty():
		_call.status = "incoming"
	return _contact


func _resolve(accept: bool) -> void:
	var liar: bool = _call.claim != _call.register
	var ship: String = _call.call
	_end_call()
	if accept and not GameState.lamp_lit:
		_fail(tr("Sem a luz do farol o %s não achou o canal e encalhou.") % ship, GameState.packed("- %s: encalhou no escuro", [ship]), ship, "wrecked")
	elif accept and not GameState.lamp_working:
		_fail(tr("O farol estava fraco ou parado e o %s não o reconheceu. Encalhou nas pedras.") % ship, GameState.packed("- %s: farol falhando", [ship]), ship, "wrecked")
	elif accept and liar:
		_fail(tr("O %s atracou. O registro dizia outra carga, e a tripulação nunca desceu.") % ship, GameState.packed("- %s: carga falsa", [ship]), ship, "liar")
	elif accept:
		_succeed(tr("O %s atracou em segurança.") % ship, GameState.packed("+ %s: atracou", [ship]), ship, "docked")
	elif liar:
		_succeed(tr("Você recusou o %s. A voz no rádio se calou.") % ship, GameState.packed("+ %s: recusado", [ship]), ship, "refused")
	else:
		_fail(tr("O %s seguiu viagem sem ajuda.") % ship, GameState.packed("- %s: recusado sem motivo", [ship]), ship, "refused")


func _lose(message: String, log_entry: String) -> void:
	var ship: String = _call.call
	_end_call()
	_fail(message, log_entry, ship, "wrecked")


func _succeed(message: String, log_entry: String, ship := "", outcome := "") -> void:
	if ship != "":
		GameState.ship_event.emit(ship, outcome)
	GameState.ships_saved += 1
	GameState.log_call(log_entry)
	GameState.play("bell", global_position)
	GameState.say(message)
	GameState.autosave()


func _fail(message: String, log_entry: String, ship := "", outcome := "") -> void:
	if ship != "":
		GameState.ship_event.emit(ship, outcome)
	GameState.ships_lost += 1
	GameState.log_call(log_entry)
	GameState.play("horn")
	GameState.say(message)
	GameState.autosave()


func _end_call() -> void:
	_call = {}
	_contact = false
	GameState.active_call = {}
	_sync_ring(false)


## Portable: answering tunes the call in from afar and buys 30 s, once per call.
func answer_remote() -> bool:
	if _call.is_empty() or not GameState.powered("radio"):
		return false
	_freq = _call.freq
	_call.answered = true
	if not _call.extended:
		_call.extended = true
		_call.left += ANSWER_EXTENSION
		_call.total += ANSWER_EXTENSION
	_check_contact(false)
	return true


## Portable: authorizing needs the call answered first, and counts like the desk.
func authorize_remote() -> bool:
	if _call.is_empty() or not GameState.powered("radio"):
		return false
	if not _contact:
		GameState.say("Atenda a chamada antes de autorizar.")
		return false
	_resolve(true)
	return true


## Portable: refusing is final and counts the same as refusing at the desk.
func refuse_remote() -> bool:
	if _call.is_empty() or not GameState.powered("radio"):
		return false
	_resolve(false)
	return true


func freq_text() -> String:
	return "%.1f MHz" % FREQS[_call.freq] if not _call.is_empty() else "%.1f MHz" % FREQS[_freq]


func _on_base(_by: Node) -> void:
	if GameState.radio_docked:
		if GameState.inventory.add("radio", 1) > 0:
			GameState.say("Inventário cheio.")
			return
		GameState.radio_docked = false
		GameState.say(tr("Você pega o portátil. Bateria %d%%.") % roundi(GameState.radio_battery))
	elif GameState.inventory.remove("radio", 1):
		GameState.radio_docked = true
		GameState.say("O portátil fica na base, carregando.")
	GameState.play("switch", global_position)


func _on_logbook(_by: Node) -> void:
	GameState.request_book()
