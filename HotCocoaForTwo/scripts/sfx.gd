##Plays sound effects
extends Node
const FILE = "res://assets/Sound Effects/"
const talkRates := [-0.05, 0, 0, 0, 0.025, 0.05, 0.08];
##Every sound the game can play. Add a line for each new sound
const SOUNDS: Dictionary = {
	"pop": preload(FILE + "Pop.wav"),
	"chop": preload(FILE + "Singular chop.wav"),
	"crunchy_chop": preload(FILE + "Crunchy chops.wav"),
	"fast_chop": preload(FILE + "Fast chopping.wav"),
	"stove_click": preload(FILE + "lighting_stove_click.wav"),
	"simmer": preload(FILE + "liquid-simmering-loop.wav"),
	"slurp": preload(FILE + "Slurping.wav"),
	"sprinkles": preload(FILE + "Sprinkles.wav"),
	"click": preload(FILE + "Mouse Click.wav"),
	"page": preload(FILE + "Page Turn.wav"),
	"stove_alight": preload(FILE + "lighting_stove_aflame.wav"),
	"sink_pour": preload(FILE + "Water Pouring Down Sink.wav"),
	"winning": preload(FILE + "Winning Fanfare.wav"),

}
var looping_sounds : Dictionary[String,Resource] = {}

func _ready() -> void:
	# Keep working while the game is paused (so menu clicks make sound)
	process_mode = Node.PROCESS_MODE_ALWAYS

##Play a sound once. Example: Sfx.play("pop")
func play(sound_name: String, volume_db: float = 0.0, random: bool = false, node_ptr: Node = self) -> void:
	if not SOUNDS.has(sound_name):
		push_warning("No sound called: " + sound_name)
		return
	# A new player for each sound so sounds can overlap
	var player := AudioStreamPlayer.new()
	player.stream = SOUNDS[sound_name]
	player.volume_db = volume_db
	#var variance = 0.1
	if random:
		player.pitch_scale = 1.0 + talkRates[floorf(randf() * talkRates.size())]
	node_ptr.add_child(player)
	player.play()
	player.finished.connect(player.queue_free) # clean up when finished

func toggle_loop(sound_name: String, toggle: bool = false, volume_db: float = 0.0):
	if not SOUNDS.has(sound_name):
		push_warning("No sound called: " + sound_name)
		return
	
	#toggle the song on
	if toggle:
		var player := AudioStreamPlayer.new()
		player.stream = SOUNDS[sound_name]
		player.volume_db = volume_db
	elif looping_sounds.has(sound_name):
		pass
	
	
	
	
