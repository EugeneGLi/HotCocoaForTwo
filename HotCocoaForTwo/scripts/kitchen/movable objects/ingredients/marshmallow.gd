extends Ingredient
@export var marshmallow_idle : CompressedTexture2D
@export var marshmallow_grabbed : CompressedTexture2D

func _on_main_thingy_grab_item(info: bool, hand: Area2D) -> void:
		super._on_main_thingy_grab_item(info,hand)
		
		var _sprite = $GrabbableTemplate/Sprite
		if info:
			_sprite.texture = marshmallow_grabbed
		else:
			_sprite.texture = marshmallow_idle
		
