extends CharacterBody2D
class_name PLAYER

signal holding_changed
signal show_ins
signal show_employee_ins

var current_area = "Bar"
var footstep_timer = 0.0
const footstep_interval = 0.45
var click_instruction
var holding_drink = null
var holding_food = null
const max_speed = 100.0
const acceleration = 30
const friction = 50
const select_color = Color(1,1,0.6,1)
const max_force = 1000
const force_increase_speed = 1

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
	click_instruction = get_tree().get_first_node_in_group("click_instruction")

func hover_new(target):
	if hover:
		hover.modulate = Color(1,1,1,1)
		if hover.has_method("hide_name"):
			hover.hide_name()

	
	hover = target
	click_instruction.show()
	if hover.has_method("show_name"):
		hover.show_name()
	hover.modulate = select_color


func dehover():
	if hover:
		click_instruction.hide()
		hover.modulate = Color(1,1,1,1)
		if hover.has_method("hide_name"):
			hover.hide_name()

		hover = null


func stop_holding():
	if holding:
		holding.remove_collision_exception_with(self)

		var direction = (get_global_mouse_position() - global_position).normalized()
		var half_force = max_force/2
		var used_force = half_force*force
		if force<0.2:
			used_force = 0

		holding.HELD = false
		if force>0.2:
			holding.THROWN = true
		holding.sleeping = false

		holding.linear_velocity = direction * used_force
		if force > 0.2:
			$Throw.pitch_scale = randf_range(0.95,1.05)
			$Throw.play()

		holding = null

		force = 0
		$ForceProgress.value = force
		$ForceProgress.visible = false


func start_holding():
	if holding_drink or holding_food:
		if hover and hover.is_in_group("npc"):
			if holding_drink:
				if hover.state == Enums.states.DRINKING:
					hover.got_drink = true
				else:
					print("NPC isn't in DRINKING state")

			elif holding_food:
				if hover.state == Enums.states.EATING:
					hover.got_food = true
				else:
					print("NPC isn't in EATING state")

		if holding_drink:
			holding_drink.queue_free()
			holding_drink = null
		elif holding_food:
			holding_food.queue_free()
			holding_food = null

		dehover()
		return

	if not hover:
		return

	if hover.is_in_group("drink") or hover.is_in_group("food"):
		var item = hover.duplicate()
		item.get_node("CollisionShape2D").disabled = true
		get_tree().current_scene.add_child(item)
		item.global_position = get_global_mouse_position()

		if hover.is_in_group("drink"):
			holding_drink = item
		else:
			holding_food = item

		dehover()
		return

	if hover.is_in_group("npc") or hover.is_in_group("dead"):
		holding = hover
		dehover()
		holding.HELD = true
		holding.add_collision_exception_with(self)


func _physics_process(delta: float):

	var input = Vector2(
		Input.get_action_strength("right")-Input.get_action_strength("left"),
		Input.get_action_strength("down")-Input.get_action_strength("up")
	).normalized()

	var lerp_weight = minf(delta*(acceleration if input else friction),1)
	velocity = lerp(velocity,input*max_speed,lerp_weight)

	move_and_slide()
	if holding_drink or holding_food:
		var extra_pos = (get_global_mouse_position() - global_position).normalized()
		var item = holding_drink if holding_drink else holding_food
		item.global_position = global_position + (extra_pos * 10)
	if Input.is_action_just_pressed("grab"):
		holding_m1 = true

	if Input.is_action_just_released("letgo"):
		if holding:
			holding_m1 = false
			force = 0
			stop_holding()
			return

		if hover:
			print("Right-clicked: ", hover.name)
			print("Groups: ", hover.get_groups())

			if hover.is_in_group("employee"):
				var employee = hover.get_parent()
				var employee_data = {}

				match employee.job:
					"bartender":
						employee_data = GameManager.bartender_data
					"chef":
						employee_data = GameManager.chef_data
					"dj":
						employee_data = GameManager.dj_data

				if employee_data.get("name") == "npc":
					return

				show_employee_ins.emit(hover)
			else:
				show_ins.emit(hover)

	if Input.is_action_just_released("grab"):
		holding_m1 = false

		if holding:
			stop_holding()
		else:
			start_holding()
	var things_in = grab_area.get_overlapping_bodies() + grab_area.get_overlapping_areas()
	var current_closest = INF

	if not holding:
		for thing in things_in:
			if holding_drink or holding_food:
				if not thing.is_in_group("npc"):
					continue
			else:
				if not thing.is_in_group("npc") and not thing.is_in_group("dead") and not thing.is_in_group("drink") and not thing.is_in_group("food") and not thing.is_in_group("employee"):
					continue

			var dist = thing.global_position.distance_to(get_global_mouse_position())
			if dist < 15 and dist < current_closest:
				current_closest = dist
				if hover != thing:
					print("hovering ",thing.get_groups())
					
					hover_new(thing)

		if current_closest == INF:
			dehover()

	else:
		if holding or holding_drink or holding_food:
			var extra_pos = (get_global_mouse_position()-global_position).normalized()

			if holding:
				holding.global_position = global_position+(extra_pos*12)
			elif holding_drink:

				holding_drink.global_position = global_position+(extra_pos*10)
			elif holding_food:
				holding_food.global_position = global_position+(extra_pos*10)
			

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

		footstep_timer -= delta

		if footstep_timer <= 0:
			$WalkSound.pitch_scale = randf_range(0.95, 1.05)
			$WalkSound.play()
			footstep_timer = footstep_interval

	else:
		$AnimatedSprite2D.play("idle_" + dir)
		footstep_timer = 0
