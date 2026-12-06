class_name PageChanceSpawnRule
extends SpawnRule
## Has a chance to spawn every time a page is collected.

@export_range(0.0, 1.0) var chance: float = 0.25


func create_trigger(_profile: EnemyProfile) -> SpawnTrigger:
	return Trigger.new(self)


class Trigger extends SpawnTrigger:
	var _rule: PageChanceSpawnRule

	func _init(rule: PageChanceSpawnRule) -> void:
		_rule = rule

	func page_collected(_total: int) -> void:
		if randf() < _rule.chance:
			spawn_requested.emit()
