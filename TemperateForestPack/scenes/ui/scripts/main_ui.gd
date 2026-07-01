extends Control


@onready var pause_menu: Control = $PauseMenu
@onready var info_labels: VBoxContainer = $InfoLabels


func _ready() -> void :
    Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
    pause_menu.visible = false


func _input(event: InputEvent) -> void :
    if event.is_action_pressed("pause"):
        if pause_menu.visible:
            pause_menu.visible = false
            Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
        else:
            pause_menu.visible = true
            Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

    if event.is_action_pressed("hide"):
        info_labels.visible = not info_labels.visible
