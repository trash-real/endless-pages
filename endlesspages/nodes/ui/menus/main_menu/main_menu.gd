class_name MainMenu
extends Node
## Manages opening/closing menus in the title screen and transitioning between them.

signal play_requested
signal quit_requested

# Settings is more of a pop-up than of a menu so it is not here.
enum Menu { TITLE, PLAY, }

const MENU_SCENES: Dictionary[Menu, PackedScene] = {
	Menu.TITLE: preload("uid://bj6jtexourpfa"),
}

var _current_menu: MenuScreen


func open_menu(new: Menu) -> void:
	close_current_menu()
	
	var menu: MenuScreen = MENU_SCENES[new].instantiate()
	menu.initialize(self)
	add_child(menu)
	_current_menu = menu


func open_menu_instant(new: Menu) -> void:
	close_current_menu()
	
	var menu: MenuScreen = MENU_SCENES[new].instantiate()
	menu.initialize(self)
	add_child(menu)
	_current_menu = menu


func close_current_menu() -> void:
	if is_instance_valid(_current_menu):
		await play_close_anim()
		_current_menu.queue_free()


func play_close_anim() -> void:
	pass
