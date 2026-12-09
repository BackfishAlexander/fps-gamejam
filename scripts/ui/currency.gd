extends Label

func _ready() -> void:
	_display_currency(Currency.get_balance())
	Currency.balance_updated.connect(_display_currency)

func _display_currency(amount: int) -> void:
	text = "$%d" % amount
	
