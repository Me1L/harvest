extends Button

func go_back():
	get_tree().call_deferred("change_scene_to_file", "res://main.tscn")
	

func _ready() -> void:
	self.pressed.connect(go_back)
