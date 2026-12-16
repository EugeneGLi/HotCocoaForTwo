extends CanvasLayer

@export var pot: Pot

@onready var progress_label: Label = %ProgressLabel
@onready var progress_bar: ProgressBar = %ProgressBar

func _ready() -> void:
	if pot == null:
		push_error("Ingredient progress UI requires a pot reference")
		return
	pot.contents_changed.connect(_sync_progress)
	_sync_progress(pot.content_types.size())

func _sync_progress(total_ingredients: int) -> void:
	var total_steps := maxi(pot.max_ingredients, 1)
	var progress := clampi(total_ingredients + 1, 1, total_steps)
	progress_label.text = "%d/%d" % [progress, total_steps]
	progress_bar.max_value = total_steps
	progress_bar.value = progress
