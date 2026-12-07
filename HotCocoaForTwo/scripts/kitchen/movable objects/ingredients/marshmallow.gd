extends Ingredient
@export var marshmallow_idle : CompressedTexture2D
@export var marshmallow_grabbed : CompressedTexture2D

func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
		super._on_main_thingy_grab_item(info,hand)
		
		var sprite = $GrabbableTemplate/Sprite
		if info:
			sprite.texture = marshmallow_grabbed
		else:
			sprite.texture = marshmallow_idle
		
