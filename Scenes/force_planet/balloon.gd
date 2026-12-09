extends Control

const PIXELS_PER_METER = 20
const GRAVITY = 9.80665 # m/s^2
const GAS_CONSTANT = 8.31446261815324 # J/(K*mol)

@onready var y_start = $Balloon.position.y
@onready var air_pressure = randi_range(50_00,100_00)/100.0 # kPa
@onready var air_temp = randi_range(273_00,303_00)/100.0 # K
@onready var air_molar_mass = randi_range(20_00,40_00)/100.0 # g/mol
@onready var balloon_radius = randi_range(10_00,30_00)/100.0 # m
@onready var balloon_mass = randi_range(300_00,500_00)/100.0 # kg

var running = false
var acceleration = 0.0
var time = 0.0

var balloon_volume:
	get:
		return 4.0/3.0 * PI * pow(balloon_radius, 3.0)
var balloon_force:
	get:
		return GRAVITY * balloon_mass
var air_density:
	get:
		return get_density(air_temp)
var air_buoyancy_force:
	get:
		return get_buoyancy_force(air_temp)
var correct_temp:
	get:
		var balloon_density = air_density - balloon_force / (balloon_volume * GRAVITY)
		return air_pressure * air_molar_mass / (GAS_CONSTANT * balloon_density)

func get_density(temperature: float):
	return (air_pressure * air_molar_mass)/(GAS_CONSTANT * temperature)

func get_buoyancy_force(temperature: float) -> float:
	return get_density(temperature) * balloon_volume * GRAVITY

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Instructions.text = ("" \
	+ "Pristanišče spremlja vremenske pogoje z baloni na vroč zrak. Določi " \
	+ "temperaturo zraka (v K), da bo balon miroval.\n" \
	+ "Masa balona (m) je %.2f kg, radij krogle z vročim zrakom (r) pa %.2f " \
	+ "m. Gravitacijski pospešek planeta (g) je enak zemljinemu, torej %.2f. "
	+ "Zrak ima na tem delu planeta molarno maso (M) %.2f g/mol. Na višini " \
	+ "balona znaša pritisk (p) %.2f kPa, temperatura zraka (T) pa %.2f K. " \
	+ "Pritisk v balonu je enak pritisku zraka. Uporabiš lahko tudi " \
	+ "konstanto idealnega plina R.") \
	% [balloon_mass, balloon_radius, GRAVITY, air_molar_mass, air_pressure, air_temp]
	
	$Calculator.set_target_symbol("T_b")
	
	$Calculator.add_symbol("m", "m", balloon_mass)
	$Calculator.add_symbol("r", "r", balloon_radius)
	$Calculator.add_symbol("M", "M", air_molar_mass)
	$Calculator.add_symbol("p", "p", air_pressure)
	$Calculator.add_symbol("T", "T", air_temp)
	$Calculator.add_symbol("g", "g", GRAVITY)
	
	print_debug(correct_temp)

func _physics_process(delta: float) -> void:
	if not running:
		return
	time += delta
	$Balloon.position.y = y_start + PIXELS_PER_METER * (acceleration * pow(time, 2.0))/2

func _on_calculator_result_calculated(value: float) -> void:
	$Calculator.disable = true
	if abs(value - correct_temp) >= 0.0001:
		running = true
		acceleration = min(
			GRAVITY,
			(balloon_force + get_buoyancy_force(value) - air_buoyancy_force) / balloon_mass
		)
		get_tree().create_timer(2.0).timeout.connect(func():
			running = false
			time = 0
			$Balloon.position.y = y_start
			$Calculator.disable = false
		)
	else:
		get_tree().create_timer(2.0).timeout.connect(func():
			GameState.finish_planet("force_planet", 0)
		)
