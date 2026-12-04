extends VBoxContainer
@onready var drink_cost = $DrinkCost
@onready var food_cost = $FoodCost

signal vibe_changed(value)
signal cost_changed(value)

func update_cost():
	drink_cost.text = "🍷Drink Cost: " + str(GameManager.get_cost("drink"))
	food_cost.text = "🍽️Food Cost: " + str(GameManager.get_cost("food"))


func _ready():
	cost_changed.connect(update_cost)
	vibe_changed.connect(update_cost)
	update_cost()
	
