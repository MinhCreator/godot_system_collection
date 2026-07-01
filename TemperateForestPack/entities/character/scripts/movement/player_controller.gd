class_name Player extends CharacterBody3D

const ANGULAR_VELOCITY: float = 24.0
var speed: float = 7.0
var jump_velocity: float = 5.0

var input_dir: Vector2 = Vector2.ZERO
var direction: Vector3 = Vector3.ZERO

@onready var visuals: Node3D = $Visuals
@onready var camera_controller: Node3D = $CameraController

@export var animation_tree: AnimationTree


func _physics_process(delta: float) -> void :
    if not is_on_floor():
        velocity += get_gravity() * delta

    input_dir = Input.get_vector("left", "right", "up", "down")

    move_and_slide()


func face_movement_direction(delta: float) -> void :
    visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(direction.x, direction.z) - rotation.y, ANGULAR_VELOCITY * delta)


func face_camera_direction(delta: float) -> void :
    var camera_forward: Vector3 = - camera_controller.global_transform.basis.z
    camera_forward.y = 0
    camera_forward = camera_forward.normalized()

    if camera_forward.length() > 0.01:
        visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(camera_forward.x, camera_forward.z) - rotation.y, ANGULAR_VELOCITY * delta)


func apply_velocity(speed_multiplier: float) -> void :
    velocity.x = direction.x * speed * speed_multiplier
    velocity.z = direction.z * speed * speed_multiplier


func apply_deceleration() -> void :
    velocity.x = move_toward(velocity.x, 0, speed)
    velocity.z = move_toward(velocity.z, 0, speed)


func handle_movement(delta: float) -> void :
    direction = (camera_controller.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

    if direction:
        apply_velocity(1.0)

        face_movement_direction(delta)

    else:
        apply_deceleration()


func jump() -> void :
    velocity.y = jump_velocity
