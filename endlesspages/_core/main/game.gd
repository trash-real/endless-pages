class_name Game
extends Node
## Handles the managing the entire game and tracks state of it.
##
## Wires systems together and passes things between them.[br]
## Systems signal up to Game and Game calls down into them.

enum State {
	MENU = 0,
	PLAYING = 1,
}

const TRANSITIONS: Dictionary = {
	State.MENU: [State.PLAYING],
	State.PLAYING: [State.MENU],
}

const SESSION_SCENE: PackedScene = preload("res://_core/session/session.tscn")
# TODO: get from saved map selection once there's more than one map
const MAP: PackedScene = preload("uid://cmfdtq1nrum3s")
# TODO: get from saved character selection
const CHARACTER: CharacterProfile = preload("uid://ce15tggqnm1nu")
# TODO: get from roster selection
const TEST_ROSTER: Array = [preload("uid://uigliihdxc7b")]  # eprofile_chaser

var state: StateMachine = StateMachine.new(State.MENU, TRANSITIONS)

var _run: Run
var _session: Session

@onready var _main_menu: MainMenu = $MainMenu


func _ready() -> void:
	_main_menu.play_requested.connect(_on_play_requested)
	_main_menu.quit_requested.connect(_on_quit_requested)
	state.changed.connect(_on_state_changed)

	_enter_state(state.get_state())


func _unhandled_input(event: InputEvent) -> void:
	# TODO: make a pause menu
	if event.is_action_pressed("ui_cancel") and state.get_state() == State.PLAYING:
		get_viewport().set_input_as_handled()
		state.request(State.MENU)


#region States
func _on_state_changed(from: int, to: int) -> void:
	_exit_state(from)
	_enter_state(to)


func _enter_state(s: int) -> void:
	match s:
		State.MENU:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_main_menu.open_menu_instant(MainMenu.Menu.TITLE)
		State.PLAYING:
			_main_menu.close_current_menu()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			
			_run = Run.new()
			_run.character_profile = CHARACTER.duplicate(true)
			for profile: EnemyProfile in TEST_ROSTER:
				_run.roster.append(profile.duplicate())
			
			_start_session()


func _exit_state(s: int) -> void:
	match s:
		State.PLAYING:
			_end_session()
			_run = null
#endregion


#region Sessions
func _start_session() -> void:
	_session = SESSION_SCENE.instantiate() as Session
	_session.setup(_run, MAP)
	_session.round_cleared.connect(_on_round_cleared)
	_session.player_caught.connect(_on_player_caught)
	add_child(_session)


func _end_session() -> void:
	if not is_instance_valid(_session):
		return
	remove_child(_session)
	_session.queue_free()
	_session = null
	Constraints.clear()


func _next_round() -> void:
	if state.get_state() != State.PLAYING:
		return
	_end_session()
	_start_session()
#endregion


#region Signals up
func _on_play_requested() -> void:
	state.request(State.PLAYING)


func _on_quit_requested() -> void:
	get_tree().quit()


func _on_round_cleared(pages_collected: int) -> void:
	_run.complete_round(pages_collected)
	_next_round.call_deferred()


func _on_player_caught(_by: EnemyProfile) -> void:
	# TODO: jumpscare & death screen
	state.request.call_deferred(State.MENU)
#endregion
