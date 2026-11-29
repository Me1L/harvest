extends Node
var interactions = {
	
}
var id = 0






func add_interaction(npc,npc2):
	id+=1
	interactions[id] = {
		"main":npc,
		"second":npc2,
		
	}
	
	var related_record = interactions[id]
	related_record["main"].state = Enums.states.SOCIALIZE
	related_record["second"].state = Enums.states.SOCIALIZE
	
	
	
	
	
	return id



func cancel_interaction(id):
	var related_action = interactions[id]
	var main = related_action["main"]
	var second = related_action["second"]
	
	main.state = Enums.states.IDLE
	second.state = Enums.states.IDLE
	
	main.add_log("Tried to socialize with %s, got interrupted" % related_action["second"] , -snappedf(main.get_anger_calc(0.12),0.01))
	second.add_log("Tried to socialize with %s, got interrupted" % related_action["main"] , -snappedf(main.get_anger_calc(0.12),0.01))
	
	main.add_anger(0.12)
	second.add_anger(0.12)
	
	interactions.erase(id)

	
	
	
	
	

	
	
