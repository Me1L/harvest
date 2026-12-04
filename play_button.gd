extends RichTextLabel

var tween: Tween

func _ready():
	await get_tree().process_frame
	pivot_offset = size / 2
	mouse_entered.connect(_on_hover)
	mouse_exited.connect(_on_exit)
	
	
func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			GameManager.tutorial = false
			get_tree().change_scene_to_file("res://main.tscn")
			accept_event()
			GameManager.start_new_game()
			
			

func _on_hover():
	animate_scale(Vector2(1.12, 1.12))




func _on_exit():
	animate_scale(Vector2.ONE)


func animate_scale(target: Vector2):
	if tween:
		tween.kill()

	tween = create_tween()
	tween.tween_property(self, "scale", target, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
