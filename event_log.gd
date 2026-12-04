extends VBoxContainer
class_name Event_Log
const MAX_ENTRIES = 12


func add_event(message, category = "general"):
	print("adding entry")
	var entry = Label.new()
	entry.text = message
	entry.autowrap_mode = TextServer.AUTOWRAP_WORD
	
	
	entry.add_theme_color_override("font_outline_color", Color("#17191F"))
	entry.add_theme_constant_override("outline_size", 3)

	if category == "decrease_vibe":
		entry.add_theme_color_override("font_color", Color("#FF6666"))
	if category == "increase_vibe":
		entry.add_theme_color_override("font_color", Color("487fffff"))
	
	elif category == "money":
		entry.add_theme_color_override("font_color", Color("#75E69A"))
	elif category == "quest":
		entry.add_theme_color_override("font_color",Color(0.931, 0.682, 0.177, 1.0))
	elif category == "failed":
		entry.add_theme_color_override("font_color",Color(0.799, 0.328, 0.398, 1.0))
		

	add_child(entry)

	while get_child_count() > MAX_ENTRIES:
		var oldest = get_child(0)
		remove_child(oldest)
		oldest.queue_free()
		
	await get_tree().process_frame
	get_parent().scroll_vertical = get_parent().get_v_scroll_bar().max_value

	
func _ready():
	GameManager.event_logged.connect(self.add_event)
