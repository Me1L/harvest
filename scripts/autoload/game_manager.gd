
extends Node

signal money_changed(value, reason)
signal vibe_changed(value)
signal event_logged(message, category)
signal objective_completed
signal ordered_item(item, npc)
signal failed_item(item, npc)
signal hint_requested(message)

signal give_emp_data(job, data)
signal cost_changed()

var unlocked_areas = ["bar","diner"]

var money = 0
var target_money = 8000

var tutorial = false

var vibe = 100.0
var max_basic_vibe = 100
var max_vibe = 100.0

var cost_hire_bartender = 30
var cost_hire_chef = 240
var cost_hire_dj = 800

# anything changes, i do cost changed,

var objective_complete = false

var event_log

var npc_count = 0:
	set(value):
		npc_count = value
		if value == 0:
			log_event("You threw away your last customer! Wait about a minute for another one.")

var max_npc_count = 5


# Drinks related stuff
var has_bartender = false

var bartender_data = {
	"employee_bonus": 1.0,
	"name" : "npc"
}:
	set(value):
		bartender_data = value
		give_emp_data.emit("bartender", bartender_data)
		cost_changed.emit()

var drink_cost = 5:
	set(value):
		drink_cost = value
		cost_changed.emit()
var drink_serve_time = 3

var drink_income_multiplier = 1.0:
	set(value):
		drink_income_multiplier = value
		cost_changed.emit()

# Food related stuff
var has_chef = false
var food_anger_reduction = -0.3
var vibe_regen = 0.2
var chef_data = {
	"employee_bonus": 1.0,
	"name" : "npc"
}:
	set(value):
		chef_data = value
		give_emp_data.emit("chef", chef_data)
		cost_changed.emit()

var food_cost = 20:
	set(value):
		food_cost = value
		cost_changed.emit()
var food_serve_time = 6
var food_income_multiplier = 1.0:
	set(value):
		food_income_multiplier = value
		cost_changed.emit()

# DJ related stuff
var has_dj = false
var dj_data = {}


func get_cost(thing):
	if thing == "drink":
		return snappedf((drink_cost * Global.get_vibe_money_mult() * bartender_data["employee_bonus"])*drink_income_multiplier,0.01)
	elif thing == "food":
		return snappedf(food_cost * Global.get_vibe_money_mult() * chef_data["employee_bonus"] * food_income_multiplier, 0.01)
	return 0


var shown_hints = {}

func show_first_time_hint(id: String, message: String):
	if shown_hints.has(id):
		return

	shown_hints[id] = true
	hint_requested.emit(message)

func start_new_game():
	money = 0
	vibe = 100
	objective_complete = false

	money_changed.emit(money, "")
	vibe_changed.emit(vibe)

	log_event("Get ready to manage the club. Pick up a drink from the bar and get ready to serve")
	log_event("Earn 8000 bucks to win")

func add_money(amount, reason = ""):
	money += amount
	money_changed.emit(money, reason)

	if money >= target_money and not objective_complete:
		objective_complete = true
		objective_completed.emit()
		log_event("You've reached your target!", "milestone")
		get_tree().call_deferred("change_scene_to_file", "res://scenes/end.tscn")
		
func change_vibe(amount, reason = ""):
	var old_vibe = vibe
	vibe = clampf(vibe + amount, 0.0, max_vibe)

	if vibe == old_vibe:
		return

	vibe_changed.emit(vibe)

	if reason != "":
		if amount < 0:
			log_event(reason, "decrease_vibe")
		else:
			log_event(reason, "increase_vibe")
			
func _process(delta):
	if self.vibe >= self.max_vibe:
		return
	vibe = minf(vibe + vibe_regen * delta, max_vibe)
	vibe_changed.emit(vibe)

func log_event(message, category = "general"):
	event_logged.emit(message, category)
