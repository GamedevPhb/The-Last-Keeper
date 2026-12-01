extends "res://ui/opening_cutscene.gd"
## The teaser trailer's shots (tools/trailer/README.md), on the opening's cast (keeper, boatman,
## boat): no dialogue box, the English captions and the logo go on in the edit. Extra shot keys:
## minutes (the hour the sky shows), lamp (light the beacon), talk (the boatman's mouth).

const SILHOUETTE := Color(0.03, 0.05, 0.08)

const TRAILER := {"shots": [
	{"t": 0.0, "len": 3.0, "black": true, "cue": "gust"},
	# Arrival: the pier and the dark lighthouse from the sea.
	{"t": 3.0, "len": 5.5, "from": Vector3(13, 1.3, 84), "to": Vector3(9.0, 1.4, 62),
		"look_from": Vector3(2, 1.6, 46), "look_to": Vector3(1, 3.5, 40), "minutes": 1051.0},
	{"t": 8.5, "len": 4.5, "from": Vector3(9, 1.0, 34), "to": Vector3(8.5, 1.1, 33),
		"look_from": Vector3(0, 2, -12), "look_to": Vector3(0, 17.5, -12), "cue": "metal_creak"},
	# The talk on the pier.
	{"t": 13.0, "len": 7.0, "from": Vector3(7.0, 1.4, 44.5), "to": Vector3(6.0, 1.6, 45.5),
		"look_from": Vector3(1.8, 1.0, 47.2), "look_to": Vector3(1.8, 1.0, 47.2), "talk": true, "cue": "pier_creak"},
	# He leaves for the ship at the horizon.
	{"t": 20.0, "len": 7.0, "from": Vector3(0.0, 1.7, 50.5), "to": Vector3(0.0, 1.7, 50.5),
		"look_from": Vector3(-1, 1, 70), "look_to": Vector3(-1, 1, 70), "sail": true, "sail_span": [0.0, 0.25], "track": true, "cue": "boat_bell"},
	# Night: the lamp burns and the ship answers.
	{"t": 27.0, "len": 4.0, "from": Vector3(1.6, 18.1, -9.4), "to": Vector3(-1.2, 18.0, -9.4),
		"look_from": Vector3(0, 16.6, -12), "look_to": Vector3(0, 16.6, -12), "minutes": 1290.0, "lamp": true,
		"do": [["horizon_ship", "answer", [6.0]]], "cue": "lamp_valve"},
	{"t": 31.0, "len": 3.0, "from": Vector3(28.4, 1.55, 8.7), "to": Vector3(27.4, 1.5, 7.8),
		"look_from": HOUSE_DESK, "look_to": HOUSE_DESK, "cue": "static"},
	# After midnight: glimpses only.
	{"t": 34.0, "len": 2.4, "from": Vector3(-9.0, 2.2, 26.0), "to": Vector3(-9.0, 2.0, 27.2),
		"look_from": Vector3(-9.0, 1.2, 35.0), "look_to": Vector3(-9.0, 1.3, 35.0), "minutes": 1450.0,
		"spawn": [{"model": "Character_Killer_01", "at": Vector3(-9.0, 0.0, 35.0), "yaw": 0.0,
			"tint": SILHOUETTE, "amount": 0.95}], "cue": "gust"},
	{"t": 36.4, "len": 0.4, "black": true},
	{"t": 36.8, "len": 1.6, "from": Vector3(-18.0, 3.0, 20.0), "to": Vector3(-19.0, 3.1, 20.7), "fov": 20.0,
		"look_from": Vector3(-40, 5, 24), "look_to": Vector3(-40, 5, 24), "look_call": ["santa_aurora", "captain_position"],
		"do": [["santa_aurora", "force_captain", [true]]], "cue": "hull_knock", "flash": true},
	{"t": 38.4, "len": 0.3, "black": true},
	{"t": 38.7, "len": 1.5, "from": Vector3(-9.0, 1.5, 28.6), "to": Vector3(-9.0, 1.45, 29.6), "fov": 50.0,
		"look_from": Vector3(-9.0, 1.3, 34.0), "look_to": Vector3(-9.0, 1.4, 34.0),
		"spawn": [{"model": "Character_Killer_01", "at": Vector3(-7.4, 0.0, 33.2), "yaw": PI,
			"tint": SILHOUETTE, "amount": 0.95},
			{"model": "Character_Killer_01", "at": Vector3(-10.8, 0.0, 33.6), "yaw": PI,
			"tint": SILHOUETTE, "amount": 0.95}], "flash": true, "shake": 0.01},
	{"t": 40.2, "len": 4.8, "black": true, "cues": [[0.8, "bell"], [2.2, "bell"], [3.6, "bell"]]},
], "end_do": [["santa_aurora", "force_captain", [false]]]}

## Tall frame (9:16): widen the lens so the shots keep their width.
var vertical := false

var _set_for := -1
var _beacon: Node
var _sailed := false


func _scene_data() -> Dictionary:
	return TRAILER


func _shot_extra(shot: Dictionary, k: float) -> void:
	super(shot, k)
	if _beacon and _beacon.lit:
		# The beam reads on camera only thicker than in play.
		_beacon._beam_mat.albedo_color.a = 0.4
	if _set_for == _shot:
		return
	_set_for = _shot
	if shot.has("minutes"):
		GameState.minutes = shot.minutes
	if shot.get("lamp", false):
		_beacon = get_parent().get_node_or_null("Island/Lighthouse/Beacon")
		if _beacon:
			_beacon.showcase()
	if _boatman:
		_boatman.set_talking(shot.get("talk", false))
		# Out of the story once his shot is over (he only sails part of the route here).
		if _sailed and not shot.get("sail", false):
			_boatman.board()
		_sailed = _sailed or shot.get("sail", false)


func _look(shot: Dictionary, target: Vector3) -> void:
	super(shot, target)
	if vertical:
		_camera.fov = minf(_camera.fov * 1.4, 88.0)


## No skip hint, no dialogue box: the edit carries the text.
func _update_skip(_delta: float) -> void:
	_hint.visible = false
	_ring.visible = false
