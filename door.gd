extends Area2D
var npc_scene = preload("res://scenes/npc.tscn")

var npc_holder
func spawn_npc():
	var new_npc = npc_scene.instantiate()
	npc_holder.add_child(new_npc)
	new_npc.position = self.position + Vector2(randi_range(-20,20),randi_range(-40,0))
	GameManager.npc_count+=1

	

func _ready():
	npc_holder = get_tree().get_first_node_in_group("npc_holder")
	
	self.body_entered.connect(something_hit)
	spawn_npc()
	
	
	
	
	
func something_hit(hit):
	if not hit.is_in_group("npc") and not hit.is_in_group("dead"):
		return
	if hit.THROWN or hit.leaving:
		if hit.THROWN:
			GameManager.change_vibe(-12,hit.npc_name+" got thrown out of the club")
		else:
			GameManager.log_event(hit.npc_name+" left the club")
		hit.queue_free()
		GameManager.npc_count-=1
		
		
		
		
var spawn_time = randf_range(10,20)
var first = true
func _process(delta):
	if GameManager.npc_count >= GameManager.max_npc_count:
		return
	
	spawn_time-=delta
	if spawn_time<=0:
		spawn_time = randf_range(10,20)
		spawn_npc()
