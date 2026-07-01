extends Node


const SCENES = {
    "test_world": preload("uid://doialt2b61qp3"), 
    "demo": preload("uid://cwpmgsfsdn4kd"), 
}


func go_to(scene_name: String):
    if not SCENES.has(scene_name):
        push_error("Scene not found: " + scene_name)
        return
    get_tree().change_scene_to_packed(SCENES[scene_name])
