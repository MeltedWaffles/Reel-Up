class_name Main extends Node

const PLAYER_SCENE_UID: String = "uid://cntwvpvk6ge1a"
const ROD_SCENE_UID: String = "uid://1j1u0t6x55md"

var player: Player = null
var rod: Node2D = null
var _current_level: BaseLevel = null

@onready var entity_root: Node2D = %EntityRoot
@onready var level_root: Node2D = %LevelRoot

@onready var debug_root: Control = %DebugRoot

func _ready() -> void:
	Global.MAIN = self
	
	Global.entity_root = entity_root
	Global.level_root = level_root

func _init_player():
	var player_scene: PackedScene = ResourceLoader.load(PLAYER_SCENE_UID) as PackedScene
	if player_scene == null:
		push_error("Could not load player scene: " + PLAYER_SCENE_UID)
		return
		
	var line_scene: PackedScene = ResourceLoader.load(ROD_SCENE_UID) as PackedScene
	if line_scene == null:
		push_error("Could not load line scene: " + PLAYER_SCENE_UID)
		return
		
	player = player_scene.instantiate() as Player
	rod = line_scene.instantiate()
	
	if player == null:
		push_error("Player scene could not be loaded or is not is not Player type")
		return
	
	Global.player = player
	entity_root.add_child(player)
	entity_root.add_child(rod)
	
func _place_player_at_spawn():
	if player == null:
		push_error("Player is null")
		return
	if _current_level == null:
		push_error("Current level is null")
		return
	
	player.global_position = _current_level.player_spawn.global_position

func _deferred_load_level(level_scene_uid: String):
	if _current_level != null:
		_current_level.queue_free()
	
	await get_tree().process_frame
	
	var new_level_packed: PackedScene = ResourceLoader.load(level_scene_uid, "PackedScene") as PackedScene	
	if new_level_packed == null:
		push_error("Could not load level as a packed scene: "+level_scene_uid)
		return
	
	_current_level = new_level_packed.instantiate() as BaseLevel
	if _current_level == null:
		push_error("Level scene could not be loaded or is not level type")
	
	level_root.add_child(_current_level)
	
	await get_tree().process_frame
	
	_place_player_at_spawn()
	
func load_level(level_scene: String):
	_deferred_load_level(level_scene)
