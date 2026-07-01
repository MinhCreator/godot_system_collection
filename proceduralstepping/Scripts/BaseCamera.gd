extends Camera3D

## The code that runs the baseic camera used by the application
@export var start_pos = Vector3(0, 0, 0)
@export var start_y_rot = 0
@export var speed_mult = 1.0
const LOOKAROUND_SPEED = 10.0
const MOVE_SPEED = 1.0

var rot_x = 0
var rot_y = 0
var mouse_pos_last_frame = Vector2(0,0)

func _ready():
	## Called on application start
	self.basis = Basis(Quaternion(Vector3(0, 1, 0), start_y_rot))
	self.position = start_pos
	rot_x = start_y_rot

func _process(delta):
	
	var cur_mouse_pos = get_viewport().get_mouse_position()
	
	if Input.is_action_pressed("look_around"):
		# modify accumulated mouse rotation
		rot_x -= (cur_mouse_pos - mouse_pos_last_frame).x * LOOKAROUND_SPEED * delta
		rot_y -= (cur_mouse_pos - mouse_pos_last_frame).y * LOOKAROUND_SPEED * delta
		
		#  X rotation
		var x_quat = Quaternion(transform.basis.y, rot_x)
		transform.basis = Basis(x_quat)
		
	
	mouse_pos_last_frame = cur_mouse_pos
	
	var mod_speed_mult = speed_mult
	
	if Input.is_action_pressed("camera_sprint"):
		mod_speed_mult *= 2.0
	
	if Input.is_action_pressed("move_forward"):
		position -= transform.basis.z * MOVE_SPEED * delta * mod_speed_mult
	if Input.is_action_pressed("move_backward"):
		position += transform.basis.z * MOVE_SPEED * delta * mod_speed_mult
	if Input.is_action_pressed("move_left"):
		position -= transform.basis.x * MOVE_SPEED * delta * mod_speed_mult
	if Input.is_action_pressed("move_right"):
		position += transform.basis.x * MOVE_SPEED * delta * mod_speed_mult
	if Input.is_action_pressed("camera_up"):
		position += transform.basis.y * MOVE_SPEED * delta * speed_mult
	if Input.is_action_pressed("camera_down"):
		position += -transform.basis.y * MOVE_SPEED * delta * speed_mult
