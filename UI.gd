extends Control

@onready var money_label = $TopBar/MarginContainer/HBoxContainer/Bucks
@onready var vibe_value = $TopBar/MarginContainer/HBoxContainer/VibeContainer/VibeHeader/VibeValue
@onready var vibe_bar = $TopBar/MarginContainer/HBoxContainer/VibeContainer/VibeBar


func _ready():
	GameManager.money_changed.connect(update_money)
	GameManager.vibe_changed.connect(update_vibe)

	update_money(GameManager.money)
	update_vibe(GameManager.vibe)


func update_money(value):
	money_label.text = "[wave amp=30 freq=3.0 connected=1]$" + str(value) + "[/wave]"


func update_vibe(value):
	vibe_value.text = str(roundi(value)) + "%"
	vibe_bar.value = value
