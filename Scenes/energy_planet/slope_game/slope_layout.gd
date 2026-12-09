extends Control

signal completed

const PLANET_SCENE := "res://Scenes/energy_planet/energy_planet.tscn"

const ANSWER_TOLERANCE_M := 0.02
const HEIGHT_TOLERANCE_M := 0.11

var k := 0.3
var h0 := 1.0
var dmax := 15.0
var prediction_m := NAN
var finished := false

@onready var content: GridContainer = $ScrollContainer/MarginContainer/HBoxContainer
@onready var view = $ScrollContainer/MarginContainer/HBoxContainer/VBoxContainer/SimulationView
@onready var slider: HSlider = $ScrollContainer/MarginContainer/HBoxContainer/VBoxContainer/HBoxContainer/HeightSlider
@onready var slider_value_label: Label = $ScrollContainer/MarginContainer/HBoxContainer/VBoxContainer/HBoxContainer/SliderValue
@onready var prompt_label: Label = $ScrollContainer/MarginContainer/HBoxContainer/VBoxContainer/PromptLabel
@onready var try_button: Button = %TryButton
@onready var feedback_label: Label = %FeedbackLabel
@onready var calculator = $ScrollContainer/MarginContainer/HBoxContainer/Calculator


func _ready() -> void:
	get_window().size_changed.connect(_update_columns)
	_update_columns()

	k = snappedf(randf_range(0.2, 0.5), 0.01)
	dmax = snappedf(randf_range(10.0, 18.0), 0.01)
	print("[Expected answer] Slope maximum height: %s m" % str(k * dmax))
	prompt_label.text = ("Matko se želi spustiti po klancu, ne da bi se zaletel v steno. " +
		"Stena je %.2f m (dmax) od vznožja klanca, koeficient trenja na ravnini pa je %.2f (k). " +
		"Na klancu ni trenja. Izračunaj največjo varno začetno višino h₀, " +
		"nastavi jo z drsnikom in pritisni Poskusi.") % [dmax, k]

	calculator.set_target_symbol("h₀")
	calculator.add_symbol("k", "k", k)
	calculator.add_symbol("dmax", "dmax", dmax)
	slider.value = h0
	_update_state()


func _update_columns() -> void:
	content.columns = 2 if get_window().size.x >= 1000 else 1


func _update_state() -> void:
	view.set_state(k, h0, dmax)
	slider_value_label.text = "%.1f m" % h0


func _on_height_slider_value_changed(value: float) -> void:
	h0 = value
	_update_state()
	feedback_label.text = ""


func _on_calculator_result_calculated(value: float) -> void:
	prediction_m = value
	feedback_label.text = "Izračun: %.3f m. Nastavi višino in pritisni Poskusi." % value


func _on_try_button_pressed() -> void:
	if finished:
		return
	try_button.disabled = true
	slider.editable = false
	calculator.disable = true
	feedback_label.text = "Matko se spušča ..."
	view.start_run()


func _on_simulation_view_run_finished(collided: bool) -> void:
	if collided:
		feedback_label.text = "Matko se je zaletel v steno. Znižaj začetno višino."
	elif is_nan(prediction_m):
		feedback_label.text = "Najprej s kalkulatorjem izračunaj največjo varno višino."
	elif absf(prediction_m - k * dmax) > ANSWER_TOLERANCE_M:
		feedback_label.text = "Izračun višine še ni pravilen. Preveri trenje na ravnini."
	elif h0 > k * dmax + 0.001 or absf(h0 - k * dmax) > HEIGHT_TOLERANCE_M:
		feedback_label.text = "Izračun je pravilen. Nastavi največjo varno višino, ne višje od nje."
	else:
		feedback_label.text = "Odlično! Matko se je ustavil tik pred steno."
		finished = true
		calculator.disable = true
		EnergyGameProgress.completed[0] = true
		completed.emit()
		return

	try_button.disabled = false
	slider.editable = true
	calculator.disable = false


func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_file(PLANET_SCENE)
