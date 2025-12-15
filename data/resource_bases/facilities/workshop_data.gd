extends FacilityData
class_name WorkshopData

# array of handled materials
@export var listings : Array[WorkshopListing]

func get_handled_materials() -> Array[ItemData]:
	var handled_materials : Array[ItemData] = []
	
	for listing in listings:
		handled_materials.append(listing.material)
	
	return handled_materials

func get_available_products(i : int) -> Array[ItemData]:
	return listings[i].products
