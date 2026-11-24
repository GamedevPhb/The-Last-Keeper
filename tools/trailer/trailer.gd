extends Node
## Records the teaser (tools/trailer/README.md): loads main.tscn, plays `trailer_cut.gd` and quits.
## Run with Movie Maker and the frame size in override.cfg (record.sh); `-- vertical` widens the lens.

const CUT := preload("res://tools/trailer/trailer_cut.gd")

var _main: Node
var _frames := 0


func _ready() -> void:
	GameState.reset()
	GameState.pending_load = {}
	GameState.play_intro = false
	_main = load("res://main.tscn").instantiate()
	add_child(_main)


func _process(_delta: float) -> void:
	_frames += 1
	if _frames != 3:
		return
	var cut := CUT.new()
	cut.vertical = "vertical" in OS.get_cmdline_user_args()
	cut.finished.connect(get_tree().quit)
	_main.add_child(cut)
	# `-- shot=N`: preview one shot for a second.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("shot="):
			cut.advance(float(CUT.TRAILER.shots[int(arg.substr(5))].t) + 0.6)
			get_tree().create_timer(1.0).timeout.connect(get_tree().quit)
