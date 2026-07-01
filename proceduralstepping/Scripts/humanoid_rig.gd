extends PathFollow3D

var total_time = 0

enum {LEFT_STEP, RIGHT_STEP}

@export var active_stepping = true
@export var dominant_foot = RIGHT_STEP
@export var stance_width = 0.1
@export var step_length = 0.3
const BACK_THRESHOLD = 0.1 # When do we consider a foot as "behind" us
const BALANCE_THRESHOLD = 0.1
@export var STEP_SPEED = 0.35
@export var step_curve : Curve;
const VELOCITY_CORRECTION = 30
const SEARCH_AMOUNT = 0.75
const MAX_SEARCH_DEPTH = 4
var state = RIGHT_STEP;
var step_time = 0.0;
var step_end_time = 1.0;
var in_step = false;

@onready var right_leg = $RightLeg
@onready var left_leg = $LeftLeg

var wait_over = false

@export var FLOOR_HEIGHT = -0.5 # If no heightmap is provided, we will use this number
@export var heightmap_node : Node = null ## We will call the "heightmap_sample(Vec3)" method on this node to get a Y value and a normal vec

var hip_offset = Vector3(0,0,0)

func get_floor_height_at(pos : Vector3):
	## Returns the Y value (height) of the floor/ground at the given position
	if heightmap_node == null:
		return FLOOR_HEIGHT
	elif !heightmap_node.has_method("heightmap_sample"):
		return FLOOR_HEIGHT
	else:
		return heightmap_node.heightmap_sample(pos)

var last_pos = self.position
var velocity = Vector3(0,0,0)
var is_on_path = false
const PATH_SPEED = 0.8

# Live foot goal position
var left_foot_curgoal_pos = Vector3()
var right_foot_curgoal_pos = Vector3()

# End-goal this step
var left_foot_endgoal_pos = Vector3()
var right_foot_endgoal_pos = Vector3()

# End-goal last step
var left_foot_prevgoal_pos = Vector3()
var right_foot_prevgoal_pos = Vector3()

var left_foot_direction = self.transform.basis.z
var right_foot_direction = self.transform.basis.z

## Holds all the code for a basic humanoid rig

func update_prev_goals():
	## Set the previous goal positions to the feet's current positions
	right_foot_prevgoal_pos = right_foot_curgoal_pos
	left_foot_prevgoal_pos = left_foot_curgoal_pos

func update_end_goals():
	## Set the previous goal positions to the feet's current positions
	right_foot_endgoal_pos = right_foot_curgoal_pos
	left_foot_endgoal_pos = left_foot_curgoal_pos

func set_right_leg_goal_position_global(pos: Vector3):
	## Sets the goal position of the right leg in regards to the global coordinate system
	right_leg.goal_position = (pos - self.position)  * transform.basis.get_rotation_quaternion()

func set_left_leg_goal_position_global(pos: Vector3):
	## Sets the goal position of the left leg in regards to the global coordinate system
	left_leg.goal_position = (pos - self.position)  * transform.basis.get_rotation_quaternion() 

func put_feet_in_start_pos(floor_h = FLOOR_HEIGHT):
	print("RESETTING FEET")
	in_step = false
	left_foot_curgoal_pos = Vector3(-stance_width , floor_h, 0) + position
	left_foot_curgoal_pos.y = floor_h
	right_foot_curgoal_pos = Vector3(stance_width , floor_h, 0) + position
	right_foot_curgoal_pos.y = floor_h
	left_foot_endgoal_pos = left_foot_curgoal_pos
	right_foot_endgoal_pos = right_foot_curgoal_pos
	left_foot_prevgoal_pos = left_foot_curgoal_pos
	right_foot_prevgoal_pos = right_foot_curgoal_pos
	set_right_leg_goal_position_global(right_foot_curgoal_pos)
	set_left_leg_goal_position_global(left_foot_curgoal_pos)

