extends CharacterBody3D

var logs: int = 0

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "right", "up", "down")
	velocity = Vector3(direction.x, 0.0, direction.y) * 4.0
	move_and_slide()
	$carriedLog.visible = logs > 0

func _on_harvest_range_body_entered(body: Node3D) -> void:
	if body != self:
		return

	var tree := get_node_or_null("../lootree/Sprite3D")
	if tree == null or tree.is_queued_for_deletion():
		return

	logs += 3
	tree.queue_free()
	print("Logs: ", logs)
