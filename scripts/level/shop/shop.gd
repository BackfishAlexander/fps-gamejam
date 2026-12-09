extends Node3D


func _ready() -> void:
	_spawn_items()

func _spawn_items() -> void:
	var price_pickups: Array[PricePickup]
	for child in get_children():
		if !(child is PricePickup): continue
		price_pickups.append(child)
	
	var count: int = 0
	for pickup in price_pickups:
		count += 1
		
		match count:
			1:
				_init_random_item_pickup(pickup)
			2:
				_init_random_equippable_pickup(pickup)
			_:
				var random = randi_range(0, 1)
				if random == 0:
					_init_random_item_pickup(pickup)
				
				else:
					_init_random_equippable_pickup(pickup)

func _init_random_item_pickup(pickup: PricePickup) -> void:
	pickup.initialize(Database.ITEM_DATABASE.data.pick_random())

func _init_random_equippable_pickup(pickup: PricePickup) -> void:
	pickup.initialize(Database.EQUIPPABLE_DATABASE.data.pick_random())
