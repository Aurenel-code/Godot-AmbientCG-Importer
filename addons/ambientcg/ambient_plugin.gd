@tool
extends EditorPlugin

const AMBIENT_UI_SCENE = preload("res://addons/ambientcg/ui/main/ambient_ui.tscn")
const MAIN_AUTOLOAD_NAME = "AmbientCG"
const MAIN_AUTOLOAD_PATH = "res://addons/ambientcg/ambient_cg.gd"

var main_panel_instance
# Godot 4.8 turned main screens into docks. The dock is only created there;
# older versions use the main screen methods below. EditorDock is looked up
# by name so the plugin still parses on versions without it.
var _dock


func _enter_tree() -> void:
	add_autoload_singleton(MAIN_AUTOLOAD_NAME, MAIN_AUTOLOAD_PATH)

	main_panel_instance = AMBIENT_UI_SCENE.instantiate()
	if _has_main_screen_docks():
		_dock = ClassDB.instantiate("EditorDock")
		_dock.title = _get_plugin_name()
		_dock.dock_icon = _get_plugin_icon()
		_dock.available_layouts = (
			_dock_constant("DOCK_LAYOUT_MAIN_SCREEN") | _dock_constant("DOCK_LAYOUT_FLOATING")
		)
		_dock.default_slot = _dock_constant("DOCK_SLOT_MAIN_SCREEN")
		_dock.add_child(main_panel_instance)
		call("add_dock", _dock)
	else:
		EditorInterface.get_editor_main_screen().add_child(main_panel_instance)
		_make_visible(false)


func _exit_tree() -> void:
	if _dock:
		call("remove_dock", _dock)
		_dock.queue_free()
		_dock = null
	elif main_panel_instance:
		main_panel_instance.queue_free()

	remove_autoload_singleton(MAIN_AUTOLOAD_NAME)


# The editor asks this before the plugin enters the tree, so it cannot
# depend on whether the dock was created yet.
func _has_main_screen() -> bool:
	return not _has_main_screen_docks()


func _make_visible(visible: bool) -> void:
	if main_panel_instance:
		main_panel_instance.visible = visible


func _get_plugin_name() -> String:
	return "AmbientCG"


func _get_plugin_icon() -> Texture2D:
	return EditorInterface.get_editor_theme().get_icon("ResourcePreloader", "EditorIcons")


static func _has_main_screen_docks() -> bool:
	return (
		ClassDB.class_exists("EditorDock")
		and ClassDB.class_has_integer_constant("EditorDock", "DOCK_SLOT_MAIN_SCREEN")
	)


static func _dock_constant(constant_name: String) -> int:
	return ClassDB.class_get_integer_constant("EditorDock", constant_name)
