extends RigidBody2D
class_name NPC
var door
@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
var can_show_bubble = false:
	set(value):
		can_show_bubble = value
		
		
var chat_bubble

var npc_name = Global.get_npc_name()

var health = randi_range(100,200):
	set(value):
		health = value
		print('took damage i thinkj')
		if value <= 0:
			print(self.npc_name+" is dead")
			say("🪦")
			self.state = Enums.states.DEAD
			self.remove_from_group("npc")
			self.add_to_group("dead")


	
	
var personality_string = ""
var drunkness = 0.1
var anger = 0:
	
	
	set(value):
		if self.state == Enums.states.DEAD:
			return
		anger = clampf(value, 0.0, 1.0)
		
		var anger_percent = anger/1
		$ColorRect.modulate = Color.WHITE.lerp(
			Color(1.0, 0.2, 0.2),
			anger_percent)
			
			
			
		if value>0:
			say("😡")
			
		elif self.state == Enums.states.FIGHTING and value<0:
			say("😈")
		else:
			say('😊')
			
var state = Enums.states.IDLE
var action_id
			
var interaction = null	

var mood = {
	
	"temper": randf()*2,
	
	
}

var actions_to_func = {
	"WANDER": start_WANDER,
	"SOCIALIZE": start_SOCIALIZE,
	"FIGHT": start_FIGHT,
}





var moves = {
	"WANDER": 0.3,
	"SOCIALIZE" : 0.3,
	"FIGHT": 0.05,
}


var THROWN = false:
	set(value):
		THROWN = value
		if self.state == Enums.states.DEAD:
			return
		if THROWN == true and not HELD:
			cancel_action()
			if fight_target:
				fight_target.cancel_action()
				fight_target.state = Enums.states.IDLE
			self.mass = 1
			self.linear_velocity = Vector2.ZERO
			self.angular_velocity = 0.0
			self.remove_collision_exception_with(self)
			self.physics_material_override.bounce = 0.8
			self.physics_material_override.friction = 0
			self.physics_material_override.absorbent = false
			self.cancel_action()
			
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
		if self.state == Enums.states.DEAD:
			return
		if HELD == true:
			if fight_target:
				fight_target.cancel_action()
				fight_target.state = Enums.states.IDLE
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
	
const max_log = 8
	
func add_log(message: String, anger: float):
	logs.append({
		"message": message,
		"anger": snappedf(anger, 0.01)
	})


	if logs.size() > max_log:
		logs.pop_front()
		
func say(text):
	if self.state == Enums.states.DEAD:
		return
	chat_bubble.show_text(text)
	chat_bubble.show()
	$BubbleTimer.start(2.5)
	
func force_say(text,npc1,npc2): # says the text if one of the npc can say it, so if ur in ranger of one while both are talkn u cna see btoh
	if self.state == Enums.states.DEAD:
		return
		
	chat_bubble.show_text(text)
	chat_bubble.show()
	$BubbleTimer.start(2.5)

func get_multiplier(value, max_value): # the hiogher = highher and lower equals lower but never 0 one
	var percentage = float(value) / max_value
	return 0.2 + (percentage * 1.8)

	
func _body_entered(hit):
	if not hit is NPC:
		return
	if hit.linear_velocity.length()>20 and (hit.HELD or hit.THROWN) :
		add_log("Bouncer hit me with a random dude",0.1)
		self.add_anger(0.1)
		cancel_action()

var physical_color = "[color=#FF6666]" # Red
var economical_color = "[color=#75D99A]" # Green
var good_color = "[color=#80C8FF]" # Light blue

var end_color = "[/color]"

func fill_personality_string():
	personality_string = ""

	if mood["temper"] < 0.5:
		personality_string += " | " + good_color + "Saint" + end_color 	+" | "
	if mood["temper"]>1.3:
		personality_string += " | " + physical_color + "Short Tempered" + end_color + " | "
		

func _ready():
	
	chat_bubble = $ChatBubble
	sleeping_state_changed.connect(_on_sleeping_changed)
	$Chatbubble_Area.body_entered.connect(_chat_bubble_entered)
	$Chatbubble_Area.body_exited.connect(_chat_bubble_exited)
	$BubbleTimer.timeout.connect(disable_chat_bubble)
	
	$Hitbox.body_entered.connect(_body_entered)
	
	door = get_tree().get_first_node_in_group("door")
	
	print("temper: ",self.mood["temper"])
	$Holder/Name.text = npc_name
	self.fill_personality_string()
	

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
	print(moves)
	if self.state == Enums.states.DEAD:
		return
	if leaving:
		return "start_LEAVE"
	
	moves["FIGHT"] = 0.05 + anger # 0.05 being the normal anger value
	
	var weights = moves.values()
	
	var chosen_i = rng.rand_weighted(weights)
	var chosen_move = moves.keys()[chosen_i]

	
	
	actions_to_func[chosen_move].call()
	
		

func cancel_action():
	if self.state != Enums.states.DEAD:
		self.state = Enums.states.IDLE
	
	
	
#Variables for the state thingies

var moving_data = {
	
}

var wander_target
var max_wander_time = 6
var wander_time = max_wander_time
var wander_speed = 70
	
var target

var fight_target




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
		if npc == self or npc.HELD or npc.THROWN:
			continue

		if npc.state not in [Enums.states.IDLE, Enums.states.WANDERING]:
			continue

		if npc.interaction != null:
			continue
			
			
			
		var distance = global_position.distance_to(npc.global_position)
		if closest == null or distance<closest:
			closest = distance
			closest_npc = npc
			
	if not closest or closest>200:
		print('canceling interaction')
		cancel_action()
		return
		
	move_to(closest_npc,50,SOCIALIZE,[closest_npc])
	
	
