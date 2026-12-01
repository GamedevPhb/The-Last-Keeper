extends Node3D
## "O barqueiro não desembarcou": the boatman waits in his small boat by the pier at the start of
## the night (the opening cutscene drives him from there to the ship at the horizon), and comes
## back to the same spot as dawn nears (from 05:00, moored by 06:00).

const SMALL_BOAT := preload("res://world/small_boat.tscn")
const HORIZON := preload("res://world/horizon_ship.gd")
const SEA := -1.2
const MOOR := Vector3(3.3, SEA, 47.5)
const START_WINDOW := 1.5 ## game minutes after 17:30 he is still at the pier, unless he left
const RETURN_FROM := 29.0 * 60.0
const RETURN_TO := 29.9 * 60.0
## The way out to the ship at the horizon (and back at dawn): ahead along the pier, a slow U-turn
## to the east, then clear of the pier's end before heading for the hull. Smoothed in `_ready`.
const ROUTE: Array[Vector3] = [MOOR, Vector3(3.4, SEA, 44.2), Vector3(5.6, SEA, 42.6),
	Vector3(8.0, SEA, 45.0), Vector3(8.4, SEA, 52.0), Vector3(6.0, SEA, 59.0),
	Vector3(-4.0, SEA, 72.0), Vector3(-18.0, SEA, 88.0), HORIZON.SIDE]

var gone := false ## left for the ship (set by the cutscene)
var _boat: Node3D
var _man: Node3D
var _time := 0.0
var _bob := true
var _pose: Node ## actor_pose.gd of the man in the boat
var _route := Curve3D.new()


func _ready() -> void:
	add_to_group("boatman")
	_boat = SMALL_BOAT.instantiate() as Node3D
	add_child(_boat)
	_man = Actors.character("Character_13")
	_man.position = (_boat.get_node("Seat") as Node3D).position
	_man.rotation.y = -PI / 2.0
	_boat.add_child(_man)
	_pose = Actors.pose_of(_man)
	position = MOOR
	_build_route()
	_update()


func _process(delta: float) -> void:
	_time += delta
	_update()


## The cutscene's sailing: puts the boat `k` (0..1) along the route, bow along the curve. Stops
## bobbing in place.
func sail(k: float) -> void:
	_bob = false
	if _pose:
		_pose.mode = _pose.Mode.ROW
	_place(k, true)
	_man.rotation.y = lerp_angle(_man.rotation.y, PI, 0.1)


## Catmull-Rom handles through the route points, so the turns are curves and not corners.
func _build_route() -> void:
	for i in ROUTE.size():
		var before := ROUTE[maxi(i - 1, 0)]
		var after := ROUTE[mini(i + 1, ROUTE.size() - 1)]
		var tangent := (after - before) / 6.0
		_route.add_point(ROUTE[i], -tangent, tangent)


## Puts the boat at `k` along the route; `outward` false faces it back to the pier (dawn).
func _place(k: float, outward: bool) -> void:
	var length := _route.get_baked_length()
	var at := clampf(k, 0.0, 1.0) * length
	var here := _route.sample_baked(at, true)
	var ahead := _route.sample_baked(clampf(at + 0.6, 0.0, length), true)
	var behind := _route.sample_baked(clampf(at - 0.6, 0.0, length), true)
	var step := ahead - behind
	if not outward:
		step = -step
	if Vector2(step.x, step.z).length() > 0.001:
		rotation.y = atan2(-step.x, -step.z)
	position = Vector3(here.x, SEA + sin(_time * 1.3) * 0.05, here.z)


## The cutscene sets this while his line plays (nods and gestures).
func set_talking(on: bool) -> void:
	if _pose:
		_pose.talking = on


## He steps behind the hull of the ship and is gone for the night.
func board() -> void:
	gone = true
	_bob = true
	if _pose:
		_pose.mode = _pose.Mode.IDLE
	visible = false


func _update() -> void:
	var minutes: float = GameState.minutes
	if gone and minutes < RETURN_FROM:
		visible = false
		return
	if not _bob:
		return
	visible = minutes < GameState.START_MINUTES + START_WINDOW or minutes >= RETURN_FROM
	if minutes >= RETURN_FROM:
		var arrive := smoothstep(RETURN_FROM, RETURN_TO, minutes)
		if arrive < 1.0:
			_place(1.0 - arrive, false)
			_man.rotation.y = lerp_angle(_man.rotation.y, PI, 0.1)
		else:
			position = MOOR
			rotation.y = lerp_angle(rotation.y, 0.0, 0.1)
			_man.rotation.y = lerp_angle(_man.rotation.y, -PI / 2.0, 0.1)
		if _pose:
			_pose.mode = _pose.Mode.ROW if arrive < 1.0 else _pose.Mode.IDLE
	position.y = SEA + sin(_time * 1.1) * 0.06
	rotation.z = sin(_time * 0.7) * 0.03
