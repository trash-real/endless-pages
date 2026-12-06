class_name AudioEvent
extends Resource
## Holds all data related to an audio clip.

@export var stream: AudioStream = null
@export var volume_db: float = 0.0
@export var bus: StringName = "SFX"


## Works on AudioStreamPlayer, AudioStreamPlayer2D and AudioStreamPlayer3D.
func apply_to(player: Node) -> void:
	player.stream = stream
	player.bus = bus
	player.volume_db = volume_db
