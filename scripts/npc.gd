extends RigidBody2D
class_name NPC
var door
var dance_midpoint
var midpoint

var current_area = "Bar"


@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing = "down"
var social_target = null

const FRAMES_FOLDER = "res://assets/frames/"



func assign_random_character():
	var dir = DirAccess.open(FRAMES_FOLDER)

	if dir == null:
		push_error("Could not open NPC frames folder!")
		return

	var files = []

	dir.list_dir_begin()
	var file = dir.get_next()

	while file != "":
		if file.ends_with(".tres") and not dir.current_is_dir():
			files.append(file)

		file = dir.get_next()

	dir.list_dir_end()

	if files.is_empty():
		push_error("No SpriteFrames resources found!")
		return

	var random_file = files.pick_random()
	var frames = load(FRAMES_FOLDER + random_file) as SpriteFrames

	if frames:
		animated_sprite.sprite_frames = frames
	else:
		push_error("Failed to load SpriteFrames: " + random_file)
		
		
		
func update_npc_animation():
	if animated_sprite.sprite_frames == null:
		return
	var direction = Vector2.ZERO
	var moving = false

	match state:
		Enums.states.WALKING:
			direction = linear_velocity
			moving = direction.length() > 2

		Enums.states.WANDERING:
			direction = wander_target - global_position
			moving = direction.length() > 2

		Enums.states.FIGHTING:
			if is_instance_valid(fight_target):
				direction = fight_target.global_position - global_position

		Enums.states.SOCIALIZE:
			if is_instance_valid(social_target):
				direction = social_target.global_position - global_position

	if direction.length_squared() > 0.01:
		if abs(direction.x) > abs(direction.y):
			facing = "right" if direction.x > 0 else "left"
		else:
			facing = "down" if direction.y > 0 else "up"

	var animation = facing + ("_walk" if moving else "_idle")

	if animated_sprite.sprite_frames.has_animation(animation):
		if animated_sprite.animation != animation:
			animated_sprite.play(animation)



var can_show_bubble = false:
	set(value):
		can_show_bubble = value
		
		
var chat_bubble

var npc_name = Global.get_npc_name()

var health = randi_range(100,200):
	set(value):
		health = value
		if value <= 0:
			say("🪦")
			GameManager.npc_count-=1
			self.state = Enums.states.DEAD
			self.remove_from_group("npc")
			self.add_to_group("dead")
		
		if interaction != null:
			InteractionHandler.cancel_interaction(interaction)

	
	
var personality_string = ""
var drunkness = 0.1
var anger = 0:
	
	
	set(value):
		if self.state == Enums.states.DEAD:
			return
		anger = clampf(value, 0.0, 1.0)
	
		var anger_percent = anger/1
		self.modulate = Color.WHITE.lerp(
			Color(1.0, 0.2, 0.2),
			anger_percent)
			
		if self.state == Enums.states.FIGHTING and value < 0:
			say("😈")
			
			
		
			
var state = Enums.states.IDLE:
	set(new_state):
		if state == Enums.states.DEAD:
			return
		else:
			state = new_state
var action_id
			
var interaction = null	

var mood = {
	"temper": randf_range(0.0, 2.0),
	"alchoholic": randf_range(0.0, 2.0),
	"sensitivity": randf_range(0.5, 1.5),
	"sociability": randf_range(0.5, 1.5),
	"restlessness": randf_range(0.5, 1.5),
	"foodie": randf_range(0.0, 2.0),
}

var personality_traits = []
var employee_bonus = 0

var actions_to_func = {
	"WANDER": start_WANDER,
	"SOCIALIZE": start_SOCIALIZE,
	"FIGHT": start_FIGHT,
	"LEAVE":start_LEAVE,
	"DRINK":start_DRINK,
	"MOVEMIDDLE":start_MOVEMIDDLE,
	"EAT": start_EATING,
	"DANCE":start_DANCE
}





var moves = {
	"WANDER": 0.4,
	"SOCIALIZE" : 0.3,
	"FIGHT": 0.01,
	"DRINK":0.3,
	"MOVEMIDDLE":0.2,
	"EAT": 0.2,
	"DANCE":0.1
	
}


