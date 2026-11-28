extends CharacterBody2D
class_name PLAYER

signal holding_changed


const max_speed = 300.0
const acceleration = 30
const friction = 50
const select_color = Color(1,1,0.6,1)
const max_force = 1000
const force_increase_speed = 1 # ts means 1x per second, meaning it takes 2 seconds (hopefully)

var grab_area 
var hover
var holding:
	set(value):
		holding = value
		holding_changed.emit(value)
var holding_m1 = false
var force = 0

var dir = "down"


func _ready():
	grab_area = $GrabArea

func hover_new(target):
	if hover: # change last hovers color back if it existss
		hover.modulate = Color(1,1,1,1)
			
	hover = target
						
	hover.modulate = select_color

func dehover():
	if hover:
		hover.modulate = Color(1,1,1,1)
		hover = null

func stop_holding():
	if holding:
		
		holding.freeze = false
		holding.linear_velocity = Vector2.ZERO
		holding.angular_velocity = 0.0
		holding.remove_collision_exception_with(self)
		holding.physics_material_override.bounce = 0.8
		holding.physics_material_override.friction = 0
		
		
		var direction = (get_global_mouse_position() - global_position).normalized()
		var half_force = max_force/2 # doin this cuz the holding force goes to a max multiplier of 2
		var used_force = half_force*force
		if force<0.2:
			used_force = 0
			
			
		holding.apply_central_impulse(direction*used_force)
		holding.LAST_THROWN_FORCE = used_force
		holding.THROWN = true
		holding.HELD = false
		holding = null
		
		force = 0
		$ForceProgress.value = force
		$ForceProgress.visible = false
		
		
func start_holding():
	if hover:
		holding = hover
		dehover()
		holding.HELD = true
		holding.freeze = true
		holding.add_collision_exception_with(self)
		
		
		
		
		
		
func _physics_process(delta: float):
	
	
	var input =  Vector2(
		Input.get_action_strength("right")-Input.get_action_strength("left"),
		Input.get_action_strength("down")-Input.get_action_strength("up")
	).normalized()
	
	var lerp_weight = minf(delta*(acceleration if input else friction),1)
	velocity =	lerp(velocity,input*max_speed,lerp_weight)
	
	
	move_and_slide()
	
	
	
	
	
	
	if Input.is_action_just_pressed("grab"):
		holding_m1 = true
		
	if Input.is_action_just_released("letgo"):
		
		if holding:
			holding_m1 = false
			force = 0
			stop_holding()
			
			
		
	if Input.is_action_just_released("grab"):
		holding_m1 = false
		
		if holding:
			stop_holding()
		else:
			
			start_holding()
	
	var things_in = grab_area.get_overlapping_bodies()
	var current_closest
	
	if not holding:
		for thing in things_in: 
			if not thing.is_in_group("npc"):
				continue
			
			var dist = thing.global_position.distance_to(get_global_mouse_position())
			if dist<35:
				if current_closest and dist<current_closest or not current_closest: #long ahh statement checks if distance is close enuf and compares 
					current_closest = dist
					if hover != thing:
						hover_new(thing)
					
					
		if not current_closest:
			dehover()
			
	else:
		var extra_pos = (get_global_mouse_position()-self.global_position).normalized()
		holding.global_position = self.global_position+(extra_pos*34)
		
		
	if holding and holding_m1:
		$ForceProgress.visible = true
		
		force = minf(force + force_increase_speed * delta, 2.0)
		$ForceProgress.value = force
		
		
	if input:
		if abs(input.x) > abs(input.y):
			dir = "right" if input.x > 0 else "left"
			
		else:
			dir = "down" if input.y > 0 else "up"

		$AnimatedSprite2D.play("walk_" + dir)
	else:
		$AnimatedSprite2D.play("idle_" + dir)
			
	
	
		
	
