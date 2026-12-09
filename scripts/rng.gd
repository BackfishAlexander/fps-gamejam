extends Node

func roll(chance_percent: int) -> bool:
	var roll_amount: int = randi_range(1, 100)
	var final_chance: int = chance_percent + int(StatManager.get_stat(Stat.Id.LUCK, 0))
	
	if final_chance >= roll_amount:
		return true
	return false
