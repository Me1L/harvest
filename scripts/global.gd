extends Node

const first_names = [
	"Dan", "Walter", "Hank", "Skyler", "Jane", "John",
	"Alice", "Bob", "Charlie", "Emma", "Liam", "Olivia", 
	"Noah", "Ava", "Ethan", "Sophia", "Mason", "Mia", 
	"Lucas", "Isabella", "Sam", "Chloe", "Ben", "Grace"
]

const last_names = [
	"Doe", "White", "Schraider",
	"Smith", "Johnson", "Brown", "Taylor", "Anderson", 
	"Thomas", "Jackson", "Harris", "Martin", "Thompson", 
	"Garcia", "Martinez", "Robinson", "Clark", "Lewis"
]


			



func get_npc_name():
	return first_names.pick_random() + " " + last_names.pick_random()

func get_vibe_money_mult():
	var percentage = float(GameManager.vibe)/GameManager.max_basic_vibe
	return max(0.1,percentage)


func get_vibe_multiplier():
	var percentage = float(GameManager.vibe) / GameManager.max_vibe
	return max(0.2, 2.0 - (percentage * 2.0))
