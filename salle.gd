extends Node2D

const WIDTH := 1472
const HEIGHT := 384
const GROUND := 298
const TARGETS := [438, 696, 1024, 1286]


func _draw() -> void:
	draw_rect(Rect2(0, 0, WIDTH, HEIGHT), Color("#101623"))
	draw_rect(Rect2(30, 55, WIDTH - 60, GROUND - 55), Color("#1c2938"))
	draw_rect(Rect2(30, 55, WIDTH - 60, 2), Color("#374757"))
	draw_rect(Rect2(30, 194, WIDTH - 60, GROUND - 194), Color("#212e3e"))
	for x in range(88, WIDTH - 55, 184):
		_draw_bay(x)

	draw_rect(Rect2(0, GROUND, WIDTH, HEIGHT - GROUND), Color("#141d2a"))
	draw_rect(Rect2(0, GROUND, WIDTH, 2), Color("#738997"))
	draw_rect(Rect2(0, GROUND + 2, WIDTH, 5), Color("#364a58"))
	draw_rect(Rect2(0, GROUND + 35, WIDTH, 2), Color("#26394a"))
	for x in range(14, WIDTH, 54):
		draw_rect(Rect2(x, GROUND + 15, 20, 2), Color("#2f4556"))
		draw_line(Vector2(x - 15, GROUND + 35), Vector2(x - 38, HEIGHT), Color("#1f2c3b"))
	for marker in TARGETS:
		draw_rect(Rect2(marker - 16, GROUND + 2, 32, 3), Color("#b48756"))

	draw_rect(Rect2(0, 42, 30, GROUND - 42), Color("#293748"))
	draw_rect(Rect2(WIDTH - 30, 42, 30, GROUND - 42), Color("#293748"))
	draw_rect(Rect2(26, 42, 4, GROUND - 42), Color("#476071"))
	draw_rect(Rect2(WIDTH - 30, 42, 4, GROUND - 42), Color("#476071"))


func _draw_bay(x: int) -> void:
	draw_rect(Rect2(x - 20, 55, 16, GROUND - 55), Color("#182230"))
	draw_rect(Rect2(x - 20, 55, 3, GROUND - 55), Color("#36485a"))
	draw_rect(Rect2(x + 8, 84, 121, 111), Color("#111c2a"))
	draw_rect(Rect2(x + 12, 88, 113, 102), Color("#243b4c"))
	draw_rect(Rect2(x + 12, 143, 113, 47), Color("#1a293a"))
	draw_rect(Rect2(x + 16, 95, 25, 2), Color("#385769"))
	draw_rect(Rect2(x + 83, 106, 34, 2), Color("#314c5e"))
	draw_rect(Rect2(x + 67, 87, 3, 104), Color("#172636"))
	draw_rect(Rect2(x + 8, 190, 121, 5), Color("#405565"))
	draw_rect(Rect2(x + 44, 58, 52, 4), Color("#b18559"))
	draw_rect(Rect2(x + 53, 58, 34, 2), Color("#ebc28a"))
	draw_rect(Rect2(x + 18, 234, 103, 1), Color("#304253"))
