extends Control

@onready var money_label = $TopBar/MarginContainer/HBoxContainer/BucksContainer/Bucks
@onready var reasons_container = $TopBar/MarginContainer/HBoxContainer/BucksContainer/Reasons
@onready var vibe_value = $TopBar/MarginContainer/HBoxContainer/VibeContainer/VibeHeader/VibeValue
@onready var vibe_bar = $TopBar/MarginContainer/HBoxContainer/VibeContainer/VibeBar

var max_money_reasons = 4
var money_reasons = 0

var last_money

func _ready():
	GameManager.money_changed.connect(update_money)
	GameManager.vibe_changed.connect(update_vibe)
	last_money = GameManager.money
	update_money(GameManager.money,"")
	update_vibe(GameManager.vibe)
	
	

func add_reason(value,reason,update_value):
	money_reasons += 1
	if money_reasons > max_money_reasons:
		var child = reasons_container.get_child(-1)
		if child:
			child.queue_free()
			
	var new_label = Label.new()
	new_label.text = reason + "(+"+str(snappedf(update_value,0.01))+")"
	new_label.add_theme_font_size_override("font_size",16)
	new_label.add_theme_color_override("font_color",Color(0.383, 0.564, 0.263, 1.0))
	new_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reasons_container.add_child(new_label)
	
	var tween = create_tween()
	tween.tween_interval(3.0)
	tween.tween_property(new_label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(new_label.queue_free)
	tween.tween_callback(func(): money_reasons -= 1)
	

func update_money(value,reason):
	var update_value = value-last_money
	money_label.text = "[wave amp=30 freq=3.0 connected=1]$" + str(value) + "[/wave]"
	
	add_reason(value,reason,update_value)
	last_money = value

func update_vibe(value):
	vibe_value.text = str(roundi(value)) + "%"
	vibe_bar.value = value
	
