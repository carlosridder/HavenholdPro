extends Node
## TimeManager - 游戏时间与周期管理
## 现实 1 秒 = 游戏 1 分钟
## tick 每秒触发一次（= 每游戏分钟）

signal tick(day: int, hour: int)           # 每现实秒 / 游戏分钟
signal hour_changed(day: int, hour: int)   # 每游戏小时（60 现实秒）
signal day_changed(day: int)               # 每游戏天（24 游戏小时）

var day: int = 1
var hour: int = 6
var minute: int = 0

var _tick_elapsed: float = 0.0

func _process(delta: float) -> void:
	_tick_elapsed += delta
	if _tick_elapsed >= 1.0:
		_tick_elapsed -= 1.0
		_advance_minute()

func _advance_minute() -> void:
	tick.emit(day, hour)
	minute += 1
	if minute >= 60:
		minute = 0
		hour += 1
		if hour >= 24:
			hour = 0
			day += 1
			day_changed.emit(day)
		hour_changed.emit(day, hour)

func get_time_string() -> String:
	return "第 %d 天  %02d:%02d" % [day, hour, minute]

func is_daytime() -> bool:
	return hour >= 6 and hour < 20