func _ready():
	## Set the start goal position in rest position
	
	if get_parent() is Path3D:
		is_on_path = true
		progress = 0.0
	
	left_foot_curgoal_pos = Vector3(-stance_width , FLOOR_HEIGHT, 0) + position
	left_foot_curgoal_pos.y = FLOOR_HEIGHT
	right_foot_curgoal_pos = Vector3(stance_width , FLOOR_HEIGHT, 0) + position
	right_foot_curgoal_pos.y = FLOOR_HEIGHT
	left_foot_endgoal_pos = left_foot_curgoal_pos
	right_foot_endgoal_pos = right_foot_curgoal_pos
	left_foot_prevgoal_pos = left_foot_curgoal_pos
	right_foot_prevgoal_pos = right_foot_curgoal_pos
	
	# Arms for now
	$TorsoBottom/TorsoTop/RightArm.goal_position = Vector3(0.8, -0.4, 0.0)
	$TorsoBottom/TorsoTop/LeftArm.goal_position = Vector3(-0.8, -0.4, 0.0)

func get_step_time(start_pos, end_pos):
	## Returns the time a step should take given our current velocity
	return STEP_SPEED

func set_hip_pos():
	# Sets the position of the hip of the rig
	$TorsoBottom.position = hip_offset + Vector3(0, -0.197, 0)
	$LeftLeg.position = hip_offset + Vector3(-0.137, -0.4, 0)
	$RightLeg.position = hip_offset + Vector3(0.137, -0.4, 0)

func step_interp(delta):
	# CODE THAT PERFORMS THE STEPPING
		step_time += delta
		
		var base_normal_time = step_time / step_end_time
		var normalized_time = step_curve.sample(base_normal_time)
		left_foot_curgoal_pos = (left_foot_endgoal_pos * normalized_time) + ((1 - normalized_time) * left_foot_prevgoal_pos)
		right_foot_curgoal_pos = (right_foot_endgoal_pos * normalized_time) + ((1 - normalized_time) * right_foot_prevgoal_pos)
		
		
		if state == LEFT_STEP:
			left_foot_curgoal_pos.y += sin(normalized_time * PI) * 0.1
			animate_arms(base_normal_time / 2)
			hip_offset.x = -sin(base_normal_time * PI) * 0.01
		elif state == RIGHT_STEP:
			right_foot_curgoal_pos.y += sin(normalized_time * PI) * 0.1
			animate_arms((base_normal_time / 2) + 0.5)
			hip_offset.x = sin(base_normal_time * PI) * 0.01
		
		hip_offset.y = sin(base_normal_time * PI) * 0.02
		
		if step_time >= step_end_time:
			in_step = false
			
			if state == RIGHT_STEP:
				state = LEFT_STEP
			else:
				state = RIGHT_STEP
			
			# Set prevgoal
			update_prev_goals()

func overrotate_check(foot_check = null):
	
	## RIGHT FOOT
	var right_foot_angle = right_foot_direction.signed_angle_to(self.transform.basis.z, -self.transform.basis.y)
	if foot_check != LEFT_STEP and (right_foot_angle > PI/2 or right_foot_angle < -PI/4): ## NOTE: Ankles can turn more outwards than inwards
		print("FIXING RIGHT OVERROTATED")
		step_time = 0.0
		state = RIGHT_STEP
		right_foot_endgoal_pos = (transform.basis.x * stance_width) + self.position
		right_foot_endgoal_pos += velocity.normalized() * step_length
		right_foot_endgoal_pos.y = get_floor_height_at(right_foot_endgoal_pos)
		step_end_time = get_step_time(right_foot_curgoal_pos, right_foot_endgoal_pos)
		right_foot_direction = transform.basis.z
		in_step = true
		return
	
	## LEFT FOOT
	var left_foot_angle = left_foot_direction.signed_angle_to(self.transform.basis.z, -self.transform.basis.y)
	if foot_check != RIGHT_STEP and (left_foot_angle > PI/4 or left_foot_angle < -PI/2): ## NOTE: Ankles can turn more outwards than inwards
		print("FIXING LEFT OVERROTATED")
		step_time = 0.0
		state = LEFT_STEP
		left_foot_endgoal_pos = (-transform.basis.x * stance_width) + self.position
		left_foot_endgoal_pos += velocity.normalized() * step_length
		left_foot_endgoal_pos.y = get_floor_height_at(left_foot_endgoal_pos)
		step_end_time = get_step_time(left_foot_curgoal_pos, left_foot_endgoal_pos)
		left_foot_direction = transform.basis.z
		in_step = true

