extends Node2D
class_name Bartender

signal ordered_item
signal failed_item
var queue = []
@onready var animated_sprite = $AnimatedSprite2D
@onready var timer = $serve_timer
var job = "bartender"
func check_e(item,npc):
	if not GameManager.has_bartender:
		return false
	if not item == "drink":
		return false
		
	if not is_instance_valid(npc):
		return false
		
	if npc in queue:
		return false
		
	if timer.is_stopped():
		timer.start()
		
	return true
		
func ordered(item,npc):
	if not check_e(item,npc):
		return
		
	
	self.queue.append(npc)
	
func failed(item, npc):
	if item != "food":
		return

	if not is_instance_valid(npc) or npc not in queue:
		return

	var was_first = queue.front() == npc
	queue.erase(npc)

	if queue.is_empty():
		timer.stop()
	elif was_first:
		timer.start(GameManager.food_serve_time)

func _on_serve_timer_timeout():
	while not queue.is_empty():
		var npc = queue.pop_front()

		if not is_instance_valid(npc):
			continue

		if npc.state != Enums.states.DRINKING:
			continue

		npc.got_drink = true
		break

	if not queue.is_empty():
		timer.start()

func get_data(job):
	if not job == "bartender":
		return
	$AnimatedSprite2D.sprite_frames = GameManager.bartender_data["sprite_frames"]
	
func _on_give_emp_data(job: String, data: Dictionary):
	if job != "bartender":
		return

	get_data_e(data)
	
func get_data_e(employee_data):
	animated_sprite.sprite_frames = employee_data["sprite_frames"]
	animated_sprite.play("down_idle")


func _ready():
	GameManager.give_emp_data.connect(_on_give_emp_data)
	GameManager.ordered_item.connect(ordered)
	GameManager.failed_item.connect(failed)
	GameManager.give_emp_data.connect(get_data)
	timer.timeout.connect(_on_serve_timer_timeout)
