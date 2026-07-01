extends Node3D

## A single chain FABRIK implementation
## Uses given points as joints, links are defined by distance between joints

enum {NONE, HIP, KNEE} # Joint Types

@export_category("FABRIK")
@export var exp_joint_positions : PackedVector3Array ## The position of each joint
@export var exp_joint_types : PackedStringArray
@export var joint_rot_max : PackedVector3Array ## The maximum rotation between this joint and other joints
@export var tolerance = 0.01 ## Distance until we consider the goal point "found"
@export var hide_endgoal = false
var joint_types = [] ## NOTE: We have a different internal joint type array we use

var joint_positions : PackedVector3Array = []

const SAFTEY_CONSTANT = 0.01 ## COntrols the amount of extra offset applied to rotational constraints to reduce chances of being stuck in unstable positoins

const POINT_SIZE = 0.01
const FORWARD_DIRECTION = Vector3(0,0,-1)

var joint_directions = [] ## A list holding the forward direction (-Z) of all joints ( the vector that is "forwards" for them)
var joint_basies = [] ## A list holding the basis of all joints (List is updated on forward pass)

var link_lengths = []
var total_link_length = 0.0

var line_renderer = null
var render_material = null
var point_meshes = [] # Length of link between 1 and i + 1

var goal_position : Vector3 # The goal position of our system IN WORLD COORDINATES
var goal_pos_mesh : MeshInstance3D

var total_time = 0.0 # USED FOR TESTING
var print = false

# True when the goal we have been given makes us over-extended, false otherwise
var over_extended = false

func _ready():
	
	joint_types = []
	joint_positions = exp_joint_positions.duplicate()
	
	# Make list of link lengths and joint rotations
	joint_directions.append(self.transform.basis.get_rotation_quaternion() * FORWARD_DIRECTION)
	joint_basies.append(Basis.IDENTITY)
	for i in range(0, len(joint_positions) - 1):
		link_lengths.append((joint_positions[i + 1] - joint_positions[i]).length())
		total_link_length += link_lengths[i]
		joint_directions.append((joint_positions[i + 1] - joint_positions[i]).normalized())
		joint_basies.append(Basis.IDENTITY)
	
	for i in range(0, len(joint_positions)):
		if len(exp_joint_types) <= i:
			joint_types.append(NONE)
		elif exp_joint_types[i].to_lower() == "knee":
			joint_types.append(KNEE)
		elif exp_joint_types[i].to_lower() == "hip":
			joint_types.append(HIP)
		else:
			joint_types.append(NONE)
	
	while len(joint_rot_max) < len(joint_positions):
			joint_rot_max.append(Vector3(0,0,0))
	
	# Generate the line mesh for our chain
	line_renderer = $LineRenderer
	var line_mesh = ImmediateMesh.new()
	render_material = ORMMaterial3D.new()
	
	line_renderer.mesh = line_mesh
	line_renderer.cast_shadow = true
	
	line_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, render_material)
	for point in joint_positions:
		line_mesh.surface_add_vertex(point)
	line_mesh.surface_end()
	
	render_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	render_material.albedo_color = Color.WHITE
	
	# Generate point meshes for our chain
	var point_mesh = null
	
	var point_material = ORMMaterial3D.new()
	point_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	point_material.albedo_color = Color.GREEN
	
	for i in range(0, len(joint_positions)):
		point_meshes.append(MeshInstance3D.new())
		point_meshes[i].mesh = SphereMesh.new()
		point_meshes[i].mesh.material = point_material
		
		point_meshes[i].cast_shadow = 0
		point_meshes[i].position = joint_positions[i]
		point_meshes[i].mesh.radius = POINT_SIZE
		point_meshes[i].mesh.height = POINT_SIZE * 2
		point_meshes[i].set_as_top_level(false)
		self.add_child(point_meshes[i])
	
	# Generate point mesh for our goal point
	goal_position = joint_positions[-1] + self.position
	
	goal_pos_mesh = MeshInstance3D.new()
	goal_pos_mesh.mesh = SphereMesh.new()
	goal_pos_mesh.mesh.material = ORMMaterial3D.new()
	goal_pos_mesh.mesh.material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	goal_pos_mesh.mesh.material.albedo_color = Color.BLUE
	
	goal_pos_mesh.cast_shadow = 0
	goal_pos_mesh.position = goal_position
	goal_pos_mesh.mesh.radius = POINT_SIZE * 2
	goal_pos_mesh.mesh.height = POINT_SIZE * 3
	goal_pos_mesh.set_as_top_level(false)
	self.add_child(goal_pos_mesh)
	goal_pos_mesh.visible = !hide_endgoal

