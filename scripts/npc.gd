extends RigidBody2D
class_name NPC

var can_show_bubble = false:
	set(value):
		can_show_bubble = value
		
		
var chat_bubble

var npc_name = Global.get_npc_name()

var health = 100
var drunkness = 0.1


var anger = 0:
	
	
	set(value):
		anger = clampf(value, 0.0, 1.0)
		
		var anger_percent = anger/1
		$ColorRect.modulate = Color.WHITE.lerp(
			Color(1.0, 0.2, 0.2),
			anger_percent)
			
		if value>0:
			say("😡")
		else:
			say('😊')
			
var state = Enums.states.IDLE
var action_id
			
			
var interaction = null	

var mood = {
	
	"temper": randf()*2,
	"sensitivity": randf()*2,
	
}

var actions_to_func = {
	"WANDER": start_WANDER,
	"SOCIALIZE": start_SOCIALIZE,
	"FIGHT": start_FIGHT,
	"DRINK": start_DRINK
}





var moves = {
	"WANDER": 0,
	"SOCIALIZE" : 0.3,
	"FIGHT": 0,
	"DRINK": 0
}


var THROWN = false:
	set(value):
		THROWN = value
		if THROWN == true and not HELD:
			cancel_action()
			self.mass = 1
			self.linear_velocity = Vector2.ZERO
			self.angular_velocity = 0.0
			self.remove_collision_exception_with(self)
			self.physics_material_override.bounce = 0.8
			self.physics_material_override.friction = 0
			self.physics_material_override.absorbent = false
			
			
			self.add_anger(0.2*maxf(get_multiplier(LAST_THROWN_FORCE,1000),1)) # the 1000 is the max force, chang when needed
			self.add_log("Got THROWN by the bouncer" , (get_anger_calc(0.2*maxf(get_multiplier(LAST_THROWN_FORCE,1000),1))))
		else:
			self.mass = 15
			self.physics_material_override.friction = 1
			self.physics_material_override.bounce = 0
			self.physics_material_override.absorbent = true
			
var HELD = false:
	set(value):
		HELD = value
		if HELD == true:
			cancel_action()
			self.add_anger(0.1)
			self.add_log("Got picked up by the bouncer",(get_anger_calc(0.1)))
			
			
			
			

var LAST_THROWN_FORCE = 0 
		
var logs = []	
			
			
var rng = RandomNumberGenerator.new()
			
#mood and the vibe of the club shld affect how fast anger go up and anger decides thier behavior

func disable_chat_bubble():
	chat_bubble.hide()
	
	
func show_name():
	$Holder/Name.show()

func hide_name():
	$Holder/Name.hide()
	
func add_log(message: String, anger: float):
		logs.append({
		"message": message,
		"anger": snappedf(anger, 0.01)
		})
	
func say(text):
	if can_show_bubble:
		chat_bubble.show_text(text)
		chat_bubble.show()
		$BubbleTimer.start(2.5)

func force_say(text,npc1,npc2): # says the text if one of the npc can say it, so if ur in ranger of one while both are talkn u cna see btoh
	if npc1.can_show_bubble or npc2.can_show_bubble:
		chat_bubble.show_text(text)
		chat_bubble.show()
		$BubbleTimer.start(2.5)

func get_multiplier(value, max_value): # the hiogher = highher and lower equals lower but never 0 one
	var percentage = float(value) / max_value
	return 0.2 + (percentage * 1.8)

	
func _body_entered(hit):
	if not hit is NPC:
		return
	if hit.linear_velocity.length()>3:
		add_log("Bouncer hit me with a random dude",-0.1)
		self.add_anger(0.1)
		cancel_action()

func _ready():
	
	chat_bubble = $ChatBubble
	sleeping_state_changed.connect(_on_sleeping_changed)
	$Chatbubble_Area.body_entered.connect(_chat_bubble_entered)
	$Chatbubble_Area.body_exited.connect(_chat_bubble_exited)
	$BubbleTimer.timeout.connect(disable_chat_bubble)
	
	$Hitbox.body_entered.connect(_body_entered)
	
	
	print("temper: ",self.mood["temper"])
	$Holder/Name.text = npc_name

func _chat_bubble_exited(body):
	if body is PLAYER:
		can_show_bubble = false
		
		

func _chat_bubble_entered(body):
	if body is PLAYER:
		can_show_bubble = true
		
		
	
func _on_sleeping_changed():
	if sleeping and THROWN:
		THROWN = false	
	

func get_anger_calc(amount):
	return (amount * mood["temper"]) * Global.get_vibe_multiplier()


func add_anger(anger_amount):
	var value_to_add = (anger_amount * mood["temper"]) * Global.get_vibe_multiplier()
	anger += value_to_add
	
func add_drunkness(amount):
	drunkness += minf(amount * mood["sensitivity"],1)
	
	
	
	
	
func choose_next_move():
	moves["FIGHT"] = anger+(drunkness*0.5)
	moves["DRINK"] = drunkness 
	
	var weights = moves.values()
	
	var chosen_i = rng.rand_weighted(weights)
	var chosen_move = moves.keys()[chosen_i]

	
	
	actions_to_func[chosen_move].call()
	
		

func cancel_action():
	self.state = Enums.states.IDLE
	if interaction:
		InteractionHandler.cancel_interaction(interaction)
	
	
	
#Variables for the state thingies

var next_state = Enums.states.IDLE


var wander_target
var max_wander_time = 6
var wander_time = max_wander_time
var wander_speed = 70
	

func start_WANDER():
	var random_direction = Vector2.RIGHT.rotated(randf_range(0, TAU))
	var distance = randf_range(50, 200)
	wander_time = max_wander_time
	wander_target = global_position + random_direction * distance

	self.state = Enums.states.WANDERING
	
func start_SOCIALIZE():
	
	var npcs = get_tree().get_nodes_in_group("npc")
	var closest = null
	var closest_npc = null
	for npc in npcs:
		if npc == self or npc.HELD or npc.THROWN or npc.state not in [Enums.states.IDLE,Enums.states.WANDERING, Enums.states.SOCIALIZE] and npc.interaction != null:
			continue
			
			
		var distance = global_position.distance_to(npc.global_position)
		if closest == null or distance<closest:
			closest = distance
			closest_npc = npc
			
	if not closest or closest>200:

		cancel_action()
		return
	
	
	closest_npc.cancel_action()
	InteractionHandler.add_interaction(self,closest_npc)
		
	
	
	
func move_to(location):
	pass	

	
func start_DRINK():
	pass
	
func start_FIGHT():
	pass
	

	
	
func WANDER(delta):
	wander_time -= delta
	if wander_time<=0:
		self.state = Enums.states.IDLE

	var dir = global_position.direction_to(wander_target)
	
	global_position += dir * wander_speed * delta

	if global_position.distance_to(wander_target) < 5:
		linear_velocity = Vector2.ZERO
		self.state = Enums.states.IDLE

func SOCIALIZE(delta):
	pass

func DRINK(delta):
	pass
	
	
	
	
func FIGHT(delta):
	pass
	






	



var decision_time = 3
func _physics_process(delta: float) -> void:
	match self.state:
		Enums.states.IDLE:
			if state != Enums.states.IDLE or THROWN or HELD:
				return
		
			decision_time-= delta
	
			if decision_time>0:
				return
		
			decision_time = 3
			
			
			choose_next_move()
			
		Enums.states.WANDERING:
			WANDER(delta)
	
	
	
		
	
	
	
