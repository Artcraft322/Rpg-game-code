extends Area2D

var can_open = false
var player = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$open.hide()
	$shop_menu.hide()
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var open = Input.is_action_just_pressed("speak")
	player = get_tree().get_first_node_in_group("player")
	
	if can_open == true && open:
		$open.hide()
		$shop_menu.show()
		$shop_menu.global_position = player.global_position
		get_tree().paused = true


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player"):
		$open.show()
		can_open = true

func _on_area_exited(area: Area2D) -> void:
	if area.is_in_group("player"):
		$open.hide()
		can_open = false


func _on_continue_pressed() -> void:
	get_tree().paused = false
	$shop_menu.hide()
	$open.show()



func _on_health_potion_pressed() -> void:
	if player.GP >= 30:
		player.GP -= 30
		player.heal_potions += 1
		$"/root/Global".assigned_text = "Bought a health potion"
	else:
		$"/root/Global".assigned_text = "Not enough Gold"
