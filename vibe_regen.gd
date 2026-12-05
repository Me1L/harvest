
extends Button

@export var base_cost = 200
@export var cost_multiplier = 1.7
@export var regen_increase = 0.25

var upgrade_level = 0

func _ready():
	pressed.connect(_on_pressed)
	GameManager.money_changed.connect(_on_money_changed)
	update_button()


func get_cost() -> int:
	return roundi(base_cost * pow(cost_multiplier, upgrade_level))


func get_regen() -> float:
	return upgrade_level * regen_increase


func update_button():
	text = "Vibe Generator\n%.2f → %.2f / sec\n$%d" % [
		get_regen(),
		get_regen() + regen_increase,
		get_cost()
	]
	disabled = false


func _on_pressed():
	print('pressed type sht')
	var cost = get_cost()
	
	if GameManager.money < cost:
		return

	GameManager.money -= cost
	GameManager.money_changed.emit(GameManager.money, "")

	upgrade_level += 1
	GameManager.vibe_regen += regen_increase
	update_button()


func _on_money_changed(_value, _reason):
	update_button()
