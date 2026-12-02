extends VBoxContainer
class_name Event_Log
const MAX_ENTRIES = 6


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

	add_child(entry)
	move_child(entry, 0)

	while get_child_count() > MAX_ENTRIES:
		var oldest = get_child(get_child_count() - 1)
		remove_child(oldest)
		oldest.queue_free()

	
