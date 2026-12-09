extends Panel

signal run_finished(collided: bool)

const GRAVITY := 9.81
const SLOPE_ANGLE := PI / 6.0
const MAX_HEIGHT_M := 10.0
const ANIMATION_SPEED := 2.0

var k := 0.3
var h0 := 1.0
var dmax := 15.0

var cart_x_m := 0.0
var cart_y_m := 0.0
var elapsed := 0.0
var ramp_time := 0.0
var floor_time := 0.0
var floor_speed := 0.0
var travel_distance := 0.0
var collided := false


func _ready() -> void:
	set_process(false)
	resized.connect(queue_redraw)


func set_state(new_k: float, new_h0: float, new_dmax: float) -> void:
	k = new_k
	h0 = new_h0
	dmax = new_dmax
	cart_y_m = h0
	cart_x_m = h0 / tan(SLOPE_ANGLE)
	queue_redraw()


func start_run() -> void:
	elapsed = 0.0
	cart_y_m = h0
	cart_x_m = h0 / tan(SLOPE_ANGLE)
	queue_redraw()
	floor_speed = sqrt(2.0 * GRAVITY * h0)
	var stopping_distance := h0 / k
	collided = stopping_distance > dmax + 0.001
	travel_distance = minf(stopping_distance, dmax)
	ramp_time = sqrt(2.0 * h0 / (GRAVITY * pow(sin(SLOPE_ANGLE), 2)))
	var final_speed := sqrt(maxf(0.0, floor_speed * floor_speed - 2.0 * k * GRAVITY * travel_distance))
	floor_time = (floor_speed - final_speed) / (k * GRAVITY)
	if h0 == 0.0:
		_finish_run()
	else:
		set_process(true)


func _process(delta: float) -> void:
	elapsed += delta * ANIMATION_SPEED
	if elapsed < ramp_time:
		var distance_on_ramp := 0.5 * GRAVITY * sin(SLOPE_ANGLE) * elapsed * elapsed
		cart_y_m = maxf(0.0, h0 - distance_on_ramp * sin(SLOPE_ANGLE))
		cart_x_m = cart_y_m / tan(SLOPE_ANGLE)
	else:
		var floor_elapsed := minf(elapsed - ramp_time, floor_time)
		var distance_on_floor := floor_speed * floor_elapsed - 0.5 * k * GRAVITY * floor_elapsed * floor_elapsed
		cart_x_m = -minf(distance_on_floor, travel_distance)
		cart_y_m = 0.0
		if elapsed >= ramp_time + floor_time:
			_finish_run()
	queue_redraw()


func _finish_run() -> void:
	set_process(false)
	cart_x_m = -travel_distance
	cart_y_m = 0.0
	queue_redraw()
	run_finished.emit(collided)


func _draw() -> void:
	const MARGIN := 32.0
	const WALL_HEIGHT := 65.0
	var scale := minf(
		(size.x - 2.0 * MARGIN) / (dmax + MAX_HEIGHT_M / tan(SLOPE_ANGLE)),
		(size.y - 2.0 * MARGIN) / MAX_HEIGHT_M
	)
	var floor_y := size.y - MARGIN
	var wall_x := MARGIN
	var foot_x := wall_x + dmax * scale
	var ramp_end_x := foot_x + MAX_HEIGHT_M / tan(SLOPE_ANGLE) * scale

	draw_line(Vector2(wall_x, floor_y), Vector2(foot_x, floor_y), Color("#8893a7"), 3.0)
	draw_line(Vector2(foot_x, floor_y), Vector2(ramp_end_x, floor_y - MAX_HEIGHT_M * scale), Color("#8893a7"), 3.0)
	draw_line(Vector2(wall_x, floor_y), Vector2(wall_x, floor_y - WALL_HEIGHT), Color("#f08b78"), 5.0)

	var cart_pos := Vector2(foot_x + cart_x_m * scale, floor_y - cart_y_m * scale)
	_draw_cart(cart_pos, SLOPE_ANGLE if cart_x_m > 0.0 else 0.0)


func _draw_cart(pos: Vector2, angle: float) -> void:
	draw_set_transform(pos, -angle)
	draw_rect(Rect2(0, -16, 28, 12), Color("#f4b65d"))
	draw_circle(Vector2(5, -2), 3.0, Color("#dbe6f5"))
	draw_circle(Vector2(23, -2), 3.0, Color("#dbe6f5"))
	draw_set_transform(Vector2.ZERO)
