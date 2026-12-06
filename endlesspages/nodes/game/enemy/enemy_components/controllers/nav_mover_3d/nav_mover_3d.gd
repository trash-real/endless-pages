class_name NavMover3D
extends EnemyComponent
## Controller: Moves a CharacterBody3D along a NavigationAgent3D path.
##
## Never decides where to go, the brain should call go_to() / follow() / stop().

@export var agent: NavigationAgent3D
@export var speed: float = 3.0
## Higher = reaches speed faster.
@export var acceleration: float = 8.0
## Seconds between path updates while following a moving target.
@export var repath_interval: float = 0.25

var _body: CharacterBody3D
var _follow_target: Node3D
var _repath_timer: float = 0.0


func _validate() -> bool:
	return _host.node is CharacterBody3D


func init() -> void:
	super()
	_body = _host.node


func go_to(pos: Vector3) -> void:
	_follow_target = null
	agent.target_position = pos


func follow(target: Node3D) -> void:
	_follow_target = target
	_repath_timer = 0.0


func stop() -> void:
	_follow_target = null
	agent.target_position = _body.global_position


func is_idle() -> bool:
	return not is_instance_valid(_follow_target) and agent.is_navigation_finished()


func tick(delta: float) -> void:
	if not is_instance_valid(_follow_target):
		return
	_repath_timer -= delta
	if _repath_timer <= 0.0:
		_repath_timer = repath_interval
		agent.target_position = _follow_target.global_position


func physics_tick(delta: float) -> void:
	var direction := Vector3.ZERO
	if not agent.is_navigation_finished():
		direction = _body.global_position.direction_to(agent.get_next_path_position())
		direction.y = 0.0
		direction = direction.normalized()
	var weight := Shortcuts.get_lerp_delta(acceleration, delta)
	_body.velocity.x = lerpf(_body.velocity.x, direction.x * speed, weight)
	_body.velocity.z = lerpf(_body.velocity.z, direction.z * speed, weight)


func deactivate() -> void:
	_body.velocity.x = 0.0
	_body.velocity.z = 0.0
