class_name EnemyProfile
extends Profile
## Resource that contains all information needed about an enemy.

enum EnemyType { WORLD, SCREEN, }

@export var scene: PackedScene
@export var type: EnemyType
@export_range(0, 20) var level: int = 0
## When this enemy spawns once it's active. Multiple rules combine.
@export var spawn_rules: Array[SpawnRule] = []
## Spawn requests are ignored while this many are alive. 0 = no limit.
@export var max_alive: int = 1
@export_group("3D")
@export var spawn_min_distance: float = 20.0
