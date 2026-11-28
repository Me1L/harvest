extends RigidBody2D
class_name NPC


var health = 100
var anger = 0
var drunkness = 0

var mood = {
	
	"temper": randf()*2,
	"sensitivity": randf()*2,
	
}


enum state {
	IDLE,
	WANDER,
	SOCIALIZE,
	FIGHT
}

var moves = {
	"WANDER": 0.2,
	"SOCIALIZE" : 0.3,
	"FIGHT": 0,
	"DRINK": 0.3
}


var THROWN = false
#mood and the vibe of the club shld affect how fast anger go up and anger decides thier behavior





func _ready() -> void:
	pass


func add_anger(anger_amount):
	anger += minf(anger_amount * mood["temper"],1)
	
func add_drunkness(amount):
	drunkness += minf(amount * mood["sensitivity"],1)
	
func choose_next_move():
	moves["FIGHT"] += anger+(drunkness*0.5)#+vibes -- add the global vibes 
	moves["DRINK"] += drunkness 
	



func _process(delta: float) -> void:
	if self.sleeping:
		self.THROWN = false
	
