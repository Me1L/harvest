extends RigidBody2D
class_name NPC


var health = 100
var anger = 0.1:
	set(value):
		anger = minf(value,1)
		
		var anger_percent = anger/1
		$ColorRect.modulate = Color.WHITE.lerp(
			Color(1.0, 0.2, 0.2),
			anger_percent)
			
		
		
		
var drunkness = 0.1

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


var THROWN = false:
	set(value):
		THROWN = value
		if THROWN == true:
			self.add_anger(0.2*maxf(get_multiplier(LAST_THROWN_FORCE,1000),1)) # the 1000 is the max force, chang when needed

var HELD = false:
	set(value):
		HELD = value
		if HELD == true:
			self.add_anger(0.1)

var LAST_THROWN_FORCE = 0 
			
			
#mood and the vibe of the club shld affect how fast anger go up and anger decides thier behavior


func get_multiplier(value, max_value): # the hiogher = highher and lower equals lower but never 0 one
	var percentage = float(value) / max_value
	return 0.2 + (percentage * 1.8)

func holding_changed(new_hold):
	pass


func _ready():
	sleeping_state_changed.connect(_on_sleeping_changed)
	get_node("/root/Main/Player").holding_changed.connect(holding_changed)
	print("temper: ",self.mood["temper"])
	
func _on_sleeping_changed():
	if sleeping and THROWN:
		THROWN = false	
	

func add_anger(anger_amount):
	var value_to_add = (anger_amount * mood["temper"]) * Global.get_vibe_multiplier()
	print("adding anger: ",value_to_add)
	anger += value_to_add
	
func add_drunkness(amount):
	drunkness += minf(amount * mood["sensitivity"],1)
	
func choose_next_move():
	moves["FIGHT"] += anger+(drunkness*0.5)
	moves["DRINK"] += drunkness 
	


func _physics_process(delta: float) -> void:
	pass
