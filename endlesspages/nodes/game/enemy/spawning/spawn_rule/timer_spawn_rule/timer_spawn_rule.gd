class_name TimerSpawnRule
extends SpawnRule
## Spawns every interval +- variance (in seconds).

@export var interval: float = 30.0
@export var variance: float = 5.0
## Spawn immediately when activated instead of waiting one interval.
@export var spawn_on_start: bool = false


func create_trigger(_profile: EnemyProfile) -> SpawnTrigger:
	return Trigger.new(self)


class Trigger extends SpawnTrigger:
	var _rule: TimerSpawnRule
	var _time_left: float = 0.0

	func _init(rule: TimerSpawnRule) -> void:
		_rule = rule

	func start() -> void:
		if _rule.spawn_on_start:
			spawn_requested.emit()
		_reset()

	func tick(delta: float) -> void:
		_time_left -= delta
		if _time_left <= 0.0:
			spawn_requested.emit()
			_reset()

	func _reset() -> void:
		_time_left = maxf(0.1, randf_range(_rule.interval - _rule.variance, _rule.interval + _rule.variance))
