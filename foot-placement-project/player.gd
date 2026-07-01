extends CharacterBody3D


@onready var AniTree : AnimationTree = $AnimationTree

var walk_blend : float = 0;
var jump_blend : float = 0;
var sprint_blend : float = 0;
var crouch_blend : float = 0;

func update_tree() -> void:
	AniTree["parameters/walk/blend_amount"] = walk_blend
	AniTree["parameters/jump 3/blend_amount"] = jump_blend
	AniTree["parameters/sprint 3/blend_amount"] = sprint_blend
	AniTree["parameters/crouch idle/blend_amount"] = crouch_blend
	
	
