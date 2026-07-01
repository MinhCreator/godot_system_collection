extends Node3D

## USed un the tenacle test scene
## Makes the goal position move around the center

var total_time = 0
@export var set_goal_pos_center = Vector3(0,0,0)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _ready():
	$FABRIKChain.goal_position = set_goal_pos_center

func _physics_process(delta):
	total_time += delta
	var offset = Vector3(sin(total_time * 2), 0, cos(total_time))
	$FABRIKChain.goal_position = offset + set_goal_pos_center
