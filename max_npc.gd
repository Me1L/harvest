extends Button

@export var base_cost = 100
@export var cost_multiplier = 1.5
@export var capacity_increase = 1

var upgrade_level = 0

func _ready():
	pressed.connect(_on_pressed)
	update_button()


func get_cost() -> int:
	return roundi(base_cost * pow(cost_multiplier, upgrade_level))


func update_button():
	text = "Expand Club\n%d → %d NPCs\n$%d" % [
		GameManager.max_npc_count,
		GameManager.max_npc_count + capacity_increase,
		get_cost()
	]
	disabled = false


func _on_pressed():
	var cost = get_cost()

	if GameManager.money < cost:
		return

	GameManager.money -= cost
	GameManager.money_changed.emit(GameManager.money, "")

	GameManager.max_npc_count += capacity_increase
	upgrade_level += 1

	update_button()