func render_goal():
	# Goal point (drawn in world coordinates)
	goal_pos_mesh.position = goal_position - position
	

func render_chain():
	
	var parent_pos = get_parent().position
	
	## POINTS
	# Simply move the points to their respective locations
	var adjust_pos = Vector3(0,0,0)
	for i in range(0, len(joint_positions)):
		point_meshes[i].position = joint_positions[i]
	
	## LINE
	# Clear line mesh
	line_renderer.mesh.clear_surfaces()
	# Get global transform
	# Remake it
	line_renderer.mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, render_material)
	for i in range(0, len(joint_positions)):
		line_renderer.mesh.surface_add_vertex(joint_positions[i] + (joint_basies[i].y * 0.0))
	line_renderer.mesh.surface_end()

func face_basis_towards(start_basis : Basis, z_neg : Vector3):
	## Takes a given basis and returns rotated version where it's Z- = the given Z-
	z_neg = z_neg.normalized()
	
	# Make sure we DO NOT LET X FLIP DURING THIS OPERATION
	# If it has: flip the Y of the basis
	var new_basis = start_basis.looking_at(z_neg, start_basis.y, false)
	if new_basis.x.x > 0:
		new_basis.x = Vector3(0,0,0) - new_basis.x
		new_basis.y = Vector3(0,0,0) - new_basis.y
	
	return new_basis

func restrain_joint_rotation_forwards(joint_index, next_index, link_length, type_of_joint = NONE):
	# Joint DOF restraints for forward pass (the first one)
	var dist_ratio : float
	var max_rot_vector 
	var max_rot_proj
	
	if type_of_joint == NONE:
		return
	elif type_of_joint == KNEE:
		## Basic for now, just ensure next joint is not above knee
		var pen_amount = (joint_positions[next_index] - joint_positions[joint_index]).dot(joint_basies[joint_index].y)
		if pen_amount > 0.05: # Make it slightly lenient to avoid untatural jittering
			# More stable version (uses midpoint)
			var new_knee_dir = (joint_positions[joint_index - 1] - joint_positions[next_index])
			new_knee_dir = (new_knee_dir - (joint_basies[joint_index - 1].z * SAFTEY_CONSTANT)).normalized()
			joint_positions[joint_index] = joint_positions[next_index] - (new_knee_dir * link_length)
	elif type_of_joint == HIP:
		return # WE DONT NEED THIS AS THE HIP IS ALWAYS ANCHORED

func restrain_joint_rotation_backwards(joint_index, next_index, link_length, type_of_joint = NONE):
	# Takes in a start and end point, as well as a set of max and min angles theta for
	var dist_ratio : float
	var max_rot_vector 
	var max_rot_proj
	
	if type_of_joint == NONE:
		return
	elif type_of_joint == KNEE:
		## Basic for now, just ensure next joint is not above knee
		var pen_amount = (joint_positions[next_index] - joint_positions[joint_index]).dot(joint_basies[joint_index].y)
		if pen_amount > 0.05:
			# Joint is above knee, fix that
			#var proj_pos = joint_positions[next_index] - (joint_positions[next_index].dot(joint_basies[joint_index].y) * joint_basies[joint_index].y)
			#joint_positions[next_index] = (proj_pos - joint_positions[joint_index]).normalized() * link_length
			#joint_positions[next_index] = joint_positions[joint_index] - (joint_basies[joint_index].z * link_length)
			#var new_end_pos = (joint_positions[joint_index - 1] - joint_positions[next_index]).normalized()
			#joint_positions[next_index] = joint_positions[joint_index] + (new_end_pos * link_length)
			
			## PLANAR PROJECTION VERSION
			#  p' = p - (n ⋅ p - n ⋅ o) × n
			var point_on_plane = joint_positions[next_index] - (joint_basies[joint_index].y.dot(joint_positions[next_index]) - joint_basies[joint_index].y.dot(joint_positions[joint_index])) * (joint_basies[joint_index].y)
			point_on_plane -= joint_basies[joint_index].y * SAFTEY_CONSTANT ## OFFSET FURTHER FORWARDS TO ENSURE WE DONT JUST FALL BACK INTO AN UNSTABLE POSITION
			joint_positions[next_index] = joint_positions[joint_index] + (point_on_plane.normalized() * link_length)
			#print((joint_positions[next_index] - joint_positions[joint_index]).dot(joint_basies[joint_index].y))
	elif type_of_joint == HIP:
		# Test to see if our knee is going too far sideways
		var pen_amount = (joint_positions[next_index].normalized() - joint_positions[joint_index]).dot(joint_basies[joint_index].x)
		var HIP_LENIANCY = 0.5 # MAKE THIS A PER-JOINT ATTRIBUTE LATER
		
		## DOES NOT WORK
		#if pen_amount > HIP_LENIANCY:
			#print(["TOO +", pen_amount])
			#var offset_plane_pos = joint_positions[joint_index] + (joint_basies[joint_index].x * (HIP_LENIANCY / 2))
			#var point_on_plane = joint_positions[next_index] - (joint_basies[joint_index].x.dot(joint_positions[next_index]) - joint_basies[joint_index].x.dot(offset_plane_pos)) * (joint_basies[joint_index].x)
			#point_on_plane -= (joint_basies[joint_index - 1].x * SAFTEY_CONSTANT).normalized()
			#joint_positions[next_index] = joint_positions[joint_index] + (point_on_plane.normalized() * link_length)

