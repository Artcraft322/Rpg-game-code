extends TileMapLayer

var cell_size = 16
var astar_grid = AStarGrid2D.new()
var path = []
var music_playing = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void: #defines everything
	add_to_group("path")
	astar_grid.region = get_used_rect()
	astar_grid.cell_size = Vector2(cell_size,cell_size)
	astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar_grid.update()
	astar_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	astar_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_CHEBYSHEV
	astar_grid.update()
	
func get_path_to_player(enemy_global_pos : Vector2, player_global_pos : Vector2):
	var start_cell = local_to_map(to_local(enemy_global_pos))
	var end_cell = local_to_map(to_local(player_global_pos))
	if astar_grid.is_in_boundsv(start_cell) and astar_grid.is_in_boundsv(end_cell):
		return astar_grid.get_id_path(start_cell, end_cell)
	if path.size() > 1:
		path.pop_back()
	
	return[]
func _process(_delta: float) -> void:
	if $"/root/Global".in_combat == false && music_playing == false:
		$music.play()
		music_playing = true
	elif $"/root/Global".in_combat == true:
		$music.stop()
		music_playing = false


func _on_music_finished() -> void:
	$music.play()
