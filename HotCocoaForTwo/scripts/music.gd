##Plays background music
extends Node

##The songs to shuffle between. Add or remove a line to change the playlist
const SONGS: Array[String] = [
	"res://assets/Music/Song1.mp3", # ES_soft snow - baegal
	"res://assets/Music/Song2.mp3", # ES_Sleigh It Ain't So - Jobii
]

const VOLUME_DB := -12.0
var player := AudioStreamPlayer.new() # the thing that plays the song
var queue: Array[String] = [] # songs still waiting to play
var last_song := "" # the song that just played

func _ready() -> void:
	# Keep playing while the game is paused
	process_mode = Node.PROCESS_MODE_ALWAYS
	player.volume_db = VOLUME_DB
	add_child(player)
	player.finished.connect(play_next) # when a song ends, start another
	play_next()

##Picks the next song and plays it
func play_next() -> void:
	if queue.is_empty():
		refill_queue()
	if queue.is_empty():
		return # no songs were found
	var path: String = queue.pop_front()
	last_song = path
	player.stream = load(path)
	player.play()

##Shuffles all the songs into a new play order
func refill_queue() -> void:
	for path in SONGS:
		if ResourceLoader.exists(path):
			queue.append(path)
		else:
			push_warning("Music file not found: " + path)
	queue.shuffle()
	# don't start the new round with the song that just played
	if queue.size() > 1 and queue[0] == last_song:
		queue.reverse()
