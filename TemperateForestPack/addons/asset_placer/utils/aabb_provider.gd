class_name AABBProvider
extends RefCounted


static func provide_aabb(node: Node3D) -> AABB:
    return get_node_aabb(node, false)



static func get_node_aabb(node: Node, exclude_top_level_transform: bool = true) -> AABB:
    var bounds: AABB = AABB()


    if node.is_queued_for_deletion():
        return bounds


    if node is VisualInstance3D:
        bounds = node.get_aabb()


    for child in node.get_children():
        var child_bounds: AABB = get_node_aabb(child, false)
        if bounds.size == Vector3.ZERO:
            bounds = child_bounds
        else:
            bounds = bounds.merge(child_bounds)

    if !exclude_top_level_transform:
        bounds = node.transform * bounds

    return bounds
