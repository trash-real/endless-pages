class_name GravityComponent
extends Component
## Component that applies gravity to a CharacterBody3D.

var _target: CharacterBody3D


func _validate() -> bool:
	return _host.node is CharacterBody3D


func init() -> void:
	_target = _host.node


func physics_tick(delta: float) -> void:
	if not _target.is_on_floor():
		_target.velocity += _target.get_gravity() * delta
