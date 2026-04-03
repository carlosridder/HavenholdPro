extends Sprite2D
## Crop - Manages crop growth and harvesting

signal harvested(crop_type, amount)
signal growth_stage_changed(stage)

enum CropType { WHEAT, RICE, CORN, COTTON }
enum GrowthStage { SEED, GROWING, MATURE }

@export var crop_type: CropType = CropType.WHEAT
@export var growth_time: float = 10.0
@export var yield_amount: int = 3

var current_stage: GrowthStage = GrowthStage.SEED
var growth_timer: float = 0.0
var is_planted: bool = false

var crop_names: Dictionary = {
	CropType.WHEAT: "wheat",
	CropType.RICE: "rice",
	CropType.CORN: "corn",
	CropType.COTTON: "cotton"
}

func _ready() -> void:
	update_visual()

func _process(delta: float) -> void:
	if is_planted and current_stage != GrowthStage.MATURE:
		growth_timer += delta
		var progress = growth_timer / growth_time
		if progress >= 1.0:
			current_stage = GrowthStage.MATURE
			growth_stage_changed.emit(current_stage)
		elif progress >= 0.5:
			current_stage = GrowthStage.GROWING
			growth_stage_changed.emit(current_stage)
		update_visual()

func plant(type: CropType) -> bool:
	if is_planted:
		return false
	crop_type = type
	is_planted = true
	current_stage = GrowthStage.SEED
	growth_timer = 0.0
	update_visual()
	return true

func harvest() -> bool:
	if not is_planted or current_stage != GrowthStage.MATURE:
		return false
	harvested.emit(crop_names[crop_type], yield_amount)
	reset()
	return true

func reset() -> void:
	is_planted = false
	current_stage = GrowthStage.SEED
	growth_timer = 0.0
	update_visual()

func update_visual() -> void:
	# Visual update based on growth stage - placeholder
	match current_stage:
		GrowthStage.SEED:
			modulate = Color(0.5, 0.3, 0.2)
		GrowthStage.GROWING:
			modulate = Color(0.7, 0.8, 0.3)
		GrowthStage.MATURE:
			modulate = Color(1.0, 0.9, 0.2)

func get_crop_name() -> String:
	return crop_names.get(crop_type, "unknown")
