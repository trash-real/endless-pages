class_name AdaptiveMusicPlayer
extends AudioStreamPlayer
## Plays a song made of stems and fades stems in/out as the round progresses.
##
## The song is an [AudioEvent] that specifically has an [AudioStreamSynchronized] stream.

## Emitted when playback crosses into a new section (includes looping back to the start).
signal section_started(index: int)

const SILENT_DB: float = -80.0
const SILENT_LEVEL: float = 0.0001

## Stream must be an AudioStreamSynchronized. Bus and volume come from the event.
@export var event: AudioEvent
## Stems playing from the start of the round.
@export_range(0, 32) var base_stems: int = 0
## Leave empty for instant changes.
@export var fade_in: TweenSettings
## Leave empty for instant changes.
@export var fade_out: TweenSettings
## Only applies if base_stems is zero.
@export var first_page_delay: float = 1.0

@export_group("Sections")
## Off = add/remove stems immediately.
@export var quantize: bool = true
## Length of a section in bars. Sections must be regular (e.g. every 8 bars).
@export var bars_per_section: int = 8
## Use instead of the stems' imported BPM. 0 = use the imported BPM.
@export var bpm_override: float = 0.0

var _sync: AudioStreamSynchronized
var _levels: PackedFloat32Array  # linear 0-1 per stem
var _tweens: Array[Tween] = []
var _active_count: int = 0

var _section_length: float = 0.0  # seconds
var _last_section: int = 0
var _pending_count: int = -1  # -1 = nothing waiting


func _ready() -> void:
	assert(event != null, "AdaptiveMusicPlayer needs an AudioEvent.")
	var source := event.stream as AudioStreamSynchronized
	assert(source != null, "AdaptiveMusicPlayer's AudioEvent stream must be an AudioStreamSynchronized.")
	
	event.apply_to(self)
	_sync = source.duplicate()
	stream = _sync
	
	var count := _sync.stream_count
	_levels.resize(count)
	_tweens.resize(count)
	_active_count = mini(base_stems, count)
	for i in count:
		_set_level(1.0 if i < _active_count else 0.0, i)
	
	_section_length = _calculate_section_length()


func _process(_delta: float) -> void:
	if not playing or _section_length <= 0.0:
		return
	
	# time_since_last_mix makes the position accurate between audio mixes
	var position := get_playback_position() + AudioServer.get_time_since_last_mix()
	var section := floori(position / _section_length)
	if section == _last_section:
		return
	
	_last_section = section
	if _pending_count >= 0:
		_apply_stems(_pending_count)
		_pending_count = -1
	section_started.emit(section)


## Starts the song.
func start() -> void:
	_last_section = 0
	if base_stems > 0:
		play()


## Maps 0-1 progress onto the stems after the base ones.
func set_progress(pages: int) -> void:
	set_active_stems(base_stems + pages)
	
	if not playing:
		await get_tree().create_timer(first_page_delay).timeout
		play()


## Fades in the first count stems and fades out the rest.
func set_active_stems(count: int) -> void:
	count = clampi(count, 0, _sync.stream_count)
	if quantize and playing and _section_length > 0.0:
		_pending_count = count # latest request wins
		return
	_apply_stems(count)


func _apply_stems(count: int) -> void:
	if count == _active_count:
		return
	_active_count = count
	for i in _sync.stream_count:
		_fade(i, 1.0 if i < count else 0.0)


func _fade(index: int, target: float) -> void:
	if is_equal_approx(_levels[index], target):
		return

	var settings := fade_in if target > _levels[index] else fade_out
	if settings == null:
		_set_level(target, index)
		return

	_tweens[index] = Shortcuts.recreate_tween(_tweens[index], self)
	_tweens[index].tween_method(_set_level.bind(index), _levels[index], target, settings.time)\
		.set_ease(settings.ease).set_trans(settings.trans)


## Fade in linear volume (sounds smoother than tweening dB)
func _set_level(level: float, index: int) -> void:
	_levels[index] = level
	_sync.set_sync_stream_volume(index, linear_to_db(level) if level > SILENT_LEVEL else SILENT_DB)


## Reads BPM and beats-per-bar from the first stem's import settings.
func _calculate_section_length() -> float:
	var stem := _sync.get_sync_stream(0)
	var bpm: float = bpm_override
	if bpm <= 0.0 and stem != null and stem.get("bpm") != null:
		bpm = stem.get("bpm")
	if bpm <= 0.0:
		push_warning("AdaptiveMusicPlayer: no BPM found. Stem changes won't be quantized. Set bpm_override.")
		return 0.0
	
	var bar_beats: int = 4
	if stem.get("bar_beats") != null and stem.get("bar_beats") > 0:
		bar_beats = stem.get("bar_beats")
	
	return bars_per_section * bar_beats * 60.0 / bpm
