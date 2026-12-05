extends RichTextLabel

@onready var label_template: String = text
var last_wood: int = -1

func _process(_delta: float) -> void:
	if Global.wood != last_wood:
		last_wood = Global.wood
		text = label_template.replacen("XX", str(last_wood))
