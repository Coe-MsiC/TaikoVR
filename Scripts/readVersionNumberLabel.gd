extends Label3D

func _ready() -> void:
	var version := str(ProjectSettings.get_setting("application/config/version", "0.1"))
	text = "v%s" % version