var THROWN = false:
	set(value):
		THROWN = value
		if self.state == Enums.states.DEAD:
			return
		if THROWN == true:
			self.cancel_interaction_self()
			
		if THROWN == true and not HELD:
			cancel_action()
			if fight_target:
				fight_target.cancel_action()
				fight_target.state = Enums.states.IDLE
			self.mass = 1
			self.linear_velocity = Vector2.ZERO
			self.angular_velocity = 0.0
			self.physics_material_override.bounce = 0.8
			self.physics_material_override.friction = 0
			self.physics_material_override.absorbent = false
			self.cancel_action()
			
			self.add_anger(0.2*maxf(get_multiplier(LAST_THROWN_FORCE,1000),1)) # the 1000 is the max force, chang when needed
			self.add_log("Got THROWN by the bouncer" , (get_anger_calc(0.2*maxf(get_multiplier(LAST_THROWN_FORCE,1000),1))))
		else:
			self.mass = 200
			self.physics_material_override.friction = 1
			self.physics_material_override.bounce = 0
			self.physics_material_override.absorbent = true
			
var HELD = false:
	set(value):
		HELD = value
		if self.state == Enums.states.DEAD:
			return
		if HELD == true:
			cancel_action()
			self.cancel_interaction_self()
			if fight_target:
				
				
				fight_target.cancel_action()
				fight_target.state = Enums.states.IDLE
			
			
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
		"anger": snappedf(anger, 0.001)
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

var physical_color = "#FF6666"
var economical_color = "#75D99A"
var good_color = "#80C8FF"

var end_color = "[/color]"


func generate_employee_bonus():
	var bonus = randf_range(0.85, 1.15)
	
	for t in personality_traits:
		bonus += t["modifier"]
		
	employee_bonus = snappedf(clampf(bonus, 0.5, 3.0), 0.01)




func add_personality(trait_name, description, color, bonus_modifier):
	personality_traits.append({
		"name": trait_name,
		"description": description,
		"modifier": bonus_modifier
	})

	personality_string += (
		"[color=" + color + "][b]" + trait_name + "[/b][/color]\n"
		+ description + "\n\n"
	)




func fill_personality_string():
	personality_string = ""
	personality_traits.clear()

	if mood["temper"] < 0.5:
		add_personality(
			"Saint",
			"Has a hard time getting angry.",
			good_color,
			0.10
		)

	if mood["temper"] > 1.3:
		add_personality(
			"Short Tempered",
			"Gets angry easily and is more likely to cause trouble.",
			physical_color,
			-0.12
		)

	if mood["alchoholic"] > 1.4:
		add_personality(
			"Alcoholic",
			"Frequently orders drinks.",
			economical_color,
			0.04
		)

	if punch_strength >= 12:
		add_personality(
			"Hard Hitter",
			"Deals considerable damage during fights.",
			physical_color,
			-0.08
		)

	if mood["sociability"] > 1.3:
		add_personality(
			"Social Butterfly",
			"Enjoys socializing with other customers.",
			good_color,
			0.12
		)

	if mood["restlessness"] > 1.3:
		add_personality(
			"Restless",
			"Has trouble staying in one place for long.",
			physical_color,
			-0.10
		)

	if mood["sociability"] < 0.5:
		add_personality(
			"Can't Socialize",
			"Struggles to socialize with other customers.",
			physical_color,
			-0.10
		)

	if mood["restlessness"] < 0.5:
		add_personality(
			"Homebody",
			"Prefers staying in one place.",
			good_color,
			0.08
		)

	if mood["sociability"] < 0.5 and mood["restlessness"] < 0.5:
		add_personality(
			"Loner",
			"Prefers keeping to themselves.",
			physical_color,
			-0.05
		)

	if mood["sociability"] > 1.5 and mood["alchoholic"] > 1.4:
		add_personality(
			"Party Animal",
			"Loves drinking and meeting other customers.",
			economical_color,
			0.10
		)

	if mood["sociability"] > 1.5 and mood["temper"] < 0.8:
		add_personality(
			"Philosopher",
			"Enjoys discussing life and big ideas.",
			good_color,
			0.15
			)
		
	if mood["foodie"] > 1.4:
		add_personality(
		"Foodie",
		"Loves food and frequently orders something to eat.",
		economical_color,
		0.08
	)

	if mood["foodie"] < 0.5:
		add_personality(
		"Light Eater",
		"Rarely feels like ordering food.",
		good_color,
		0.05
	)

	if mood["foodie"] > 1.5 and mood["alchoholic"] > 1.4:
		add_personality(
		"Party Feast",
		"Loves enjoying drinks and food.",
		economical_color,
		0.12
	)

	if mood["foodie"] > 1.5 and mood["sociability"] > 1.3:
		add_personality(
		"Food Enthusiast",
		"Enjoys sharing meals and discussing food with others.",
		good_color,
		0.10
	)

	if mood["foodie"] < 0.5 and mood["alchoholic"] > 1.4:
		add_personality(
		"Just Here for Drinks",
		"Prefers drinks over food.",
		economical_color,
		0.06
	)

	if personality_traits.is_empty():
		personality_string = "No notable personality traits."

