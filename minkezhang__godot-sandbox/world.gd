extends Node2D

var t = Transform2D(
	Vector2(0.5, 0.25),  # X'
	Vector2(-0.5, 0.25),  # Y'
	Vector2(16, -8),  # O'
)


func _process(_delta):
	# TODO(minkezhang): Create a TileMap signal and pass this "set_target" to look up the appropriate cell.
	# if Input.is_action_just_released("select"):
		
	var mpos = get_global_mouse_position()
	var cell = $Map.select_cell($Map/Render.to_local(mpos))
		
	$Map/Highlight.set_highlights([cell], $Map/Highlight.SELECT)
	"""




		var cell: Vector2 = r.local_to_map(r.to_local(click_position))
		
		var test : Dictionary = $Map.get_layer_and_cell(r.to_local(click_position))
		print(test)
		
		var target := to_global(l.map_to_local(cell))
		
		print("clicked = ", click_position, "; local = ", r.to_local(click_position), "; cell = ", cell, "; global target = ", target)

		$Tank/Character2D.target = target
	"""
		# $Tank/Sprite2D.position = t * $Tank/Character2D.position
