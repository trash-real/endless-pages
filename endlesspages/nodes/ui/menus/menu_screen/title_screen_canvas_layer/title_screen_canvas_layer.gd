extends MenuScreen

const LEVEL: PackedScene = preload("uid://cmfdtq1nrum3s")


func _on_play_pressed() -> void:
	LevelLoader.instance.load_level_packed(LEVEL)
	_menu.close_current_menu()
	#_menu.open_menu(MainMenu.Menu.PLAY)


## Quit game
func _on_quit_pressed() -> void:
	_menu.open_menu(MainMenu.Menu.EXIT)
	await _menu.menu_closed
	get_tree().quit()
