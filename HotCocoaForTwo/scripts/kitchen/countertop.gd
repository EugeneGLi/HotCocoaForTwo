##The serving counter, put two full cups on the plate together to end the game
extends Area2D

##The end screen listens to this
signal cup_served()
##How many full cups must be on the plate at once
@export var cups_needed: int = 2
var cups_on_plate: Array = [] # every cup currently touching the plate
var served := false # make sure the win only happens once

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

##Runs when anything solid enters the plate zone
func _on_body_entered(body: Node2D) -> void:
	if "has_drink" in body: # only cups matter
		cups_on_plate.append(body)
		check_win()

##Runs when something leaves the plate zone
func _on_body_exited(body: Node2D) -> void:
	cups_on_plate.erase(body)

##Counts the full cups on the plate and "wins" if there are enough
func check_win() -> void:
	if served:
		return
	var full_cups := 0
	for cup in cups_on_plate:
		if cup.has_drink:
			full_cups += 1
	if full_cups >= cups_needed:
		Sfx.play("winning")
		served = true
		cup_served.emit()
