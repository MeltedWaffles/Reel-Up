class_name BaseLevel extends Node2D

@export var player_spawn: PlayerSpawn

func _ready() -> void:
	if player_spawn == null:
		push_error("Player spawnpoint not defined in level")
		return
