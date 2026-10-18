extends Node

var in_combat = false 
var enemy_turn = false
var player_turn = false
var enemy_init = 0
var player_init = 0
var initiated = false
var assigned_text : String 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if in_combat == true:
		await get_tree().process_frame
		
		if initiated == false:
			$"/root/Global".assigned_text = "a monster is attacking you."
			await get_tree().create_timer(1).timeout
			if enemy_init <= player_init:
				player_turn = true
				$"/root/Global".assigned_text = "you start"
			else:
				enemy_turn = true
				$"/root/Global".assigned_text = "enemy starts"
				
			initiated = true
		
