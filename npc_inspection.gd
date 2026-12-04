extends PanelContainer
@onready var close = $MarginContainer/Header/Header/Close
@onready var name_label = $MarginContainer/Header/Header/NameHolder/NpcName
@onready var personality_label = $MarginContainer/Header/Personaltiies
@onready var history_container = $MarginContainer/Header/HistoryContainer
@onready var DeadLabel = $MarginContainer/Header/Header/NameHolder/DeadLabel
@onready var employee_bonus_label = $MarginContainer/Header/EmployeeBonus


func _ready() -> void:
	close.pressed.connect(hide)
	
	
	
func show_ins_npc(npc):
	for child in $MarginContainer/Header/ScrollContainer/HistoryContainer.get_children():
		child.queue_free()
		
		
	employee_bonus_label.text = "Employee Bonus: ???"
	print('show?')
	DeadLabel.hide()
	self.show()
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
		
