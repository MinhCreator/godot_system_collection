extends Node3D

@export var rig_start_pos = Vector3(1, 0.0, 1)
@export var endgoal_start_pos = Vector3(25, 0.0, 25)
@export var height_above_ground = 1.25
@export var found_radius = 2.0

var active = false

var target_pos = Vector3(0,0,0)
var intermediate_target_pos = Vector3(0,0,0)
var distance_map = []
var vector_map = []
var map_made = false

const SEARCH_DIRECTIONS = [
	Vector2(-1, 1),  Vector2(0, 1),  Vector2(1, 1),
	Vector2(-1, 0), 				 Vector2(1, 0),
	Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1)
]

# Called when the node enters the scene tree for the first time.
func _ready():
	$HumanoidRig.position = Vector3(rig_start_pos.x, $HeightmapFloor.heightmap_sample(rig_start_pos), rig_start_pos.z)
	$HumanoidRig.position.y += height_above_ground
	
	$HumanoidRig.put_feet_in_start_pos($HeightmapFloor.heightmap_sample(rig_start_pos))
	
	endgoal_start_pos.y = $HeightmapFloor.heightmap_sample(endgoal_start_pos)
	generate_dijkstra_map_for_pos(endgoal_start_pos)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	
	if active:
		
		# If we have reached out goal, stop
		if (endgoal_start_pos - $HumanoidRig.position).length() < found_radius:
			return
		
		intermediate_target_pos = target_pos
		
		var map_pos = pos_to_cell($HumanoidRig.position)
		if map_made:
			intermediate_target_pos = $HumanoidRig.position + vector_map[map_pos.x][map_pos.y]
		
		## Steer towards end point using projection
		var turn_dir = (intermediate_target_pos - $HumanoidRig.position).dot($HumanoidRig.transform.basis.x)
		if turn_dir > 0.01:
			$HumanoidRig.rotation.y += 1.0 * delta
		elif turn_dir < 0.01:
			$HumanoidRig.rotation.y -= 1.0 * delta
		
		# Move!
		$HumanoidRig.position += delta * $HumanoidRig.PATH_SPEED * $HumanoidRig.transform.basis.z
		$HumanoidRig.position.y = $HeightmapFloor.heightmap_sample($HumanoidRig.position) + height_above_ground
	
	if Input.is_action_just_pressed("toggle_sim"):
		active = !active

func pos_to_cell(pos) -> Vector2:
	# Returns the map cell associated with a given a world position
	# If position is outsidce of map, return Vector2(-1, -1)
	var map_cell = Vector2( int(pos.x / $HeightmapFloor.cell_size), int(pos.z / $HeightmapFloor.cell_size) )
	if map_cell.x < 0 or map_cell.y < 0 or map_cell.x > $HeightmapFloor.cell_amount.x or map_cell.y > $HeightmapFloor.cell_amount.y:
		return Vector2(-1, -1)
	else:
		return map_cell

func generate_dijkstra_map_for_pos(pos):
	
	target_pos = pos
	target_pos.y = $HeightmapFloor.heightmap_sample(pos)
	$EndgoalMarker.position = target_pos + Vector3(0, 5, 0)
	
	distance_map = []
	vector_map = []
	for x in range($HeightmapFloor.cell_amount.x + 1):
		distance_map.append([])
		vector_map.append([])
		for y in range($HeightmapFloor.cell_amount.y + 1):
			vector_map[x].append(Vector3(0,0,0))
			distance_map[x].append(10000)
	
	var frontier = [] ## List of all cells to explore
	var start_pos = Vector2(pos_to_cell(Vector3(endgoal_start_pos.x, 0, endgoal_start_pos.z)))
	frontier.push_back(start_pos) # Add inital position
	distance_map[start_pos.x][start_pos.y] = 0
	
	var this_pos : Vector2 = Vector2(0,0)
	var offset_pos : Vector2 = Vector2(0,0) 
	var max_dist = 0.0
	
	while frontier.is_empty() == false:
		this_pos = frontier.pop_front()
		# Change own distance in the map
		for offset in SEARCH_DIRECTIONS:
			offset_pos = offset + this_pos
			if offset_pos.x < 0 or offset_pos.y < 0:
				continue
			if offset_pos.x >= $HeightmapFloor.cell_amount.x or offset_pos.y >= $HeightmapFloor.cell_amount.y:
				continue
			if $HeightmapFloor.pit_map[offset_pos.x][offset_pos.y]:
				continue
			if distance_map[this_pos.x][this_pos.y] + 1 < distance_map[offset_pos.x][offset_pos.y]:
				frontier.push_back(Vector2(offset_pos)) # Add new pos and set its distance
				distance_map[offset_pos.x][offset_pos.y] = distance_map[this_pos.x][this_pos.y] + 1
				var normal_dir = (this_pos - offset_pos).normalized()
				vector_map[offset_pos.x][offset_pos.y].x = normal_dir.x
				vector_map[offset_pos.x][offset_pos.y].z = normal_dir.y
				
				if max_dist < distance_map[offset_pos.x][offset_pos.y]:
					max_dist = distance_map[offset_pos.x][offset_pos.y]
	
	$HeightmapFloor.dist_map = self.distance_map
	$HeightmapFloor.max_dist = float(max_dist)
	$HeightmapFloor.dist_map_colour = true
	$HeightmapFloor.generate_terrain()
	# Yeah re-generating the therrain PROBABLY isn't the most efficent thing to do but :)
	
	map_made = true
