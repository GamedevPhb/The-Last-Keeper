class_name Interactable
extends Area3D
## Something the player can aim at and use with the "interact" action.
## Owners connect to `interacted` and keep `prompt` up to date. `prompt` is the Portuguese text, the
## translation key (locale/translations.csv); the HUD shows `shown_prompt()`. A formatted prompt is
## translated by its owner before formatting: `prompt = tr("Pegar %s") % name`.

signal interacted(by: Node)

## Physics layer 3 ("interact"). The player's ray masks world + interact,
## so walls block interaction through them.
const LAYER := 1 << 2

@export var prompt := "Interagir"
## Seconds the button must be held. 0 = instant press.
@export_range(0.0, 10.0, 0.1) var hold_time := 0.0
@export var enabled := true


func _init() -> void:
	collision_layer = LAYER
	collision_mask = 0
	monitoring = false


## The prompt in the current language.
func shown_prompt() -> String:
	return tr(prompt)


func interact(by: Node) -> void:
	if enabled:
		interacted.emit(by)


## Builds an interactable with a sphere trigger, for puzzles that assemble themselves in code.
static func create(prompt_text: String, hold := 0.0, radius := 0.4) -> Interactable:
	var item := Interactable.new()
	item.prompt = prompt_text
	item.hold_time = hold
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	shape.shape = sphere
	item.add_child(shape)
	return item
