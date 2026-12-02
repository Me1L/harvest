extends Node2D

@onready var event_log = $CanvasLayer/UI/EventChat/EventLog


#using ts to update ui from game manager cuz idk how to access those from there
func _ready():
	GameManager.money_changed.connect(update_money)
	GameManager.vibe_changed.connect(update_vibe)
	GameManager.event_logged.connect(event_log.add_event)

	GameManager.start_new_game()
	
	$World/Player.show_ins.connect($CanvasLayer/UI/NpcInspection.show_ins_npc)

func update_money():
	pass
	
func update_vibe():
	pass
