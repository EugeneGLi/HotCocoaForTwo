extends Area2D

##The amount of time the cup must stay over the sink
@export var empty_time: float = 3.0
##How long each cup has been over the sink
var seconds_over_sink: Dictionary = {}

func _physics_process(delta: float) -> void:
	# Find the cups that have a drink and are over the sink right now
	var cups_here: Array = []
	for body in get_overlapping_bodies():
		if "has_drink" in body and body.has_drink:
			cups_here.append(body)
	# Count the time for each cup over the sink
	for cup in cups_here:
		seconds_over_sink[cup] = seconds_over_sink.get(cup, 0.0) + delta
		# The drink fades out as the time runs down
		cup.set_drink_alpha(1.0 - seconds_over_sink[cup] / empty_time)
		if seconds_over_sink[cup] >= empty_time:
			cup.clear_cup()
			cup.set_drink_alpha(1.0) # un-fade for the next drink
			seconds_over_sink.erase(cup)
			Sfx.play("sink_pour")
	# A cup that left the sink starts over
	for cup in seconds_over_sink.keys():
		if not cups_here.has(cup):
			cup.set_drink_alpha(1.0)
			seconds_over_sink.erase(cup)
