extends Panel
signal shop_left
signal gold_changed()
signal gold_panel_obstructed(b : bool)
signal invalid_selection
signal valid_selection
signal menu_shift

@export var items : Array[ItemData] = []
@export var prices : Array[int] = []
@export var stock_counts : Array[int] = []
@export var purchaseable : Array[bool] = []

@export var data : ShopData

# Called when the node enters the scene tree for the first time.
func _ready():
	%Names.grab_focus()
	%Names.select(0)
	
	# connect to sfx engine
	invalid_selection.connect(Sfx._on_invalid_input)
	valid_selection.connect(Sfx._on_valid_input)
	menu_shift.connect(Sfx._on_menu_shift)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func initialize(d : ShopData):
	items = d.items
	prices = d.prices
	
	for i in items.size():
		%Names.add_item(items[i].c_name, items[i].icon)
		
		if d.purchase_counts.has(items[i].id) && d.stock_counts[i] != -1:
			stock_counts.append(d.stock_counts[i] - d.purchase_counts[items[i].id])
		else:
			stock_counts.append(d.stock_counts[i])
		
		purchaseable.append(stock_counts[i] != 0)
		
		update_listing(i)
	
	data = d

func update_listing(i : int):
	%Prices.get_child(i+1).text = "%s" % prices[i]
	
	if(stock_counts[i] > 0):
		%Stocks.get_child(i+1).text = "%s" % stock_counts[i]
	elif(stock_counts[i] == 0):
		%Stocks.get_child(i+1).text = "OUT"
	else:
		%Stocks.get_child(i+1).text = "∞"

func _on_names_item_activated(index):
	print(AlParty.party_data.gold)
	if(prices[index] > AlParty.party_data.gold || stock_counts[index] == 0):
		invalid_selection.emit()
		return
	else:
		AlParty.inventory.append(items[index])
		AlParty.party_data.gold -= prices[index]
		gold_changed.emit()
		stock_counts[index] -= 1
		if data.purchase_counts.has(items[index].id):
			data.purchase_counts[items[index].id] += 1
		else:
			data.purchase_counts.merge({items[index].id : 1})
		valid_selection.emit()
		
		update_listing(index)


func _on_names_gui_input(_event):
	if(Input.is_action_just_pressed("ui_cancel")):
		hide()
		shop_left.emit()
		#get_tree().change_scene_to_file("res://map.tscn")
	if Input.is_action_just_pressed("Down") || Input.is_action_just_pressed("Up"):
		menu_shift.emit()
	%ItemDescription.text = items[%Names.get_selected_items()[0]].description

func _print_inventory():
	for item in AlParty.inventory:
		print(item.c_name)
