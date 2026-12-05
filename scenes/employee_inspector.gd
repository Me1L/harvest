extends PanelContainer


@onready var close = $MarginContainer/VBoxContainer/Header/Close
var job



@onready var employee_name = $MarginContainer/VBoxContainer/Header/NameHolder/NpcName
@onready var employee_bonus = $MarginContainer/VBoxContainer/Header/NameHolder/EmployeeBonus
@onready var job_label = $MarginContainer/VBoxContainer/Header/NameHolder/Job

func show_employee(employee):
	job = employee.job
	show()

	var employee_data = {}

	match job:
		"bartender":
			employee_data = GameManager.bartender_data
		"chef":
			employee_data = GameManager.chef_data
		"dj":
			employee_data = GameManager.dj_data
	print("employee data is this ", employee_data)
	job_label.text = job
	employee_name.text = employee_data.get("name", "npc")
	employee_bonus.text = "Employee Bonus: "+str(employee_data["employee_bonus"])


	var upgrades = $MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer

	for card in upgrades.get_children():
		card.visible = card.job == job
		card.update_card()


func _ready():
	close.pressed.connect(hide)
