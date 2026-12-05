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

var inspected_npc

func hire(job):

	if not is_instance_valid(inspected_npc):
		return
	
	

	var cost = 0

	match job:
		"bartender":
			cost = GameManager.cost_hire_bartender
			GameManager.show_first_time_hint("bartender","Find the bartender near the bar table. Right click on them for more information!")
			

		"chef":
			cost = GameManager.cost_hire_chef
			GameManager.show_first_time_hint("chef","Find the chef near the diner table with the food!. Right click on them for more information!")
			

		"dj":
			cost = GameManager.cost_hire_dj
		_:
			return

	if GameManager.money < cost:
		return
	var employee_data = {
		"name": inspected_npc.npc_name,
		"employee_bonus": inspected_npc.employee_bonus,
		"sprite_frames": inspected_npc.animated_sprite.sprite_frames
	}

	GameManager.money -= cost
	GameManager.money_changed.emit(GameManager.money, "")
	match job:
		"bartender":
			GameManager.has_bartender = true
			GameManager.bartender_data = employee_data

		"chef":
			GameManager.has_chef = true
			GameManager.chef_data = employee_data

		"dj":
			GameManager.has_dj = true
			GameManager.dj_data = employee_data

	inspected_npc.queue_free()
	inspected_npc = null

	NpcInspection.hide()

func _ready() -> void:
	close.pressed.connect(NpcInspection.hide)
	GameManager.money_changed.connect(update_money)
	
	hire_bartender.pressed.connect(func(): hire("bartender"))
	hire_cook.pressed.connect(func(): hire("chef"))
	hire_dj.pressed.connect(func(): hire("dj"))

	
	
	
func update_money(value, reason):
	hire_bartender.modulate = Color.GREEN if GameManager.money >= GameManager.cost_hire_bartender else Color.RED
	hire_cook.modulate = Color.GREEN if GameManager.money >= GameManager.cost_hire_chef else Color.RED
	hire_dj.modulate = Color.GREEN if GameManager.money >= GameManager.cost_hire_dj else Color.RED
		
	
func show_ins_npc(npc):
	if not npc is NPC:
		return
		GameManager.show_first_time_hint("inspect","Npcs with better personaltiies give more employee bonuses!")
	inspected_npc = npc
	hire_bartender.hide()
	hire_cook.hide()
	hire_dj.hide()
	
	for child in $MarginContainer/Header/ScrollContainer/HistoryContainer.get_children():
		child.queue_free()
		
		
	employee_bonus_label.text = "Employee Bonus: ???"
	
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
		hire_bartender.show()

	if "diner" in GameManager.unlocked_areas:
		hire_cook.show()

	if "dance_floor" in GameManager.unlocked_areas:
		hire_dj.show()
		
		
	
		
