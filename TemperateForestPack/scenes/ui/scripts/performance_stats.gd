extends Label

@export var performance_label: Label

var fps: String
var frametime: String
var draw_calls: String
var memory: String
var vram: String


func _process(_delta: float) -> void :
    text = get_stats()


func get_stats() -> String:
    fps = "FPS: " + str(int(Performance.get_monitor(Performance.TIME_FPS)))
    frametime = "Frame Time: " + str(snapped(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.01)) + " ms"
    draw_calls = "Draw Calls: " + str(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
    memory = "RAM: " + str(snapped(Performance.get_monitor(Performance.MEMORY_STATIC) * 1e-06, 0.01)) + " MB"
    vram = "VRAM: " + str(snapped(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) * 1e-06, 0.01)) + " MB"

    return fps + "\n" + frametime + "\n" + draw_calls + "\n" + memory + "\n" + vram