func overextend_check(foot_check = null):
	## Checks if either leg is over-extended, if so, bring it to a neutral position
	
	if right_leg.over_extended and foot_check != LEFT_STEP:
		print("FIXING RIGHT OVEREXTENDED")
		step_time = 0.0
		state = RIGHT_STEP
		right_foot_endgoal_pos = (transform.basis.x * stance_width) + self.position
		right_foot_endgoal_pos += velocity.normalized() * step_length
		right_foot_endgoal_pos += velocity.normalized() * step_length
		right_foot_endgoal_pos.y = get_floor_height_at(right_foot_endgoal_pos)
		step_end_time = get_step_time(right_foot_curgoal_pos, right_foot_endgoal_pos)
		right_foot_direction = transform.basis.z
		in_step = true
	
	if left_leg.over_extended and foot_check != RIGHT_STEP:
		print("FIXING LEFT OVEREXTENDED")
		step_time = 0.0
		state = LEFT_STEP
		left_foot_endgoal_pos = (-transform.basis.x * stance_width) + self.position
		left_foot_endgoal_pos += velocity.normalized() * step_length
		left_foot_endgoal_pos.y = get_floor_height_at(left_foot_endgoal_pos)
		step_end_time = get_step_time(left_foot_curgoal_pos, left_foot_endgoal_pos)
		left_foot_direction = transform.basis.z
		in_step = true
	
	return in_step

func restrict_right_foot_pos(in_pos, depth = 0):
	## Returns a right foot position that is clamped to ensure that feet positions are reachable
	
	if depth >= MAX_SEARCH_DEPTH:
		return in_pos
	
	if (in_pos - self.position + right_leg.position).length() > right_leg.total_link_length:
		in_pos = (in_pos - self.position) * SEARCH_AMOUNT
		in_pos = in_pos + self.position
		in_pos.y = get_floor_height_at(in_pos)
		return restrict_right_foot_pos(in_pos, depth + 1)
	else:
		return in_pos

func restrict_left_foot_pos(in_pos, depth = 0):
	## Returns a right foot position that is clamped to ensure that feet positions are reachable
	if depth >= MAX_SEARCH_DEPTH:
		return in_pos
	
	if (in_pos - self.position + left_leg.position).length() > left_leg.total_link_length:
		in_pos = (in_pos - self.position) * SEARCH_AMOUNT
		in_pos = in_pos + self.position
		in_pos.y = get_floor_height_at(in_pos)
		return restrict_right_foot_pos(in_pos, depth + 1)
	else:
		return in_pos

func balance_check(radius = 0.1, center_of_mass = Vector3(0,0,0), force_foot = dominant_foot):
	## Check using 2D projections wether or not our current foot positions support our center of mass
	## Center of mass
	
	var left_foot_proj = left_foot_curgoal_pos
	left_foot_proj.y = 0
	var right_foot_proj = right_foot_curgoal_pos
	right_foot_proj.y = 0
	var com_proj = center_of_mass
	com_proj.y = 0
	
	var ray = left_foot_proj - right_foot_proj # Direction does not matter
	var circle_ray = right_foot_proj - com_proj
	
	# Solve discrimiant of colission function
	var a = ray.dot(ray);
	var b = 2 * circle_ray.dot(ray);
	var c = circle_ray.dot(circle_ray) - radius * radius;
	
	if ((b * b) - (4 * a * c)) >= 0:
		# BALANCED
		return true # Is balanced
		
	else:
		# OFF BALANCE
		# FIX THAT!
		force_balance(force_foot, center_of_mass)
		
		return false # Was not balanced

