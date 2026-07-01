@tool
class_name AssetPlacerFolderRule
extends RefCounted



func get_type_id() -> String:
    return "base"



func get_rule_name() -> String:
    return "Base Rule"



func get_rule_description() -> String:
    return ""



func to_dict() -> Dictionary:
    return {
        "type": get_type_id(), 
    }



func from_dict(_data: Dictionary):
    pass





func create_ui(on_changed: Callable, on_remove: Callable) -> HBoxContainer:
    var row = HBoxContainer.new()
    row.custom_minimum_size.y = 36
    row.add_theme_constant_override("separation", 12)

    var name_label = Label.new()
    name_label.text = get_rule_name()
    row.add_child(name_label)

    var config_container = HBoxContainer.new()
    config_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(config_container)

    _create_config_ui(config_container, on_changed)

    var remove_button = Button.new()
    remove_button.icon = EditorInterface.get_base_control().get_theme_icon("Remove", "EditorIcons")
    remove_button.pressed.connect(on_remove)
    row.add_child(remove_button)

    return row



func _create_config_ui(_container: Control, _on_changed: Callable):
    pass



func do_filter(_file_name: String) -> bool:
    return true



func do_after_asset_added(asset: AssetResource) -> AssetResource:
    return asset
