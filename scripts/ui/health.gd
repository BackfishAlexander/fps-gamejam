extends TextureProgressBar

@onready var label: Label = $Label

func _ready() -> void:
	call_deferred("_connect_health")

func _connect_health() -> void:
	if FPSController.instance == null or FPSController.instance.health_component == null:
		return
	var hc: HealthComponent = FPSController.instance.health_component
	_display_health(hc.health)
	hc.health_changed.connect(_display_health)

func _display_health(amount: float) -> void:
	value = amount
	label.text = "%d/100" % amount # Hardcoded 100 for now
