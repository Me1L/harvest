extends Label

var hint_tween
func _ready():
	GameManager.hint_requested.connect(show_hint)
	self.modulate.a = 0.0
	self.visible = false

func show_hint(message):
	if hint_tween:
		hint_tween.kill()

	self.text = message
	self.visible = true
	self.modulate.a = 0.0

	hint_tween = create_tween()
	hint_tween.tween_property(self, "modulate:a", 1.0, 0.3)
	hint_tween.tween_interval(3.0)
	hint_tween.tween_property(self, "modulate:a", 0.0, 0.5)
	hint_tween.tween_callback(func(): visible = false)
	
