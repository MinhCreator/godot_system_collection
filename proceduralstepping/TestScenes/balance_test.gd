extends Node3D

# USed to showcase the "balance solver" that powers the footstep generation algorithm

const SPREAD = 1.0

func _ready():
	# When the scene starts, set the goal positions of both legs to a random position
	randomize_feet()

func randomize_feet():
	$HumanoidRig.left_foot_curgoal_pos = Vector3((0.5 - randf()) * SPREAD, $HumanoidRig.FLOOR_HEIGHT, (0.5 - randf()) * SPREAD)
	$HumanoidRig.right_foot_curgoal_pos = Vector3((0.5 - randf()) * SPREAD, $HumanoidRig.FLOOR_HEIGHT, (0.5 - randf()) * SPREAD)
	$HumanoidRig.update_prev_goals()
	$HumanoidRig.update_end_goals()

func _process(delta):
	# Manual balance check
	if Input.is_action_just_pressed("balance_check"):
		var test_result = $HumanoidRig.balance_check($HumanoidRig.BALANCE_THRESHOLD, $HumanoidRig.position)
		
		if test_result == true:
			$BaseCamera/ProjectGUI/Base/TestOutput.text = "BALANCED"
			$BaseCamera/ProjectGUI/Base/TestOutput.modulate = Color.GREEN
		else:
			$BaseCamera/ProjectGUI/Base/TestOutput.text = "NOT BALANCED"
			$BaseCamera/ProjectGUI/Base/TestOutput.modulate = Color.RED
	
	if Input.is_action_just_pressed("overextend_check"):
		var test_result = $HumanoidRig.overextend_check()
		
		if test_result == true:
			$BaseCamera/ProjectGUI/Base/TestOutput.text = "OVEREXTENDED"
			$BaseCamera/ProjectGUI/Base/TestOutput.modulate = Color.RED
		else:
			$BaseCamera/ProjectGUI/Base/TestOutput.text = "NOT OVEREXTENDED"
			$BaseCamera/ProjectGUI/Base/TestOutput.modulate = Color.GREEN
	
	if Input.is_action_just_pressed("ui_accept"):
		randomize_feet()
