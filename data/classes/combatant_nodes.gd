#@tool
#extends EditorPlugin
#
#func _enter_tree():
#	add_custom_type("Combatant", "Node", preload("combatant.gd"), preload("combatant.png"))
#	add_custom_type("HeroCombatant", "Combatant", preload("hero_combatant.gd"), preload("hero_combatant.png"))
#
#func _exit_tree():
#	remove_custom_type("Combatant")
#	remove_custom_type("HeroCombatant")
