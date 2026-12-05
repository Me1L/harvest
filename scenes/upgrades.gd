
extends PanelContainer

@export var job = "bartender"
@export var upgrade_id = "faster_hands"

@onready var upgrade_name = $MarginContainer/VBoxContainer/Header/UpgradeName
@onready var description = $MarginContainer/VBoxContainer/Header/Description

@onready var before = $MarginContainer/VBoxContainer/HBoxContainer/Before
@onready var after = $MarginContainer/VBoxContainer/HBoxContainer/After

@onready var buy_button = $MarginContainer/VBoxContainer/Button


func _ready():
	buy_button.pressed.connect(_on_buy_pressed)
	EmployeeUpgradeManager.upgrades_updated.connect(_on_upgrades_updated)
	GameManager.money_changed.connect(_on_money_changed)

	update_card()

func update_card():
	
	var upgrade = EmployeeUpgradeManager.get_upgrade(job, upgrade_id)
	if upgrade.is_empty():
		
		return

	var current = EmployeeUpgradeManager.get_upgrade_value(job, upgrade_id)
	var next = EmployeeUpgradeManager.get_next_upgrade_value(job, upgrade_id)
	var cost = EmployeeUpgradeManager.get_upgrade_cost(job, upgrade_id)
	var suffix = upgrade.get("display_suffix", "")
	upgrade_name.text = upgrade["name"]
	description.text = upgrade["description"]

	before.text = str(current) + suffix
	after.text = str(next) + suffix

	if is_equal_approx(current, next):
		buy_button.text = "MAX LEVEL"
		buy_button.disabled = true
	else:
		buy_button.text = "$" + str(cost)
		buy_button.disabled = GameManager.money < cost

func _on_buy_pressed():
	EmployeeUpgradeManager.purchase_upgrade(job, upgrade_id)


func _on_upgrades_updated(updated_job: String):
	if updated_job == job:
		update_card()


func _on_money_changed(_value, _reason):
	update_card()
