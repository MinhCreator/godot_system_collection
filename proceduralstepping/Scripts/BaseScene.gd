extends Node3D

var total_time = 0.0
var floor_height = -0.5


# Called when the node enters the scene tree for the first time.
func _ready():
	floor_height = -0.5


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#$HumanoidRig.position += $HumanoidRig.transform.basis.z * delta
	#$HumanoidRig.rotation.y += 0.5 * delta
	total_time += delta
	
	#$HumanoidRig.position.x = cos(total_time)
	$HumanoidRig.position.z = sin(total_time) * 1.0
	$HumanoidRig2.position.z = -sin(total_time) * 1.0
	
	if Input.is_action_just_pressed("ui_page_up"):
		floor_height += 0.1
	if Input.is_action_just_pressed("ui_page_down"):
		floor_height -= 0.1
	
	$FLOOR.position.y = floor_height


func heightmap_sample(pos):
	# Make this return a constant height for the floor that can be changed
	return floor_height
