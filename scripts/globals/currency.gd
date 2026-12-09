extends Node

signal balance_updated(new_balance)

var _balance: int = 0

func get_balance() -> int:
	return _balance

func add(amount) -> void:
	_balance += amount
	balance_updated.emit(_balance)

func buy(price: int) -> bool:
	if price > _balance:
		return false
		
	_balance -= price
	
	balance_updated.emit(_balance)
	return true
