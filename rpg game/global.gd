extends Node

var in_combat = false 
var enemy_turn = false
var player_turn = false
var enemy_init = 0
var player_init = 0
var initiated = false
var assigned_text : String 
var occupied_cells: Dictionary = {}
var enemies = []
var just_won = true
var reset = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if in_combat == true:
		just_won = false
		
		if initiated == false:
			initiated = true # Set this IMMEDIATELY to lock out subsequent frames
			$"/root/Global".assigned_text = "a monster is attacking you."
			await get_tree().create_timer(1).timeout
			
			if enemy_init <= player_init:
				player_turn = true
				$"/root/Global".assigned_text = "you start"
			else:
				enemy_turn = true
				$"/root/Global".assigned_text = "enemy starts"
	
	if just_won == false && !in_combat:
		just_won = true
		assigned_text = "You won!!!"
	
	if enemy_turn:
		enemy_turn = false # Lock immediately so it doesn't re-trigger next frame
		for enemy in enemies:
			enemy.on_turn()
		player_turn = true # Switch to player after ALL enemies finish
		
	if enemies == []:
		in_combat = false
		initiated = false
		player_turn = false
		enemy_turn = false
		player_init = 0
		enemy_init = 0
