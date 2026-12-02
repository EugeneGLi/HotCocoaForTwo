class_name ChopCircle
extends Node2D

var progress: float = 0.0

func set_progress(value: float) -> void:
	progress = clampf(value, 0.0, 1.0)
	queue_redraw()

func _draw() -> void:
	var radius := 18.0
	draw_circle(Vector2.ZERO, radius, Color(0.15, 0.15, 0.15, 0.45))

	if progress <= 0.0:
		return

	var points := PackedVector2Array([Vector2.ZERO])
	var steps := 48
	for i in range(steps + 1):
		var angle := -PI / 2.0 + TAU * progress * float(i) / float(steps)
		points.append(Vector2(cos(angle), sin(angle)) * radius)

	draw_colored_polygon(points, Color(1.0, 0.85, 0.0, 0.9))
