extends PanelContainer
@onready var close = $MarginContainer/Header/Header/Close
@onready var name_label = $MarginContainer/Header/Header/NameHolder/NpcName
@onready var personality_label = $MarginContainer/Header/Personaltiies
@onready var history_container = $MarginContainer/Header/HistoryContainer
@onready var DeadLabel = $MarginContainer/Header/Header/NameHolder/DeadLabel
@onready var employee_bonus_label = $MarginContainer/Header/EmployeeBonus
@onready var NpcInspection = get_parent()

@onready var vcontainer = NpcInspection.get_node("VBoxContainer")
@onready var hire_bartender = vcontainer.get_node("HireAsBartender")
@onready var hire_cook = vcontainer.get_node("HireAsCook")
@onready var hire_dj = vcontainer.get_node("HireAsDJ")

func hire(job):
	var cost = 0

func _ready() -> void:
	close.pressed.connect(NpcInspection.hide)
	GameManager.money_changed.connect(update_money)
	
	
	
func update_money(value, reason):
	hire_bartender.modulate = Color.GREEN if GameManager.money >= GameManager.cost_hire_bartender else Color.RED
	hire_cook.modulate = Color.GREEN if GameManager.money >= GameManager.cost_hire_chef else Color.RED
	hire_dj.modulate = Color.GREEN if GameManager.money >= GameManager.cost_hire_dj else Color.RED
		
	
func show_ins_npc(npc):
	if not npc is NPC:
		return
	hire_bartender.hide()
	hire_cook.hide()
	hire_dj.hide()
	for child in $MarginContainer/Header/ScrollContainer/HistoryContainer.get_children():
		child.queue_free()
		
		
	employee_bonus_label.text = "Employee Bonus: ???"
	print('show?')
	DeadLabel.hide()
	NpcInspection.show()
	name_label.text = npc.npc_name
	if npc.state == Enums.states.DEAD:
		DeadLabel.show()
		
	personality_label.text = npc.personality_string
	for i in npc.logs:

		var hlabel = Label.new()
		if i["anger"] > 0:
			hlabel.add_theme_color_override("font_color", Color("#FF6666"))
		elif i["anger"]<0:
			hlabel.add_theme_color_override("font_color", Color("#75E69A"))
		
		
		hlabel.add_theme_font_size_override("font_size", 32)
		hlabel.autowrap_mode = TextServer.AUTOWRAP_WORD
		hlabel.text = i["message"] + " : " +  str(i["anger"])
		$MarginContainer/Header/ScrollContainer/HistoryContainer.add_child(hlabel)
		$MarginContainer/Header/ScrollContainer/HistoryContainer.move_child(hlabel,0)
		
		
	hire_bartender.text = "Hire Bartender: " + str(GameManager.cost_hire_bartender)
	hire_cook.text = "Hire Chef: " + str(GameManager.cost_hire_chef)
	hire_dj.text = "Hire DJ: " + str(GameManager.cost_hire_dj)
		
	if "bar" in GameManager.unlocked_areas:
		print('bar isi')
		hire_bartender.show()

	if "diner" in GameManager.unlocked_areas:
		hire_cook.show()

	if "dance_floor" in GameManager.unlocked_areas:
		hire_dj.show()
		
		
	
		
