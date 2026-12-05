
extends Button

@export var base_cost = 500
@export var cost_multiplier = 1.8
@export var vibe_increase = 20.0

var upgrade_level = 0

func _ready():
	pressed.connect(_on_pressed)
	GameManager.money_changed.connect(_on_money_changed)
	update_button()


func get_cost() -> int:
	return roundi(base_cost * pow(cost_multiplier, upgrade_level))


func update_button():
	text = "Maximum Vibe\n%.0f → %.0f\n$%d" % [
		GameManager.max_vibe,
		GameManager.max_vibe + vibe_increase,
		get_cost()
	]
	disabled = false


func _on_pressed():
	var cost = get_cost()

	if GameManager.money < cost:
		return

	GameManager.money -= cost
	GameManager.money_changed.emit(GameManager.money, "")

	GameManager.max_vibe += vibe_increase
	upgrade_level += 1

	update_button()


func _on_money_changed(_value, _reason):
	update_button()