func _ready():
	assign_random_character()
	animated_sprite.play("down_idle")
	chat_bubble = $ChatBubble
	sleeping_state_changed.connect(_on_sleeping_changed)
	$Chatbubble_Area.body_entered.connect(_chat_bubble_entered)
	$Chatbubble_Area.body_exited.connect(_chat_bubble_exited)
	$BubbleTimer.timeout.connect(disable_chat_bubble)
	
	$Hitbox.body_entered.connect(_body_entered)
	
	door = get_tree().get_first_node_in_group("door")
	midpoint = get_tree().get_first_node_in_group("midpoint")
	dance_midpoint = (get_tree().get_first_node_in_group("midpoints_holder")).get_node("DanceMidPoint")
	
	
	$Holder/Name.text = npc_name
	self.fill_personality_string()
	self.generate_employee_bonus()
	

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
	return (amount * mood["temper"]) * Global.get_vibe_multiplier() * 0.5


func add_anger(anger_amount):
	var value_to_add = (anger_amount * 0.5 * mood["temper"]) * Global.get_vibe_multiplier()
	anger += value_to_add
	
func add_drunkness(amount):
	drunkness += minf(amount * mood["sensitivity"],1)
	
	
	
	
	
func choose_next_move():
	if self.state == Enums.states.DEAD:
		return
	if leaving:
		actions_to_func["LEAVE"].call()
		return
	moves["FIGHT"] = 0.01 + pow(anger, 3) * 0.06
	moves["DRINK"] = 0.2 * mood["alchoholic"]
	moves["SOCIALIZE"] = 0.3 * mood["sociability"]
	moves["WANDER"] = 0.4 * mood["restlessness"]
	
	
	var weights = moves.values()
	
	var chosen_i = rng.rand_weighted(weights)
	var chosen_move = moves.keys()[chosen_i]

	
	
	actions_to_func[chosen_move].call()
	
		

func cancel_action():
	if state == Enums.states.DEAD:
		return

	if state == Enums.states.DANCING:
		if dance_tween:
			dance_tween.kill()
		animated_sprite.scale = dance_origin_scale
		animated_sprite.rotation = dance_origin_rotation

	state = Enums.states.IDLE
	
#Variables for the state thingies

var moving_data = {
	
}

var wander_target
var max_wander_time = 6
var wander_time = max_wander_time
var wander_speed = 32
	
var target

var fight_target
#select a random area and move to the midpoint ofthat.
#makin ts so npcs are more spread out
func start_MOVEMIDDLE():
	var midpoint_holder = get_tree().get_first_node_in_group("midpoints_holder")

	if not midpoint_holder:
		push_warning("No node found in group: midpoints_holder")
		return

	var points = midpoint_holder.get_children()

	if points.is_empty():
		push_warning("midpoints_holder has no children")
		return

	var random_midpoint = points.pick_random()

	print("Moving to random midpoint: ", random_midpoint.name)

	self.state = Enums.states.WALKING
	self.move_to(random_midpoint, randf_range(10, 20), cancel_action, [])


func start_WANDER():
	var random_direction = Vector2.RIGHT.rotated(randf_range(0, TAU))
	var distance = randf_range(20,150)
	wander_time = max_wander_time
	wander_target = global_position + random_direction * distance

	self.state = Enums.states.WANDERING
	
var waiting_food = false
var waiting_food_time = 16
var got_food = false


func start_EATING():
	self.state = Enums.states.EATING
	self.waiting_food = true
	self.waiting_food_time = 16
	GameManager.show_first_time_hint("first_food","A customer ordered food. Pick up food on one of the diners table and deliver it!")
	
	GameManager.log_event(self.npc_name + " ordered food in the " + self.current_area + " (" + str(self.waiting_food_time) + "s left!)", "quest")
	GameManager.ordered_item.emit("food", self)

	say("🍽️")


