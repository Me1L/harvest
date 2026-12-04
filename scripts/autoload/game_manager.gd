extends Node

signal money_changed(value)
signal vibe_changed(value)
signal event_logged(message, category)
signal objective_completed

var money = 0
var target_money = 10000

var tutorial = false

var vibe = 100.0
var max_vibe = 100.0

var objective_complete =  false

var event_log 

var npc_count = 0:
	set(value):
		npc_count = value
		if value == 0:
			log_event("You threw away your last customer! Wait about a minute for another one.")
var max_npc_count = 5

#drinks related stuff
var has_bartender = false
var drink_cost = 10



func start_new_game():
	money = 0
	vibe = 100.0
	objective_complete = false

	money_changed.emit(money)
	vibe_changed.emit(vibe)

	log_event("Get ready to manage the club. And get rich or something")


func add_money(amount, reason = ""):
	if amount <= 0:
		return

	money += amount
	money_changed.emit(money)

	if reason != "":
		log_event("+$%d — %s" % [amount, reason], "money")

	if money >= target_money and not objective_complete:
		objective_complete = true
		objective_completed.emit()
		log_event("You've reached your target!", "milestone")


func change_vibe(amount: float, reason: String = ""):
	var old_vibe = vibe
	vibe = clampf(vibe + amount, 0.0, max_vibe)

	if vibe == old_vibe:
		return

	vibe_changed.emit(vibe)

	if reason != "":
		if amount<0:
			log_event(reason, "decrease_vibe")
		else:
			log_event(reason, "increase_vibe")
			


func log_event(message: String, category: String = "general"):
	event_logged.emit(message, category)
