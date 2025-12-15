extends Control

signal done()

@onready var skill_info_panel = $SkillInfoPanel
@onready var skill_info_text = $SkillInfoPanel/SkillInfoText
@onready var skill_menu = $SkillMenu
@onready var skill_penalty_labels = $SkillMenu/SkillPenaltyLabels
@onready var instructional_text = $InstructionalText

var player : HeroData
var deleted_ability : MonsterAbility

# Called when the node enters the scene tree for the first time.
func _ready():
	player = AlParty.character_dictionary["player"]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func open():
	var monster_abilities : Array[MonsterAbility] = player.monster_abilities
	
	# throw error if character monster skill count != 9
	if monster_abilities.size() != AlParty.MONSTER_SKILL_CAP + 1:
		printerr("Error: Player has %s monster abilities, not 9" % monster_abilities.size())

	# for each monster skill:
	for i in monster_abilities.size():
		var ability : MonsterAbility = monster_abilities[i]
		var skill : SkillData = ability.get_skill()
		
		# add to ItemList
		skill_menu.add_item(skill.c_name, skill.icon)
		
		# set penalty label
		skill_penalty_labels.get_child(i).text = ability.get_stat_modifier_text()
	
	skill_menu.select(0)
	skill_menu.emit_signal("item_selected", 0)
	self.show()
	skill_menu.grab_focus()

func _on_skill_menu_item_selected(index) -> void:
	# update info panel
	skill_info_text.text = get_selected_ability().get_skill().description
	return

func _on_skill_menu_item_activated(index):
	skill_menu.focus_mode = FOCUS_NONE
	deleted_ability = player.monster_abilities[index]
	player.monster_abilities.remove_at(index)
	done.emit()

func get_selected_ability() -> MonsterAbility:
	return player.monster_abilities[skill_menu.get_selected_items()[0]]
