extends Area2D

var player = null
var used = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$heal.hide()
	$damage.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if used:
		$heal.hide()
		$damage.hide()




func _on_heal_pressed() -> void:
	player.health += 7
	used = true
	player.last_respawn = global_position



func _on_damage_pressed() -> void:
	player.attack_damage += 3
	used = true
	player.last_respawn = global_position


func _on_area_shape_entered(_area_rid: RID, area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	if used == false:
		if area.is_in_group("player") && $"/root/Global".in_combat == false:
			$heal.show()
			$damage.show()
			player = area


func _on_area_shape_exited(_area_rid: RID, _area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	$heal.hide()
	$damage.hide()
	player = null
