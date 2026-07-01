extends MeshInstance3D

@export var cell_amount = Vector2(100,100)
@export var cell_size = 0.5
@export var resolution = 1.0
@export var height_mult = 2
@export var pit_threshold = -0.1

const NORMAL_CHECK_OFFSET = 0.05

var pit_map = []
var mesh_array = []

var verts = PackedVector3Array()
var uvs = PackedVector2Array()
var normals = PackedVector3Array()
var indecies = PackedInt32Array()
var colours = PackedColorArray()

var noise_sampler : FastNoiseLite = null

var dist_map = []
var max_dist : float = 0.0
var dist_map_colour = false

# Called when the node enters the scene tree for the first time.
func _ready():
	noise_sampler = FastNoiseLite.new()
	noise_sampler.noise_type = FastNoiseLite.TYPE_PERLIN
	
	generate_terrain()

func add_vertex_from_sample(x: float, z: float, index : int):
	## Appends a vertex generated from the given sample into the mesh info arrays
	var sample = noise_sampler.get_noise_2d(x * resolution, z * resolution)
	if sample > pit_threshold: # Normal floor
		if dist_map_colour:
			if dist_map[x][z] == max_dist:
				colours.append(Color(1, 0, 0))
			else:
				colours.append(Color(0, dist_map[x][z] / max_dist, 0))
		else:
			colours.append(Color(0, (sample * 0.5) + 0.5, 0))
		verts.append(Vector3(x * cell_size, sample * height_mult, z * cell_size))
	else: # Pit
		colours.append(Color(0, 0, 0))
		verts.append(Vector3(x * cell_size, -10, z * cell_size))
	uvs.append(Vector2(x / cell_amount.x, z / cell_amount.y))
	
	var x_height = noise_sampler.get_noise_2d((x + NORMAL_CHECK_OFFSET) * resolution, z * resolution)
	var z_height = noise_sampler.get_noise_2d(x * resolution, (z + NORMAL_CHECK_OFFSET) * resolution)
	var x_offset_pos = Vector3((x + NORMAL_CHECK_OFFSET) * resolution, x_height, z * resolution)
	var z_offset_pos = Vector3(x * resolution, z_height, (z + NORMAL_CHECK_OFFSET) * resolution)
	normals.append(Vector3(z_offset_pos).cross(x_offset_pos).normalized())
	
	indecies.append(index)

func generate_terrain():
	## GENERATES OUR HEIGHTMAP
	mesh_array = []
	mesh_array.resize(Mesh.ARRAY_MAX)
	
	verts = PackedVector3Array()
	uvs = PackedVector2Array()
	normals = PackedVector3Array()
	indecies = PackedInt32Array()
	colours = PackedColorArray()
	
	
	var sample = 0.0
	var count = 0
	## We have to draw two triangles per quad
	## Repeast this one for each "row" of the mesh
	for row in range(0, cell_amount.x):
		pit_map.append([])
		for column in range(0, cell_amount.y / 1.0):
			var skip_columns = column * 1
			add_vertex_from_sample(row, skip_columns, count)
			add_vertex_from_sample(row + 1, skip_columns, count + 1)
			add_vertex_from_sample(row + 1, skip_columns + 1, count + 2)
			add_vertex_from_sample(row + 1, skip_columns + 1, count + 3)
			add_vertex_from_sample(row, skip_columns + 1, count + 4)
			add_vertex_from_sample(row, skip_columns, count + 5)
			count += 6
			
			pit_map[row].append(noise_sampler.get_noise_2d(row * resolution, skip_columns * resolution) < pit_threshold)
	
	mesh_array[Mesh.ARRAY_VERTEX] = verts
	mesh_array[Mesh.ARRAY_TEX_UV] = uvs
	mesh_array[Mesh.ARRAY_NORMAL] = normals
	mesh_array[Mesh.ARRAY_INDEX] = indecies
	mesh_array[Mesh.ARRAY_COLOR] = colours
	
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_array)

func heightmap_sample(pos : Vector3) -> float:
	# Returns the y-position of the terrain at the given position (y pos is admittedly uneeded)
	
	# Bounds check
	if pos.x < 0 or pos.z < 0:
		return -1000
	if pos.x >= cell_amount.x * cell_size or pos.z >= cell_amount.y * cell_size:
		return -1000
	
	## Return floor height
	var adjusted_pos = pos / cell_size
	
	if pit_map[adjusted_pos.x][adjusted_pos.z]:
		# ITS A PIT!
		return -10
	else:
		# We good
		return noise_sampler.get_noise_2d(adjusted_pos.x * resolution, adjusted_pos.z * resolution) * height_mult
