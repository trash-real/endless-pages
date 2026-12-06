@abstract
class_name SpawnRule
extends Resource
## Decides when an active enemy spawns.
## Creates a SpawnTrigger with custom logic to determine when.

@abstract func create_trigger(profile: EnemyProfile) -> SpawnTrigger
