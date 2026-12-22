extends Node2D

const VERTEXES: int = 6
const VERTEX_SHAPE: CircleShape2D = preload("uid://dxnmca8btqijq")
const VERTEX_DISTANCE: float = 5

const JOINT_BIAS: float = 0
const JOINT_DAMPING: float = 2
const JOINT_STIFFNESS: float = 300
const VERTEX_LINEAR_DAMPING: float = 1.5

@onready var PLAYER: Player = Global.player 

var ROOT: Marker2D
var ROOT_POS: Vector2

var ROOT_VERTEX: AnimatableBody2D
var END_VERTEX: RigidBody2D
var vertexes: Array[PhysicsBody2D]
var springs: Array[DampedSpringJoint2D]
var line: Line2D

const FLING_FORCE: int = 70000
const FLING_DURATION: float = 0.2
var fling_vector: Vector2
var fling_left: float = 0

var stuck: bool = false

const BUNGEE_LENGTH: float = 100
var REEL_SPEED: float = 30
var BUNGEE_STIFFNESS: float = 1
const BUNGEE_DAMPING: float = 1

func apply_bungee(delta: float) -> void:
	if Input.is_action_pressed("player_reel"):
		BUNGEE_STIFFNESS += REEL_SPEED * delta
		
	var offset := END_VERTEX.global_position - ROOT.global_position
	var stretch := offset.length() - BUNGEE_LENGTH
	if stretch <= 0.0:
		return 

	var direction := offset.normalized()
	var speed_toward_hook := PLAYER.velocity.dot(direction)
	var pull := stretch * BUNGEE_STIFFNESS - speed_toward_hook * BUNGEE_DAMPING
	PLAYER.velocity += direction * maxf(pull, 0.0) * delta

func _ready() -> void:
	await get_tree().process_frame
	ROOT = PLAYER.rod_tip
	ROOT_POS = ROOT.global_position
	
	_init_line_visual()
	_init_line()
	
	END_VERTEX.body_entered.connect(_on_end_body_entered)
	
func _on_end_body_entered(_body: Node):
	if fling_left > 0 and not stuck:
		_stick()
		
func _stick():
	stuck = true
	fling_left = 0.0
	END_VERTEX.set_deferred("freeze", true)
	
func _unstick():
	BUNGEE_STIFFNESS = 1
	stuck = false
	fling_left = 0.0
	END_VERTEX.freeze = false

func _init_line_visual() -> void:
	line = Line2D.new()
	line.width = 4.0
	line.default_color = Color.WHITE
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.antialiased = true
	line.top_level = true
	add_child(line)

func make_vertex() -> RigidBody2D:
	var vertex := RigidBody2D.new()
	var collider := CollisionShape2D.new()
	collider.shape = VERTEX_SHAPE
	vertex.add_child(collider)
	vertex.linear_damp = VERTEX_LINEAR_DAMPING
	
	vertex.set_collision_mask_value(1, false)
	vertex.set_collision_mask_value(2, true)
	vertex.set_collision_layer_value(1, false)
	vertex.set_collision_layer_value(3, true)
	var mat := PhysicsMaterial.new()
	mat.friction = 0.0
	mat.bounce = 0.0
	vertex.physics_material_override = mat
	
	return vertex

func _init_line() -> void:
	ROOT_VERTEX = AnimatableBody2D.new()
	ROOT_VERTEX.sync_to_physics = false
	ROOT_VERTEX.name = "Root"
	ROOT_VERTEX.set_collision_mask_value(1, false)
	ROOT_VERTEX.set_collision_mask_value(2, true)
	ROOT_VERTEX.set_collision_layer_value(1, false)
	ROOT_VERTEX.set_collision_layer_value(3, true)
	var root_collider := CollisionShape2D.new()
	root_collider.shape = VERTEX_SHAPE
	ROOT_VERTEX.add_child(root_collider)
	ROOT_VERTEX.position = to_local(ROOT_POS)
	add_child(ROOT_VERTEX)

	vertexes.append(ROOT_VERTEX)

	for i in range(VERTEXES - 2):
		var vertex := make_vertex()
		vertex.name = "V" + str(i + 1)
		vertex.position = to_local(ROOT_POS + Vector2(0, (i + 1) * VERTEX_DISTANCE))
		add_child(vertex)
		vertexes.append(vertex)
		
	END_VERTEX = make_vertex()
	END_VERTEX.name = "End"
	END_VERTEX.contact_monitor = true
	END_VERTEX.max_contacts_reported = 4
	END_VERTEX.freeze_mode = RigidBody2D.FREEZE_MODE_STATIC
	vertexes.append(END_VERTEX)
	END_VERTEX.position = to_local(ROOT_POS + Vector2(0, (VERTEXES - 1) * VERTEX_DISTANCE))
	add_child(END_VERTEX)
	for i in range(VERTEXES - 1):
		var joint: DampedSpringJoint2D = DampedSpringJoint2D.new()
		joint.name = "S" + str(i + 1)

		add_child(joint)
		joint.rest_length = VERTEX_DISTANCE
		joint.length = VERTEX_DISTANCE
		joint.damping = JOINT_DAMPING
		joint.stiffness = JOINT_STIFFNESS
		joint.global_position =  ROOT_POS + Vector2(0, i * VERTEX_DISTANCE)
		joint.node_a = joint.get_path_to(vertexes[i])
		joint.node_b = joint.get_path_to(vertexes[i + 1])
		joint.bias = JOINT_BIAS
		joint.disable_collision = true
		
		springs.append(joint)

func display_line():
	var pts := PackedVector2Array()
	for v in vertexes:
		pts.append(v.global_position)
	line.points = pts

func fling(delta: float):
	if Input.is_action_just_pressed("player_fish") && PLAYER:
		if stuck:
			_unstick()
		else:
			fling_left = FLING_DURATION
	if fling_left <= 0.0:
		return
	END_VERTEX.apply_central_force((get_global_mouse_position() - END_VERTEX.global_position).normalized() * FLING_FORCE)
	fling_left -= delta
	
func _physics_process(delta: float) -> void:
	if ROOT && ROOT_VERTEX:
		ROOT_VERTEX.global_position = ROOT.global_position
		display_line()
		fling(delta)
		if stuck:
			apply_bungee(delta)
