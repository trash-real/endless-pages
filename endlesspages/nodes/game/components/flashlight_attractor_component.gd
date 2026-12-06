class_name FlashlightAttractorComponent
extends Node
## Provides a destination for the flashlight to be attracted to.

## Emitted by PlayerFlashlightAttract when the beam locks on / lets go.
signal lit_changed(lit: bool)

const GROUP: StringName = &"light_attractors"

## Where the flashlight will point toward (typically center mass of whatever is attracting)
@export var target: Node3D
## Lock the flashlight onto this when the beam passes over it (enemies).
## Off = only attracts while targeted for interaction (pages).
@export var attract_when_lit: bool = false

var lit: bool = false


func _ready() -> void:
	set_attractable(attract_when_lit)


## Lets owners turn attraction on/off.
func set_attractable(value: bool) -> void:
	if value:
		add_to_group(GROUP)
	else:
		remove_from_group(GROUP)


## Called by PlayerFlashlightAttract.
func set_lit(value: bool) -> void:
	if lit == value:
		return
	lit = value
	lit_changed.emit(lit)
