extends Node
var interactions = {
	
}
var id = 0

var random_interactions = [
	{
		"log" = {
			"main": "Talked about the MSI Stealth A16 AI+ with %s",
			"second": "Had a surprisingly long conversation about gaming laptops with %s"
		},
		"effect" = {"anger": -0.015}
	},
	{
		"log" = {
			"main": "Tried flirting with %s",
			"second": "%s exchanged a few awkward compliments"
		},
		"effect" = {"anger": -0.02}
	},
	{
		"log" = {
			"main": "Got rejected by %s",
			"second": "%s wasn't interested in the conversation"
		},
		"effect" = {"anger": 0.025}
	},
	{
		"log" = {
			"main": "Had an awkward conversation with %s",
			"second": "Ran out of things to say to %s"
		},
		"effect" = {"anger": 0.01}
	},
	{
		"log" = {
			"main": "Discussed whether pineapple belongs on pizza with %s",
			"second": "Had a heated debate about pizza toppings with %s"
		},
		"effect" = {"anger": 0.005}
	},
	{
		"log" = {
			"main": "Talked about the meaning of life with %s",
			"second": "Questioned the meaning of existence with %s"
		},
		"effect" = {"anger": -0.025}
	},
	{
		"log" = {
			"main": "Discussed whether money can buy happiness with %s",
			"second": "Had a philosophical debate about wealth with %s"
		},
		"effect" = {"anger": -0.01}
	},
	{
		"log" = {
			"main": "Complained about the music with %s",
			"second": "Agreed with %s that the music could be better"
		},
		"effect" = {"anger": 0.015}
	},
	{
		"log" = {
			"main": "Shared a funny story with %s",
			"second": "Made %s laugh with a terrible joke"
		},
		"effect" = {"anger": -0.025}
	},
	{
		"log" = {
			"main": "Argued about which game is better with %s",
			"second": "Couldn't agree on a favourite game with %s"
		},
		"effect" = {"anger": 0.02}
	},
	{
		"log" = {
			"main": "Talked about their childhood with %s",
			"second": "Shared an old childhood memory with %s"
		},
		"effect" = {"anger": -0.02}
	},
	{
		"log" = {
			"main": "Gossiped about another customer with %s",
			"second": "Exchanged some questionable gossip with %s"
		},
		"effect" = {"anger": 0.005}
	},
	{
		"log" = {
			"main": "Accidentally insulted %s",
			"second": "Made a joke that %s didn't appreciate"
		},
		"effect" = {"anger": 0.04}
	},
	{
		"log" = {
			"main": "Discussed conspiracy theories with %s",
			"second": "Told %s about a suspicious theory"
		},
		"effect" = {"anger": 0.01}
	},
	{
		"log" = {
			"main": "Shared life advice with %s",
			"second": "Gave %s some questionable life advice"
		},
		"effect" = {"anger": -0.01}
	},
	{
		"log" = {
			"main": "Got into a disagreement with %s",
			"second": "Couldn't see eye to eye with %s"
		},
		"effect" = {"anger": 0.03}
	},
	{
		"log" = {
			"main": "Talked about their favourite music with %s",
			"second": "Discovered they had similar music tastes than %s"
		},
		"effect" = {"anger": -0.015}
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
	
	npc.state= Enums.states.SOCIALIZE
	npc2.state = Enums.states.SOCIALIZE
	
	await get_tree().create_timer(randf_range(2.6,4)).timeout
	if not npc or not npc2:
		return
	if npc.state == Enums.states.DEAD or npc2.state == Enums.states.DEAD:
		return
	
	if npc.interaction != interaction_id or npc2.interaction != interaction_id:
		return
	
	if npc.interaction == null or npc2.interaction == null:
		return
	if not npc.interaction == npc2.interaction:
		return
		
	var random_interaction = random_interactions.pick_random()
	var anger = random_interaction["effect"]["anger"]
	
	npc.add_log(random_interaction["log"]["main"]%npc2.npc_name,npc2.get_anger_calc(anger))
	npc2.add_log(random_interaction["log"]["second"]%npc.npc_name,npc.get_anger_calc(anger))
	
	npc.add_anger(anger)
	npc2.add_anger(anger)
	
	npc.state = Enums.states.IDLE
	npc2.state = Enums.states.IDLE
	
	interactions.erase(interaction_id)
	
	
	
	
	
	



func cancel_interaction(id):
	if not interactions.has(id):
		return

	var related_action = interactions[id]
		
	interactions.erase(id)
	var main = related_action["main"]
	var second = related_action["second"]
	
	if main and second:
		if main.state != Enums.states.DEAD:
			main.state = Enums.states.IDLE

			main.add_log("Tried to socialize with %s, got interrupted" % related_action["second"].npc_name , snappedf(main.get_anger_calc(0.12),0.01))
			main.add_anger(0.12)
			main.interaction = null
			
		if second.state != Enums.states.DEAD:
			second.state = Enums.states.IDLE
	
			second.add_log("Tried to socialize with %s, got interrupted" % related_action["main"].npc_name , snappedf(main.get_anger_calc(0.12),0.01))
	
			second.add_anger(0.12)
	
			second.interaction = null
	
	
	
	
	
	
	

	
	
