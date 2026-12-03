extends Area2D


func _ready() -> void:
	self.body_entered.connect(on_body_enter)
	
	
func on_body_enter(hit):
	if not hit is NPC and not hit is PLAYER:
		return
		
	hit.current_area = "Diner
	"
	