var max_walk_try = 10
var walk_time = max_walk_try

func PathFind(target_position: Vector2):
	nav_agent.target_position = target_position
	
	
func start_LEAVE():
	if self.state == Enums.states.DEAD:
		return
	
	
	self.cancel_interaction(interaction)
	self.state = Enums.states.LEAVING
	
	move_to(door,0,null,null)
	

	
func WALK(delta):
	var target = moving_data.get("target")

	if not is_instance_valid(target):
		cancel_action()
		moving_data.clear()
		return

	walk_time -= delta

	if walk_time <= 0:
		walk_time = max_walk_try
		moving_data.clear()
		cancel_action()
		return

	if nav_agent.target_position.distance_to(target.global_position) > 8:
		PathFind(target.global_position)

	if global_position.distance_to(target.global_position) <= moving_data["stop_dist"]:
		var callback = moving_data["function"]
		var args = moving_data["args"]

		moving_data.clear()

		if callback:
			callback.callv(args)
		return

	var next_position = nav_agent.get_next_path_position()
	var direction = global_position.direction_to(next_position)

	if direction.length_squared() > 0:
		global_position += direction * wander_speed * delta
		
		
func move_to(target: Node2D, stop_dist, function, args):
	state = Enums.states.WALKING

	moving_data["target"] = target
	moving_data["stop_dist"] = stop_dist
	moving_data["function"] = function
	moving_data["args"] = args

	walk_time = max_walk_try

	nav_agent.target_desired_distance = maxf(stop_dist, 4.0)
	PathFind(target.global_position)
	
		
func start_DRINK():
	pass
	
func start_FIGHT():
	var npcs = get_tree().get_nodes_in_group("npc")
	var closest = null
	var closest_npc = null
	for npc in npcs:
		if not is_instance_valid(npc):
			continue
		if npc.state in [Enums.states.DEAD, Enums.states.FIGHTING, Enums.states.WALKING]:
			continue
		if npc == self or npc.HELD or npc.THROWN:
			continue
			
			
		var distance = global_position.distance_to(npc.global_position)
		if closest == null or distance<closest:
			closest = distance
			closest_npc = npc
			
	if not closest or closest>200:

		cancel_action()
		return
		
	move_to(closest_npc,50,start_FIGHT_2,[closest_npc,true])
	
	
	
	
func start_FIGHT_2(closest_npc,aggregator): # not proud of the fact i need 3 functions for fighitng
	
	
	
	fight_target = closest_npc
	self.state = Enums.states.FIGHTING
	if aggregator:
		GameManager.change_vibe(-12,"A fight broke out In the XYZ area! Check their logs and throw out the aggregator!")
		self.add_log("Unleashed anger on " + fight_target.npc_name,-0.3)
		self.add_anger(-0.3)
	else:
		self.add_log("Got in a fight with " + fight_target.npc_name,0.3)
		self.add_anger(0.3)
	
func cancel_interaction_self():
	if self.interaction:
		InteractionHandler.cancel_interaction(self.interaction)	

func cancel_interaction(npc):
	if npc.interaction:
		InteractionHandler.cancel_interaction(npc.interaction)

func SOCIALIZE(closest_npc):
	if closest_npc.state not in [Enums.states.IDLE,Enums.states.WANDERING]:
		self.cancel_action()
		return
		
		
		
	self.state = Enums.states.SOCIALIZE
	closest_npc.cancel_action()
	InteractionHandler.add_interaction(self,closest_npc)
	
	
func WANDER(delta):
	wander_time -= delta
	if wander_time<=0:
		self.cancel_action()
	var dir = global_position.direction_to(wander_target)
	
	global_position += dir * wander_speed * delta

	if global_position.distance_to(wander_target) < 5:
		linear_velocity = Vector2.ZERO
		self.cancel_action()

func DRINK(delta):
	pass
	
	
	
var punch_time = randf_range(0.4,1.5)
var punch_strength = randi_range(5,15)

var current_time = punch_time
var fight_anim_active
var fight_tween


func play_fight_anim():
	if not fight_target:
		return 
	var dir = global_position.direction_to(fight_target.global_position)
	# change the animation facing (left right/ mathi down, to the one facing the guy)
	if fight_tween and fight_tween.is_running():
		fight_tween.kill()

	var original_pos = position
	var tween = create_tween()
	fight_tween = tween

	tween.tween_property(self, "position", original_pos - dir * 8, punch_time-0.2)
	tween.tween_property(self, "position", original_pos + dir * 5, 0.1)
	tween.tween_property(self, "position", original_pos, 0.1)
	
	


func FIGHT(delta):
	if not is_instance_valid(fight_target):
		cancel_action()
		return

	if fight_target.health <= 0:
		
		cancel_action()
		return
	if not fight_anim_active:
		fight_anim_active = true
		play_fight_anim()
		pass#activate the fight anim
	current_time -= delta

	if current_time <= 0:
		fight_anim_active = false
		if fight_tween and fight_tween.is_running():
			fight_tween.kill
		current_time = punch_time
		fight_target.take_punch(punch_strength, self)
		print(self.npc_name+" did "+str(punch_strength)+" damage to "+ fight_target.npc_name)
		
func take_punch(damage,npc):
	if not self.state == Enums.states.FIGHTING:
		self.cancel_action()
		self.cancel_interaction_self()
		
		start_FIGHT_2(npc,false)
	self.health-=damage
	
	
var leaving
var leave_time = 200

var decision_time = 3
func _physics_process(delta: float) -> void:
	if self.state == Enums.states.DEAD:
		return
		
	leave_time -= delta
	if leave_time <= 0:
		leaving = true
			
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
	
		Enums.states.WALKING:
			WALK(delta)
	
		Enums.states.FIGHTING:
			FIGHT(delta)
		
	
	
	
