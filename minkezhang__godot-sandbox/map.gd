extends Node2D


## Calculate the isometric map coordinates which corresponds to the input grid cell.
##
## Isometric tiles need to convey depth, which means cells in higher orthogonal
## grid layers need to "float". 
func _base_to_render_cell(layer: int, ortho: Vector2i) -> Vector2i:
	# We are treating higher TileMap layers as higher in elevation, which means
	# they should be drawn above the bottom tiles in 3D.
	#
	# This assumes the tile_layout property of the TileSet is DIAMOND_DOWN.
	return Vector2i(ortho.x - layer, ortho.y - layer)


## Select the appropriate (layer, cell) from the given local mouse coordinates.
func select_cell(local: Vector2):
	var apparent = $Render.local_to_map(local)
	var actual : Vector2i
	
	var center = $Render.map_to_local(apparent)
	var offset = local - center
	
	var layer : int
	var found = false
	var n = $Base.get_layers_count()
	for l in range(n - 1, -1, -1):
		var shift = Vector2i(l, l)
		if $Base.get_cell_source_id(l, apparent + shift) >= 0:
			found = true
			layer = l
			actual = apparent + shift
			break
	
	if not found:
		return {}
	
	# Cannot select a cell if the immediate layer above is occupied.
	if layer + 1 < n and $Base.get_cell_source_id(layer + 1, actual) >= 0:
		return {}
	
	# We do not need to check cells in the same layer.
	for l in range(n - 1, layer, -1):
		var shift = Vector2i(l - layer - 1, l - layer - 1)
		
		# Target may be obscured by cell on a higher level (i.e. A is obscured by
		# D).
		#
		#  A
		# B C
		#  D
		#
		# We do not need to check the case where A is obscured by D; in this case, the cell would
		# never be visible, and we would have returned D.
		var check : Vector2i
		
		# If X < 0, then the cursor lies on the left half of the tile; this
		# means that we need to check for partial left-side occlusion.
		if offset.x < 0:
			# Target may be obscured by a left-adjacent cell on a higher level,
			# i.e. A is obscured by B.
			check = Vector2i(0, 1)
		else:
			# Target may be obscured by a right-adjacent cell on a higher level,
			# i.e. A is obscured by C.
			check = Vector2i(1, 0)
		
		if $Base.get_cell_source_id(l, actual + check + shift) >= 0:
			return {}
	
	return {
		"layer": layer,
		"cell": actual,
	}


## Dynamically generates the Render TileMap.
func _ready():
	$Base.visible = false
	
	for i in range($Render.get_layers_count()):
		$Render.remove_layer(i)
	for i in range($Highlight.get_layers_count()):
		$Highlight.remove_layer(i)
	
	for i in range($Base.get_layers_count()):
		$Render.add_layer(i)
		$Render.set_layer_y_sort_enabled(i, true)
		$Render.set_layer_z_index(i, i)
		
		$Highlight.add_layer(i)
		$Highlight.set_layer_y_sort_enabled(i, true)
		$Highlight.set_layer_z_index(i, i)

		for c in $Base.get_used_cells(i):
			var atlas = $Base.get_cell_atlas_coords(i, c)
			$Render.set_cell(i, _base_to_render_cell(i, c), $Base.get_cell_source_id(i, c), atlas)