func force_balance(force_foot = dominant_foot, com = Vector3(0,0,0)):
	## Take a step in a way that gives us a balanced stance
	
	# Take a step reflected over the 
	
	# We generate this step by taking the position of the other foot and mirroring it over the COM
	if force_foot == RIGHT_STEP:
		print("FIXING RIGHT UNBALANCED")
		step_time = 0.0
	
		var new_end_pos = com - left_foot_curgoal_pos
		right_foot_endgoal_pos = new_end_pos + self.position
		#right_foot_endgoal_pos += velocity.normalized() * step_length
		right_foot_endgoal_pos.y = get_floor_height_at(right_foot_endgoal_pos)
		step_end_time = get_step_time(right_foot_curgoal_pos, right_foot_endgoal_pos)
		right_foot_direction = transform.basis.z
		
	elif force_foot == LEFT_STEP:
		print("FIXING LEFT UNBALANCED")
		step_time = 0.0
	
		var new_end_pos = com - right_foot_curgoal_pos
		left_foot_endgoal_pos = new_end_pos + self.position
		#left_foot_endgoal_pos += velocity.normalized() * step_length
		left_foot_endgoal_pos.y = get_floor_height_at(left_foot_endgoal_pos)
		step_end_time = get_step_time(left_foot_curgoal_pos, left_foot_endgoal_pos)
		left_foot_direction = transform.basis.z
	
	in_step = true

func animate_arms(normal_time : float):
	# Takes in a value between 0 and 1 and uses it to animate arms through a fixed loop
	# 0 -> 0.5 means left arm forwards
	# 0.5 -> 1 means right arm forwards
	
	normal_time *= PI * 2
	
	$TorsoBottom/TorsoTop/RightArm.goal_position = Vector3(0.8, -0.45, sin(normal_time) * 0.5)
	$TorsoBottom/TorsoTop/LeftArm.goal_position = Vector3(-0.8, -0.45, sin(normal_time) * -0.5)
	

func basic_stepping_check():
	# A basic stepping check that can only handle forwards movement
	
	## CHECK THAT GIVEN LEG IS BEHIND US BY A CERTAIN AMOUNT
		if state == RIGHT_STEP and (left_foot_endgoal_pos - position).dot(self.transform.basis.z) < BACK_THRESHOLD:
			pass
		elif state == LEFT_STEP and (right_foot_endgoal_pos - position).dot(self.transform.basis.z) < BACK_THRESHOLD:
			pass
		else:
			return
		
		# NEW END POS
		if state == RIGHT_STEP:
			#step_right_forward()
			pass
		else:
			#step_left_forward()
			pass
		
		in_step = true

func _physics_process(delta):
	## Basic walk animation
	
	velocity = self.position - last_pos
	last_pos = self.position
	
	total_time += delta
	
	if is_on_path:
		if wait_over:
			progress += delta * PATH_SPEED
		else:
			put_feet_in_start_pos()
	
	if in_step == false and active_stepping and wait_over:
		var other_state = RIGHT_STEP
		if state == RIGHT_STEP:
			other_state = LEFT_STEP
		
		# First, check for over-extending in the next foot we need to step
		overextend_check(state)
		if in_step == false:
			pass
			overextend_check(other_state)
		
		# Then, check for over-rotation
		if in_step == false:
			overrotate_check(state)
			if in_step == false:
				overrotate_check(other_state)
		
		# Finally, check for balance
		if in_step == false:
			balance_check(BALANCE_THRESHOLD, self.position + (velocity * VELOCITY_CORRECTION), state)
		
	elif in_step and wait_over:
		# STEPPING
		step_interp(delta)
	
	set_hip_pos()
	set_left_leg_goal_position_global(left_foot_curgoal_pos)
	set_right_leg_goal_position_global(right_foot_curgoal_pos)

# We need to wait before moving so that FABRIK can get into a good inital position after we move and rotate our rig
func _on_stabilization_wait_timeout():
	wait_over = true
