@abstract
class_name EnemyComponent
extends Component
## A [Component] specific to enemies. This is the enemy equivalent of [PlayerComponent].

## Switch off while the WORLD_FROZEN Constraint is active.
@export var respect_world_freeze: bool = true

var _core: EnemyCore


func init() -> void:
	_core = EnemyCore.find_in(_host.node)
	assert(_core != null, "EnemyComponent requires an EnemyCore on the enemy root.")


func _is_active() -> bool:
	if not super():
		return false
	return not (respect_world_freeze and Constraints.has(Constraint.Type.WORLD_FROZEN))