func FABRIK_solver(target_pos, tolerance_mult = 1.0) -> bool:
	## Uses FABRIK to move the endpoint of our chain to the given position
	
	var distance_to_target = (joint_positions[-1] - target_pos).length()
	
	if distance_to_target <= (tolerance * tolerance_mult): # Case 1: We are close enough to the target
		return true # Do nothing, we are in a good spot
	elif distance_to_target > total_link_length: # Case 2: Taget out of reach
		# Call with in-reach version of end-goal
		#return FABRIK_solver(target_pos.normalized() * (total_link_length - 0.1))
		for i in range(0, len(joint_positions) - 1):
			var tar_dist_i = (target_pos - joint_positions[i]).length()
			var dist_ratio = link_lengths[i] / tar_dist_i
			joint_positions[i + 1] = ((1 - dist_ratio) *  joint_positions[i]) + (dist_ratio * target_pos)
		return true
	else:
		# Case 3: Anything else
		# We have to do actual IK now! YAY!
		# Part 1 : FORWARDS!
		joint_positions[-1] = target_pos # End pos
		var dist = 0.0
		var dist_ratio = 0.0
		for i in range(len(joint_positions) - 2, 0, -1):
			dist = (joint_positions[i + 1] - joint_positions[i]).length()
			dist_ratio = link_lengths[i] / dist
			joint_positions[i] =(1-dist_ratio) * joint_positions[i+1] + (dist_ratio * joint_positions[i])
			restrain_joint_rotation_forwards(i, i + 1, link_lengths[i], joint_types[i])
		
		# Part 2 : BACKWARDS!
		joint_positions[0] = Vector3(0,0,0) # End pos
		joint_directions[0] = self.transform.basis.get_rotation_quaternion() * FORWARD_DIRECTION
		dist = 0.0
		dist_ratio = 0.0
		for i in range(0, len(joint_positions) - 1):
			dist = (joint_positions[i + 1] - joint_positions[i]).length()
			dist_ratio = link_lengths[i] / dist
			joint_positions[i + 1] = (1-dist_ratio) * joint_positions[i] + (dist_ratio * joint_positions[i+1])
			restrain_joint_rotation_backwards(i, i + 1, link_lengths[i], joint_types[i])
			joint_directions[i+1] = (joint_positions[i+1] - joint_positions[i]).normalized()
			joint_basies[i+1] = face_basis_towards(joint_basies[i], joint_directions[i+1])
		return false

func set_root_pos(pos: Vector3):
	self.position = pos - get_parent().position

func _process(delta):
	
	total_time += delta
	
	over_extended = (joint_positions[0] - (goal_position - self.position)).length() > total_link_length
	
	var is_solved = false
	var antilock = 0
	
	for tolarance_mult in range(0, 5):
		is_solved = FABRIK_solver(goal_position - self.position, tolarance_mult)
		if is_solved:
			break
	
	render_chain()
	if not hide_endgoal:
		render_goal()

func get_joint_position(i : int):
	return joint_positions[i]

func get_joint_direction(i : int):
	return joint_directions[i]

func _on_print_timer_timeout():
	# Used for debug purposes
	#print(get_parent().transform.basis)
	print = true
