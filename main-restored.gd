extends Node2D

@onready var event_log = $CanvasLayer/UI/EventChat/ScrollContainer/EventLog
@onready var bartender = $Employees/Bartender
@onready var upgrade_panel = $CanvasLayer/UI/employee_inspection

#using ts for nothing really
func show_employee_ins(employee):
	var emp = employee.get_parent()
	upgrade_panel.show_employee(emp)



func _ready():

	GameManager.start_new_game()

	$Player.show_ins.connect($CanvasLayer/UI/NpcInspection/MainInspection.show_ins_npc)
	$Player.show_employee_ins.connect(show_employee_ins)

	upgrade_panel.hide()
