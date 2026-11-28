extends Node
var vibe = 1:
	set(value):
			vibe = minf(value,0.1)
			
var max_vibe = 1
var reputation = 1




func get_vibe_multiplier():
	var percentage = float(vibe) / max_vibe
	return max(0.2, 2.0 - (percentage * 2.0))
