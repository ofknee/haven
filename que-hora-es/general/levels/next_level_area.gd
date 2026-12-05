extends Area2D

## To make sure that the area doesn't trigger multiple times
var entered := false
func _ready() -> void:
	self.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if entered or body is not Player:
		return
	entered = true
	Global.increment_level.emit.call_deferred(1)
	print("Portal fired: ", get_instance_id())
	
	
