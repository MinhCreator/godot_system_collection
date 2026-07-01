extends Node3D

@onready var camera_pivot: SpringArm3D = $CameraPivot

@export var mouse_sensitivity: float = 0.005
@export var zoom_min_length: float = 2.0
@export var zoom_max_length: float = 5.0

var zoom_speed: float = 0.5
var zoom_tween_duration: float = 0.2

var zoom_tween: Tween

@export var right_joystick_sensitivity: float = 2.0
var right_joystick: Vector2


func zoom_camera(direction: float) -> void :
    var target_length: float = clamp(
        camera_pivot.spring_length + direction * zoom_speed, 
        zoom_min_length, 
        zoom_max_length
    )

    if zoom_tween:
        zoom_tween.kill()

    zoom_tween = create_tween()
    zoom_tween.set_ease(Tween.EASE_OUT)
    zoom_tween.set_trans(Tween.TRANS_CUBIC)
    zoom_tween.tween_property(camera_pivot, "spring_length", target_length, zoom_tween_duration)


func rotate_camera_mouse(event: InputEventMouseMotion) -> void :
    rotate_y( - event.relative.x * mouse_sensitivity)
    camera_pivot.rotate_x( - event.relative.y * mouse_sensitivity)
    camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, - PI / 4, PI / 4)


func rotate_camera_joystick(delta: float) -> void :
        rotate_y( - right_joystick.x * right_joystick_sensitivity * delta)
        camera_pivot.rotate_x( - right_joystick.y * right_joystick_sensitivity * delta)
        camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, - PI / 4, PI / 4)


func _input(event: InputEvent) -> void :
    if event is InputEventMouseMotion:
        if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
            rotate_camera_mouse(event)

    Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")

    if event is InputEventMouseButton:
        if event.pressed:
            if event.button_index == MOUSE_BUTTON_WHEEL_UP:
                zoom_camera(-1.0)
            elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
                zoom_camera(1.0)


func _process(delta: float) -> void :
    right_joystick = Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")

    if right_joystick.length() > 0.0:
        rotate_camera_joystick(delta)

    if Input.is_action_pressed("camera_zoom_in"):
        zoom_camera(-1.0)
    if Input.is_action_pressed("camera_zoom_out"):
        zoom_camera(1.0)
