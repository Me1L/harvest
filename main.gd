extends Node2D

@onready var event_log = $CanvasLayer/UI/EventChat/ScrollContainer/EventLog
@onready var bartender = $Employees/Bartender

#using ts for nothing really
func _ready():
	GameManager.start_new_game()
	

	
	
	$Player.show_ins.connect($CanvasLayer/UI/NpcInspection/MainInspection.show_ins_npc)
	
