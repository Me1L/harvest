extends Node
var interactions = {
	
}
var id = 0

var random_interactions = [
	  {
	"log" = {
		"main"="Talked about the MSI stealth A16 AI+ with %s",
		"second" = "Talked about the MSI stealth A16 AI+ with %s"
		},
	
	"effect" = {
		"anger" = -0.2
		}
	}
	
]




func add_interaction(npc,npc2):
	id+=1
	var interaction_id = id
	npc.force_say("🗣️",npc,npc2)
	npc2.force_say("🗣️",npc,npc2)
	
	interactions[id] = {
		"main":npc,
		"second":npc2,
		
	}
	
	npc.interaction = id
	npc2.interaction = id
	
	
	var related_record = interactions[id]
	
	related_record["main"].state = Enums.states.SOCIALIZE
	related_record["second"].state = Enums.states.SOCIALIZE
	
	await get_tree().create_timer(randf_range(2.6,4)).timeout
	if not npc.interaction or not  npc2.interaction:
		return
	if npc.interaction != interaction_id or npc2.interaction != interaction_id:
		return
		
	var random_interaction = random_interactions.pick_random()
	var anger = random_interaction["effect"]["anger"]
	
	npc.add_log(random_interaction["log"]["main"]%npc2.npc_name,anger)
	npc2.add_log(random_interaction["log"]["second"]%npc.npc_name,anger)
	
	npc.add_anger(anger)
	npc2.add_anger(anger)
	
	npc.state = Enums.states.IDLE
	npc2.state = Enums.states.IDLE
	
	
	
	
	
	



func cancel_interaction(id):
	var related_action = interactions[id]
	var main = related_action["main"]
	var second = related_action["second"]
	
	main.state = Enums.states.IDLE
	second.state = Enums.states.IDLE
	
	main.add_log("Tried to socialize with %s, got interrupted" % related_action["second"].npc_name , snappedf(main.get_anger_calc(0.12),0.01))
	second.add_log("Tried to socialize with %s, got interrupted" % related_action["main"].npc_name , snappedf(main.get_anger_calc(0.12),0.01))
	
	main.add_anger(0.12)
	second.add_anger(0.12)
	
	main.interaction = null
	second.interaction = null
	
	interactions.erase(id)
	
	
	
	
	
	

	
	
