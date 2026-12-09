extends Control

signal completed

const PLANET_SCENE := "res://Scenes/energy_planet/energy_planet.tscn"

const GRAVITY := 9.81
const ANSWER_TOLERANCE_N_PER_M := 1.0

var mass_kg := 2.0
var compression_m := 0.5
var friction_coefficient := 0.2
var rough_distance_m := 2.0
var platform_height_m := 1.5
var prediction_n_per_m := NAN
var required_stiffness := 0.0
var finished := false

@onready var content: GridContainer = $ScrollContainer/MarginContainer/HBoxContainer
@onready var view = $ScrollContainer/MarginContainer/HBoxContainer/VBoxContainer/SimulationView
@onready var slider: HSlider = $ScrollContainer/MarginContainer/HBoxContainer/VBoxContainer/HBoxContainer/StiffnessSlider
@onready var slider_value_label: Label = $ScrollContainer/MarginContainer/HBoxContainer/VBoxContainer/HBoxContainer/SliderValue
@onready var prompt_label: Label = $ScrollContainer/MarginContainer/HBoxContainer/VBoxContainer/PromptLabel
@onready var check_button: Button = %CheckButton
@onready var feedback_label: Label = %FeedbackLabel
@onready var calculator = $ScrollContainer/MarginContainer/HBoxContainer/Calculator


func _ready() -> void:
	get_window().size_changed.connect(_update_columns)
	_update_columns()

	mass_kg = randi_range(18, 26) / 10.0
	compression_m = randi_range(9, 13) / 20.0
	friction_coefficient = randi_range(3, 7) / 20.0
	rough_distance_m = randi_range(15, 25) / 10.0
	platform_height_m = randi_range(11, 18) / 10.0
	required_stiffness = 2.0 * mass_kg * GRAVITY * (
		platform_height_m + friction_coefficient * rough_distance_m
	) / (compression_m * compression_m)
	print("[Expected answer] Energy spring stiffness: %s N/m" % str(required_stiffness))

	prompt_label.text = ("Matko želi z vzmetjo izstreliti voziček na ploščad. " +
		"Masa vozička je %.1f kg (m), vzmet je stisnjena za %.2f m (x), " +
		"koeficient trenja na %.1f m dolgi hrapavi podlagi je %.2f (μ), " +
		"ploščad pa je %.1f m visoko (h). " +
		"Izračunaj najmanjšo togost vzmeti k, da voziček ravno doseže ploščad, " +
		"in jo nastavi z drsnikom. Na preostalem delu poti ni trenja.") % [
			mass_kg, compression_m, rough_distance_m,
			friction_coefficient, platform_height_m
		]

	calculator.set_target_symbol("k")
	calculator.add_symbol("m", "m", mass_kg)
	calculator.add_symbol("x", "x", compression_m)
	calculator.add_symbol("mu", "μ", friction_coefficient)
	calculator.add_symbol("d", "d", rough_distance_m)
	calculator.add_symbol("h", "h", platform_height_m)
	calculator.add_symbol("g", "g", GRAVITY)
	_update_state()


func _update_columns() -> void:
	content.columns = 2 if get_window().size.x >= 1000 else 1


func _update_state() -> void:
	view.set_state(
		slider.value,
		mass_kg,
		compression_m,
		friction_coefficient,
		rough_distance_m,
		platform_height_m,
		GRAVITY
	)
	slider_value_label.text = "%.0f N/m" % slider.value


func _on_stiffness_slider_value_changed(_value: float) -> void:
	_update_state()
	feedback_label.text = ""


func _on_calculator_result_calculated(value: float) -> void:
	prediction_n_per_m = value
	feedback_label.text = "Izračun: %.2f N/m. Nastavi togost vzmeti in pritisni Preveri." % value


func _on_check_button_pressed() -> void:
	if finished:
		return
	if is_nan(prediction_n_per_m):
		feedback_label.text = "Najprej s kalkulatorjem izračunaj togost vzmeti."
		return

	if absf(prediction_n_per_m - required_stiffness) > ANSWER_TOLERANCE_N_PER_M:
		feedback_label.text = "Izračun še ni pravilen. Upoštevaj višino in delo trenja."
		return
	if absf(slider.value - required_stiffness) > ANSWER_TOLERANCE_N_PER_M:
		feedback_label.text = "Izračun je pravilen. Nastavi izračunano togost z drsnikom."
		return

	feedback_label.text = "Pravilno! Voziček ima dovolj energije, da ravno doseže ploščad."
	finished = true
	slider.editable = false
	check_button.disabled = true
	calculator.disable = true
	EnergyGameProgress.completed[1] = true
	completed.emit()


func _on_run_button_pressed() -> void:
	view.running = !view.running


func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_file(PLANET_SCENE)
