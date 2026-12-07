##The serving counter, bring a cup with a drink here to end the game
extends Area2D

##The win screen listens to this
signal cup_served()

var served := false # so the win only happens once

##Runs when anything solid enters the counter zone
func _on_body_entered(body: Node2D) -> void:
	if served:
		return
	if "has_drink" in body and body.has_drink:
		served = true
		print("Served: ", body.drink_name)
		cup_served.emit()
