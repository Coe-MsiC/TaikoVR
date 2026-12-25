# -- Updater.gd --
# MIT Licence

extends Node

@export_file("*.tscn") var next_scene_path: String

func _ready() -> void:
	var xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		get_viewport().use_xr = true
		
	ensure_user_dir()
	
	await get_tree().create_timer(2.5).timeout
	if next_scene_path:
		get_tree().change_scene_to_file(next_scene_path)

func ensure_user_dir(dir_name: String = "Beatmaps") -> Error:
	var dir := DirAccess.open("user://")
	if dir == null:
		return DirAccess.get_open_error()
	if not dir.dir_exists(dir_name):
		return dir.make_dir(dir_name)
	return OK
