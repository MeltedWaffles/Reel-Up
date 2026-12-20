extends Node

var	MAIN: Main

func _ready() -> void:	
	await get_tree().process_frame
	
	MAIN = Global.MAIN
	MAIN._init_player()
	MAIN.load_level("uid://bbluy3ha1w0n3")
