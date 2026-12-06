@abstract
class_name SpawnTrigger
extends RefCounted
## Runtime state for one SpawnRule on one active roster enemy.
## Created by EnemyDirector when the enemy becomes active; freed with the round.

signal spawn_requested


## Called once when the enemy joins the active roster.
func start() -> void:
	pass


func tick(_delta: float) -> void:
	pass


func page_collected(_total: int) -> void:
	pass
