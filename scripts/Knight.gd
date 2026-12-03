extends Node3D
## Placeholder knight piece: a cylinder that hops between tiles.
## The mesh lives in Knight.tscn so the piece is visible in the editor.

const HOP_HEIGHT := 0.7


## Hop to `target_position` over `duration` seconds.
## Awaits the finished tween, so callers can `await knight.hop_to(...)`.
func hop_to(target_position: Vector3, duration: float) -> void:
	var start_position := position
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(_apply_hop.bind(start_position, target_position), 0.0, 1.0, duration)
	await tween.finished


func _apply_hop(progress: float, start_position: Vector3, target_position: Vector3) -> void:
	position = start_position.lerp(target_position, progress)
	position.y += sin(progress * PI) * HOP_HEIGHT
