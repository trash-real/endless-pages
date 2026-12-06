class_name Session
extends Node
## One round of play, created by Game and freed when the round ends.

signal round_cleared(pages_collected: int)
signal player_caught(by: EnemyProfile)

enum State {
	BEGIN,
	PLAYING,
	END,
}

var _run: Run
var _map_scene: PackedScene
var _map: Map

@onready var _page_manager: PageManager = $PageManager
@onready var _enemy_director: EnemyDirector = $EnemyDirector
@onready var _music: AdaptiveMusicPlayer = $AdaptiveMusicPlayer
@onready var _page_hud: PageCollectionCanvasLayer = $InGameUI/PageCollectionCanvasLayer


## Called before adding to the tree
func setup(run: Run, map_scene: PackedScene) -> void:
	_run = run
	_map_scene = map_scene


func _ready() -> void:
	_map = _map_scene.instantiate()
	add_child(_map)
	
	_page_manager.page_taken.connect(_on_page_taken)
	_page_manager.setup(_map)
	
	_page_hud.set_required_pages(_run.pages_required())
	
	var player := _map.spawn_player(_run.character_profile.stats)
	
	_enemy_director.player_caught.connect(player_caught.emit)
	_enemy_director.setup(_run.roster, _map, player)
	
	_music.start()


func _on_page_taken(page: Page) -> void:
	var collected := _page_manager.get_total_collected()
	_page_hud.show_page_collected(page, collected)
	_music.set_progress(collected)
	
	if collected == _run.pages_required():
		round_cleared.emit(collected)
		return
	
	_enemy_director.on_page_collected(collected)
