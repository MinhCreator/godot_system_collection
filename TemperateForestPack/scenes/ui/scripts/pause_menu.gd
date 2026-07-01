extends Control


const RESOLUTION_SCALES = [0.3333, 0.6666, 1.0, 1.3333, 2.0]
const FPS_OPTIONS = [30, 60, 120, 0]


func _on_exit_game_pressed() -> void :
    get_tree().quit()


func _on_window_option_button_item_selected(index: int) -> void :
    match index:
        0:
            DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
        1:
            DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _on_v_sync_check_button_toggled(toggled_on: bool) -> void :
    if toggled_on:
        DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
    else:
        DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _on_shadow_quality_button_item_selected(index: int) -> void :
    RenderingServer.directional_soft_shadow_filter_set_quality(index as RenderingServer.ShadowQuality)
    RenderingServer.positional_soft_shadow_filter_set_quality(index as RenderingServer.ShadowQuality)


func _on_anti_aliasing_button_item_selected(index: int) -> void :
    RenderingServer.viewport_set_msaa_3d(get_tree().root.get_viewport_rid(), index as RenderingServer.ViewportMSAA)


func _on_taa_check_button_toggled(toggled_on: bool) -> void :
    RenderingServer.viewport_set_use_taa(get_tree().root.get_viewport_rid(), toggled_on)


func _on_res_option_button_item_selected(index: int) -> void :
    get_tree().root.scaling_3d_scale = RESOLUTION_SCALES[index]


func _on_fps_option_button_item_selected(index: int) -> void :
    Engine.max_fps = FPS_OPTIONS[index]


func _on_switch_scene_button_pressed() -> void :
    var current = get_tree().current_scene.name
    if current == "TestWorld":
        SceneManager.go_to("demo")
    else:
        SceneManager.go_to("test_world")
