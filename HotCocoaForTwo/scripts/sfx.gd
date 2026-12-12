##Plays sound effects
extends Node

##Every sound the game can play. Add a line for each new sound
const SOUNDS: Dictionary = {
	"pop": preload("res://assets/Sound Effects/Pop.wav"),
	"chop": preload("res://assets/Sound Effects/Singular chop.wav"),
	"crunchy_chop": preload("res://assets/Sound Effects/Crunchy chops.wav"),
	"fast_chop": preload("res://assets/Sound Effects/Fast chopping.wav"),
	"stove": preload("res://assets/Sound Effects/Lighting stove.wav"),
	"simmer": preload("res://assets/Sound Effects/Liquid simmering_.wav"),
	"slurp": preload("res://assets/Sound Effects/Slurping.wav"),
	"sprinkles": preload("res://assets/Sound Effects/Sprinkles.wav"),
	"click": preload("res://assets/Sound Effects/Mouse Click.wav"),
	"page": preload("res://assets/Sound Effects/Page Turn.wav"),
}

func _ready() -> void:
	# Keep working while the game is paused (so menu clicks make sound)
	process_mode = Node.PROCESS_MODE_ALWAYS

##Play a sound once. Example: Sfx.play("pop")
func play(sound_name: String, volume_db: float = 0.0) -> void:
	if not SOUNDS.has(sound_name):
		push_warning("No sound called: " + sound_name)
		return
	# A new player for each sound so sounds can overlap
	var player := AudioStreamPlayer.new()
	player.stream = SOUNDS[sound_name]
	player.volume_db = volume_db
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free) # clean up when finished
