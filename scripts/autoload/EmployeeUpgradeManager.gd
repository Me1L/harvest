
extends Node

signal upgrades_updated(job: String)

var upgrades = {
	"bartender": {
		"faster_hands": {
			"name": "Faster Hands",
			"description": "Reduces the time needed to serve drinks.",
			"level": 0,
			"base_cost": 15,
			"cost_multiplier": 1.5,
			"base_value": 3.0,
			"improvement": 0.5,
			"min_value": 0.5,
			"stat": "drink_serve_time",
			"display_suffix": "s"
		},
		"better_drinks": {
			"name": "Better Drinks",
			"description": "Increases the money earned from each drink.",
			"level": 0,
			"base_cost": 25,
			"cost_multiplier": 1.6,
			"base_value": 1.0,
			"improvement": 0.2,
			"min_value": 1.0,
			"stat": "drink_income_multiplier",
			"display_suffix": "x",
			"increase": true
		},
		"premium_menu": {
			"name": "Premium Menu",
			"description": "Increases the selling price of drinks.",
			"level": 0,
			"base_cost": 35,
			"cost_multiplier": 1.6,
			"base_value": 5.0,
			"improvement": 1.0,
			"min_value": 5.0,
			"stat": "drink_cost",
			"display_suffix": "$",
			"increase": true
		},
		"vibe_regen": {
			"name": "Vibe Regen",
			"description": "Increases how quickly the club's vibe regenerates.",
			"level": 0,
			"base_cost": 150,
			"cost_multiplier": 1.7,
			"base_value": 0.2,
			"improvement": 0.25,
			"min_value": 0.2,
			"stat": "vibe_regen",
			"display_suffix": "/s",
			"increase": true
		},
		"customers": {
			"name": "More Customers",
			"description": "Increases the maximum number of customers in the club.",
			"level": 0,
			"base_cost": 150,
			"cost_multiplier": 2.0,
			"base_value": 5.0,
			"improvement": 2.0,
			"min_value": 5.0,
			"stat": "max_npc_count",
			"display_suffix": "",
			"increase": true
		}
	},

	"chef": {
		"quality_food": {
			"name": "Quality Food",
			"description": "Better food reduces customer anger more effectively.",
			"level": 0,
			"base_cost": 30,
			"cost_multiplier": 1.6,
			"base_value": -0.03,
			"improvement": -0.01,
			"min_value": -0.10,
			"stat": "food_anger_reduction",
			"display_suffix": ""
		},
		"spices": {
			"name": "Spices",
			"description": "Increases the selling price of food.",
			"level": 0,
			"base_cost": 40,
			"cost_multiplier": 1.6,
			"base_value": 20.0,
			"improvement": 2.0,
			"min_value": 20.0,
			"stat": "food_cost",
			"display_suffix": "$",
			"increase": true
		},
		"continental": {
			"name": "Continental Cuisine",
			"description": "Increases the income earned from each food order.",
			"level": 0,
			"base_cost": 60,
			"cost_multiplier": 1.7,
			"base_value": 1.0,
			"improvement": 0.2,
			"min_value": 1.0,
			"stat": "food_income_multiplier",
			"display_suffix": "x",
			"increase": true
		},
		"max_vibe": {
			"name": "Maximum Vibe",
			"description": "Increases the maximum vibe of the club.",
			"level": 0,
			"base_cost": 500,
			"cost_multiplier": 1.8,
			"base_value": 100.0,
			"improvement": 20.0,
			"min_value": 100.0,
			"stat": "max_vibe",
			"display_suffix": "",
			"increase": true
		}
	}
}


func get_upgrade(job, upgrade_id):
	if not upgrades.has(job):
		return {}
	if not upgrades[job].has(upgrade_id):
		return {}

	return upgrades[job][upgrade_id]


func get_upgrade_cost(job, upgrade_id) -> int:
	var upgrade = get_upgrade(job, upgrade_id)

	if upgrade.is_empty():
		return 0

	return roundi(upgrade["base_cost"] * pow(upgrade["cost_multiplier"], upgrade["level"]))


func get_upgrade_value(job, upgrade_id):
	var upgrade = get_upgrade(job, upgrade_id)

	if upgrade.is_empty():
		return 0.0

	var change = upgrade["level"] * upgrade["improvement"]

	if upgrade.get("increase", false):
		return upgrade["base_value"] + change
	elif upgrade["improvement"] < 0:
		return maxf(upgrade["min_value"], upgrade["base_value"] + change)

	return maxf(upgrade["min_value"], upgrade["base_value"] - change)


func get_next_upgrade_value(job, upgrade_id):
	var upgrade = get_upgrade(job, upgrade_id)

	if upgrade.is_empty():
		return 0.0

	var next_change = (upgrade["level"] + 1) * upgrade["improvement"]

	if upgrade.get("increase", false):
		return upgrade["base_value"] + next_change
	elif upgrade["improvement"] < 0:
		return maxf(upgrade["min_value"], upgrade["base_value"] + next_change)

	return maxf(upgrade["min_value"], upgrade["base_value"] - next_change)


func purchase_upgrade(job, upgrade_id):
	var upgrade = get_upgrade(job, upgrade_id)

	if upgrade.is_empty():
		return false

	var cost = get_upgrade_cost(job, upgrade_id)

	if GameManager.money < cost:
		return false

	GameManager.money -= cost
	GameManager.money_changed.emit(GameManager.money, "")

	upgrade["level"] += 1

	apply_upgrade(job, upgrade_id)
	upgrades_updated.emit(job)

	return true
#long ahh switch case incoming

func apply_upgrade(job, upgrade_id):
	var upgrade = get_upgrade(job, upgrade_id)

	if upgrade.is_empty():
		return

	var value = get_upgrade_value(job, upgrade_id)

	match upgrade["stat"]:
		"drink_serve_time":
			GameManager.drink_serve_time = value
		"drink_cost":
			GameManager.drink_cost = value
		"drink_income_multiplier":
			GameManager.drink_income_multiplier = value
		"food_anger_reduction":
			GameManager.food_anger_reduction = value
		"food_cost":
			GameManager.food_cost = value
		"food_income_multiplier":
			GameManager.food_income_multiplier = value
		"max_vibe":
			GameManager.max_vibe = value
		"vibe_regen":
			GameManager.vibe_regen = value
		"max_npc_count":
			GameManager.max_npc_count = roundi(value)
