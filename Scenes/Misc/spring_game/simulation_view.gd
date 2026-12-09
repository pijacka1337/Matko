extends Panel

var stiffness_n_per_m := 400.0
var mass_kg := 2.0
var compression_m := 0.4
var friction_coefficient := 0.2
var rough_distance_m := 2.0
var platform_height_m := 1.5
var gravity_m_per_s2 := 9.81

const SLOPE_ANGLE = PI / 6
const PX_PER_M = 40

var running := false
var distance_m := 0.0
var vel_mps := 0.0

var spring_end_m := compression_m
var rough_end_m := spring_end_m + rough_distance_m
var slope_end_m := platform_height_m / tan(SLOPE_ANGLE)

func set_state(
	new_stiffness_n_per_m: float,
	new_mass_kg: float,
	new_compression_m: float,
	new_friction_coefficient: float,
	new_rough_distance_m: float,
	new_platform_height_m: float,
	new_gravity_m_per_s2: float
) -> void:
	stiffness_n_per_m = new_stiffness_n_per_m
	mass_kg = new_mass_kg
	compression_m = new_compression_m
	friction_coefficient = new_friction_coefficient
	rough_distance_m = new_rough_distance_m
	platform_height_m = new_platform_height_m
	gravity_m_per_s2 = new_gravity_m_per_s2
	
	spring_end_m = compression_m
	rough_end_m = spring_end_m + rough_distance_m
	slope_end_m = rough_end_m + platform_height_m / tan(SLOPE_ANGLE)
	
	running = false
	distance_m = 0
	vel_mps = 0.0
	queue_redraw()

func _draw_cart(pos: Vector2, angle: float) -> void:
	draw_set_transform(pos, -angle)
	draw_rect(Rect2(0, -16, 28, 12), Color("#f4b65d"))
	draw_circle(Vector2(5, -2), 3.0, Color("#dbe6f5"))
	draw_circle(Vector2(23, -2), 3.0, Color("#dbe6f5"))
	draw_set_transform(Vector2.ZERO)

func _draw_spring(pos: Vector2, len: float) -> void:
	var length_px := len
	const TURNS := 7
	const STEPS := 56
	const TAIL_PX := 0.0
	const AMPLITUDE_PX := 8.0

	var points := PackedVector2Array()
	points.append(pos)
	#points.append(pos + Vector2(TAIL_PX, 0))

	for i in range(1, STEPS):
		var t := float(i) / STEPS
		points.append(pos + Vector2(
			TAIL_PX + (length_px - 2.0 * TAIL_PX) * t,
			AMPLITUDE_PX * sin(TAU * TURNS * t)
		))

	points.append(pos + Vector2(length_px - TAIL_PX, 0))
	points.append(pos + Vector2(length_px, 0))
	draw_polyline(points, Color("#dbe6f5"), 2.0, true)

func _draw() -> void:
	var floor_level = size.y - 50
	
	# draw floor
	draw_line(
		Vector2(0, floor_level),
		Vector2(size.x / 2, floor_level),
		Color("#777777"),
		2
	)
	
	# draw slope
	var slope_end = Vector2(size.x / 2 + platform_height_m * PX_PER_M / tan(SLOPE_ANGLE), floor_level - platform_height_m * PX_PER_M)
	draw_line(
		Vector2(size.x / 2, floor_level),
		slope_end,
		Color("#777777"),
		2
	)
	
	# draw top of slope
	draw_line(
		slope_end,
		Vector2(size.x, floor_level - platform_height_m * PX_PER_M),
		Color("#777777"),
		2
	)
	
	# draw rough part
	draw_line(
		Vector2(size.x / 2 - PX_PER_M * rough_distance_m, floor_level),
		Vector2(size.x / 2, floor_level),
		Color("#FF7777"),
		3
	)
	
	# draw spring
	var cart_start := size.x / 2 - PX_PER_M * (rough_distance_m + compression_m)
	var spring_len_min := 25
	#var spring_len_max := 150
	
	var spring_start = cart_start - spring_len_min
	draw_line(
		Vector2(spring_start, floor_level),
		Vector2(spring_start, floor_level - 50),
		Color("#000000"),
		2.0
	)
	
	var spring_expanded = min(distance_m, spring_end_m) * PX_PER_M
	_draw_spring(Vector2(spring_start, floor_level - 25), spring_len_min + spring_expanded)
	
	# draw cart
	if distance_m < rough_end_m:
		_draw_cart(Vector2(cart_start + distance_m * PX_PER_M, floor_level), 0)
	elif distance_m < slope_end_m:
		var slope_dir_v = Vector2(1, 0).rotated(-SLOPE_ANGLE)
		var slope_progress = distance_m - rough_end_m
		_draw_cart(
			Vector2(cart_start + rough_end_m * PX_PER_M, floor_level) + slope_progress * slope_dir_v * PX_PER_M, 
			SLOPE_ANGLE
		)
	else:
		_draw_cart(slope_end + Vector2((distance_m - slope_end_m) * PX_PER_M, 0), 0)
	

func _physics_process(delta: float) -> void:
	#print("running:", running)
	if running and vel_mps >= 0:
		print("distance %f" % distance_m)
		if distance_m >= 0 and distance_m < spring_end_m:
			var a = stiffness_n_per_m * (spring_end_m - distance_m) / mass_kg
			distance_m += vel_mps * delta
			vel_mps += a * delta
		elif distance_m >= spring_end_m and distance_m < rough_end_m:
			var a = - friction_coefficient * gravity_m_per_s2
			distance_m += vel_mps * delta
			vel_mps += a * delta
		elif distance_m >= rough_end_m and distance_m < slope_end_m:
			var a = - sin(SLOPE_ANGLE) * gravity_m_per_s2
			distance_m += vel_mps * delta
			vel_mps += a * delta
		elif distance_m >= slope_end_m:
			var a = - 0.5 * gravity_m_per_s2
			distance_m += vel_mps * delta
			vel_mps += a * delta
		queue_redraw()
	else:
		vel_mps = 0.0
		running = false
	