func EAT(delta):
	self.waiting_food_time -= delta

	if got_food:
		got_food = false
		GameManager.add_money(GameManager.get_cost("food"), self.npc_name + " had some food")
		add_log("Had some good food!", self.get_anger_calc(GameManager.food_anger_reduction))
		add_anger(GameManager.food_anger_reduction)
		self.cancel_action()
		return

	if self.waiting_food_time <= 0:
		GameManager.failed_item.emit("food", self)
		self.add_log("Ordered food, but did not get it.", self.get_anger_calc(0.05))
		self.add_anger(0.05)

		if GameManager.has_chef:
			GameManager.log_event(self.npc_name + " didn't get the food they ordered! Consider upgrading your chef", "failed")
		else:
			GameManager.log_event(self.npc_name + " didn't get the food they ordered. Maybe hire a chef!", "failed")

		self.cancel_action()
	
	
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
		cancel_action()
		choose_next_move()
		return
		
	move_to(closest_npc,35,SOCIALIZE,[closest_npc])
	
	
var max_walk_try = 10
var walk_time = max_walk_try

func PathFind(target_position: Vector2):
	nav_agent.target_position = target_position
	
	
func start_LEAVE():
	if self.state == Enums.states.DEAD:
		return
	
	
	self.cancel_interaction_self()
	self.state = Enums.states.LEAVING
	move_to(door,0,null,null)
	

func start_DANCE():
	move_to(dance_midpoint, 15, start_DANCE2, [])
	
var dance_tween: Tween
var dance_origin_scale = Vector2.ONE
var dance_origin_rotation = 0.0

var dancing_max_time = 10.0
var dancing_time = dancing_max_time


