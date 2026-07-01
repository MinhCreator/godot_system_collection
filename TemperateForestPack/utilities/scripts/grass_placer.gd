@tool
extends Node


@export var terrain: Terrain3D


@export var mesh_id: int = 0


@export_range(0.001, 10.0, 0.001) var density: float = 10.0


@export var area_size: Vector2 = Vector2(256.0, 256.0)


@export var placement_center: Vector3 = Vector3.ZERO


@export var rotation_y_min: float = 0.0

@export var rotation_y_max: float = 360.0


@export_range(0.1, 10.0) var scale_min: float = 0.8

@export_range(0.1, 10.0) var scale_max: float = 1.2


@export_range(0.0, 90.0) var max_slope_degrees: float = 45.0


@export var random_seed: int = 42


@export var place_instances_button: bool = false:
    set(_v):
        place_instances()


@export var clear_instances_button: bool = false:
    set(_v):
        clear_instances()


func place_instances() -> void :
    if not terrain:
        push_error("GrassPlacer: No Terrain3D node assigned.")
        return

    var instancer: Terrain3DInstancer = terrain.instancer
    var data: Terrain3DData = terrain.data

    if not instancer or not data:
        push_error("GrassPlacer: Terrain3D instancer or data not ready.")
        return

    clear_instances()

    var rng: = RandomNumberGenerator.new()
    rng.seed = random_seed

    var total_area: float = area_size.x * area_size.y
    var instance_count: int = int(total_area * density)

    print("GrassPlacer: Placing %d instances..." % instance_count)

    var transforms_by_region: Dictionary = {}
    var colors_by_region: Dictionary = {}

    var region_size: float = float(terrain.region_size)
    var placed: int = 0
    var skipped_no_region: int = 0
    var skipped_slope: int = 0

    for i in range(instance_count):
        var rx: float = placement_center.x + rng.randf_range( - area_size.x * 0.5, area_size.x * 0.5)
        var rz: float = placement_center.z + rng.randf_range( - area_size.y * 0.5, area_size.y * 0.5)
        var world_pos: = Vector3(rx, 0.0, rz)

        if not data.has_regionp(world_pos):
            skipped_no_region += 1
            continue

        var height: float = data.get_height(world_pos)
        if is_nan(height) or is_inf(height):
            skipped_no_region += 1
            continue
        world_pos.y = height

        if max_slope_degrees < 90.0:
            var normal: Vector3 = data.get_normal(world_pos)
            var slope_angle: float = rad_to_deg(acos(normal.dot(Vector3.UP)))
            if slope_angle > max_slope_degrees:
                skipped_slope += 1
                continue

        var rot_y: float = deg_to_rad(rng.randf_range(rotation_y_min, rotation_y_max))
        var scale: float = rng.randf_range(scale_min, scale_max)

        var basis: = Basis.from_euler(Vector3(0.0, rot_y, 0.0)).scaled(Vector3(scale, scale, scale))
        var xform: = Transform3D(basis, world_pos)

        var region_loc: = Vector2i(
            floori(world_pos.x / region_size), 
            floori(world_pos.z / region_size)
        )

        if not transforms_by_region.has(region_loc):
            transforms_by_region[region_loc] = []
            colors_by_region[region_loc] = PackedColorArray()

        transforms_by_region[region_loc].append(xform)
        colors_by_region[region_loc].append(Color.WHITE)
        placed += 1

    var region_locs: Array = transforms_by_region.keys()
    for idx in range(region_locs.size()):
        var loc: Vector2i = region_locs[idx]
        var is_last: bool = (idx == region_locs.size() - 1)
        instancer.append_location(
            loc, 
            mesh_id, 
            transforms_by_region[loc], 
            colors_by_region[loc], 
            is_last
        )

    print("GrassPlacer: Done. Placed=%d | Skipped(no region)=%d | Skipped(slope)=%d"
        %[placed, skipped_no_region, skipped_slope])


func clear_instances() -> void :
    if not terrain or not terrain.instancer:
        return
    terrain.instancer.clear_by_mesh(mesh_id)
    print("GrassPlacer: Cleared all instances for mesh_id=%d." % mesh_id)
