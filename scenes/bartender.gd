extends Node2D
class_name Bartender

signal ordered_item
signal failed_item
var queue = []

@onready var timer = $serve_timer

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
	if not check_e(item, npc):
		return

	if npc not in queue:
		return

	var was_first = queue.front() == npc
	queue.erase(npc)

	if queue.is_empty():
		timer.stop()
	elif was_first:
		timer.start()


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




func _ready():
	GameManager.ordered_item.connect(ordered)
	GameManager.failed_item.connect(failed)
	timer.timeout.connect(_on_serve_timer_timeout)