func start_DANCE2():
	state = Enums.states.DANCING
	dancing_time = dancing_max_time

	dance_origin_scale = animated_sprite.scale
	dance_origin_rotation = animated_sprite.rotation

	if dance_tween:
		dance_tween.kill()

	dance_tween = create_tween().set_loops()

	dance_tween.tween_property(
		animated_sprite,
		"scale",
		dance_origin_scale * Vector2(1.12, 0.9),
		0.25
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	dance_tween.parallel().tween_property(
		animated_sprite,
		"rotation",
		0.12,
		0.25
	)

	dance_tween.tween_property(
		animated_sprite,
		"scale",
		dance_origin_scale * Vector2(0.9, 1.12),
		0.25
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	dance_tween.parallel().tween_property(
		animated_sprite,
		"rotation",
		-0.12,
		0.25
	)

	#sway nd bob and stuf
func DANCE(delta):
	dancing_time -= delta

	if dancing_time <= 0:
		if dance_tween:
			dance_tween.kill()

		animated_sprite.scale = dance_origin_scale
		animated_sprite.rotation = dance_origin_rotation
		cancel_action()
	
	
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
		self.linear_velocity = Vector2.ZERO
		cancel_action()
		return

	if nav_agent.target_position.distance_to(target.global_position) > 8:
		PathFind(target.global_position)

	if global_position.distance_to(target.global_position) <= moving_data["stop_dist"]:
		var callback = moving_data["function"]
		var args = moving_data["args"]

		moving_data.clear()
		self.linear_velocity = Vector2.ZERO
		if callback:
			callback.callv(args if args != null else [])
		return

	var next_position = nav_agent.get_next_path_position()
	var direction = global_position.direction_to(next_position)

	if direction.length_squared() > 0:
		linear_velocity = direction * wander_speed
	else:
		linear_velocity = Vector2.ZERO
		
func move_to(target, stop_dist, function, args):
	state = Enums.states.WALKING

	moving_data["target"] = target
	moving_data["stop_dist"] = stop_dist
	moving_data["function"] = function
	moving_data["args"] = args

	walk_time = max_walk_try

	nav_agent.target_desired_distance = maxf(stop_dist, 4.0)
	PathFind(target.global_position)
	
var waiting_drink = false
var waiting_drink_time = 16
		
		
func start_DRINK():
	self.state = Enums.states.DRINKING
	self.waiting_drink = true
	self.waiting_drink_time = 16
	GameManager.show_first_time_hint("first_drink","A customer ordered a drink. Pick up a drink on the bar table and deliver it!")
	
	GameManager.log_event(self.npc_name+" ordered a drink in the "+ self.current_area +"("+str(self.waiting_drink_time)+"s left!)","quest")
	GameManager.ordered_item.emit("drink",self)
	
	say("🍷")
	
func start_FIGHT():
	var npcs = get_tree().get_nodes_in_group("npc")
	var closest = null
	var closest_npc = null
	for npc in npcs:
		if not is_instance_valid(npc):
			continue
		if npc.state not in [Enums.states.IDLE,Enums.states.WANDERING,Enums.states]:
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
		
	move_to(closest_npc,25,start_FIGHT_2,[closest_npc,true])
	
	
	
	
func start_FIGHT_2(closest_npc,aggregator): # not proud of the fact i need 3 functions for fighitng
	
	if state == Enums.states.DEAD:
		return
	
	fight_target = closest_npc
	self.state = Enums.states.FIGHTING
	if aggregator:
		GameManager.change_vibe(-12,"A fight broke out In the "+ self.current_area+ "! Check their logs and throw out the aggregator!")
		self.add_log("Unleashed anger on " + fight_target.npc_name,get_anger_calc(-0.3))
		self.add_anger(-0.3)
	else:
		self.add_log("Got in a fight with " + fight_target.npc_name,get_anger_calc(0.3))
		self.add_anger(0.3)
	
func cancel_interaction_self():
	if self.interaction:
		InteractionHandler.cancel_interaction(self.interaction)	

func cancel_interaction(npc):
	if npc.interaction:
		InteractionHandler.cancel_interaction(npc.interaction)

func SOCIALIZE(closest_npc):
	if state == Enums.states.DEAD:
		return
	if closest_npc.state not in [Enums.states.IDLE,Enums.states.WANDERING]:
		self.cancel_action()
		return
		
		
	self.state = Enums.states.SOCIALIZE
	social_target = closest_npc
	
	
	closest_npc.cancel_action()
	InteractionHandler.add_interaction(self,closest_npc)
	
	
var last_wander_position = Vector2.ZERO
var stuck_time = 0.0
var stuck_threshold = 0.5
	
func WANDER(delta):
	wander_time -= delta

	if wander_time <= 0:
		cancel_action()
		return

	if global_position.distance_to(last_wander_position) < 2:
		stuck_time += delta
	else:
		stuck_time = 0.0
		last_wander_position = global_position

	if stuck_time >= stuck_threshold:
		print("stuck threshold met")
		cancel_action()
		return

	var dir = global_position.direction_to(wander_target)
	global_position += dir * wander_speed * delta

	if global_position.distance_to(wander_target) < 5:
		cancel_action()
	wander_time -= delta
	if wander_time<=0:
		self.cancel_action()
	var direc = global_position.direction_to(wander_target)
	
	global_position += direc * wander_speed * delta

	if global_position.distance_to(wander_target) < 5:
		linear_velocity = Vector2.ZERO
		self.cancel_action()
		
var got_drink = false

func DRINK(delta):
	self.waiting_drink_time -= delta
	
	if got_drink:
		got_drink = false
		GameManager.add_money(GameManager.get_cost("drink"),self.npc_name+" had a drink")
		add_log("Had a good drink!",self.get_anger_calc(-0.03))
		add_anger(-0.03)
		self.cancel_action()
		return
	
	
	if self.waiting_drink_time <= 0:
		GameManager.failed_item.emit("drink",self)
		self.add_log("Ordered a drink, did not get it.",self.get_anger_calc(0.05))
		self.add_anger(0.05)
		
		if GameManager.has_bartender:
			GameManager.log_event(self.npc_name+" didnt get the drink they ordered! Consider upgrading your bartender","failed")
		else:
			GameManager.log_event(self.npc_name+" didnt get the drink they ordered! Mabye get a bartender","failed")
		self.cancel_action()
	
	
	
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
		
func take_punch(damage,npc):
	if not self.state == Enums.states.FIGHTING:
		self.cancel_action()
		self.cancel_interaction_self()
		
		start_FIGHT_2(npc,false)
	self.health-=damage
	
	
var leaving
var leave_time = randf_range(60,240)


var decision_time = 3
func _physics_process(delta: float) -> void:
	if self.state == Enums.states.DEAD:
		return
		
	update_npc_animation()
	if state == Enums.states.IDLE:
		anger = move_toward(anger, 0.0, 0.005 * delta)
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
		
		Enums.states.DRINKING:
			DRINK(delta)
			
		Enums.states.EATING:
			EAT(delta)
		
	
	
	
