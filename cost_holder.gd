
extends VBoxContainer

@onready var drink_cost = $DrinkCost
@onready var food_cost = $FoodCost

func update_cost(_value = null):
	print("Updating price: ", GameManager.get_cost("drink"))
	
	drink_cost.text = "🍷Drink Cost: " + str(GameManager.get_cost("drink"))
	food_cost.text = "🍽️Food Cost: " + str(GameManager.get_cost("food"))


func _ready():
	GameManager.cost_changed.connect(update_cost)
	GameManager.vibe_changed.connect(update_cost)
	update_cost()
