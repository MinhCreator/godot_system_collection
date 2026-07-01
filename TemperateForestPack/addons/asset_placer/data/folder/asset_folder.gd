class_name AssetFolder
extends RefCounted

var path: String
var include_subfolders: bool
var rules: Array[AssetPlacerFolderRule] = []


func _init(folder_path: String = "", include_subs: bool = false):
    self.path = folder_path
    self.include_subfolders = include_subs



func get_rules() -> Array[AssetPlacerFolderRule]:
    return rules



func add_rule(rule: AssetPlacerFolderRule):
    rules.append(rule)



func remove_rule(rule: AssetPlacerFolderRule):
    rules.erase(rule)



func remove_rule_at(index: int):
    if index >= 0 and index < rules.size():
        rules.remove_at(index)



func get_rule_count() -> int:
    return rules.size()
