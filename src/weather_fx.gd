extends CanvasLayer
class_name WeatherFX

signal fx_changed(new_weather: String)


@export var enable_icons := true
@export var enable_particles := true
@export var enable_sfx := true
@export var enable_overlay := true
@export var enable_heat_distortion := true

@export var icon_sunny: Texture2D
@export var icon_overcast: Texture2D
@export var icon_rain: Texture2D
@export var icon_windy: Texture2D
@export var icon_heatwave: Texture2D

@export var col_overcast := Color(0.1, 0.1, 0.1, 0.08)
@export var col_rain     := Color(0.1, 0.2, 0.4, 0.10)
@export var col_windy    := Color(0.1, 0.1, 0.1, 0.04)
@export var col_heatwave := Color(1.0, 0.85, 0.45, 0.08)

@export_range(0, 2000, 1) var rain_amount := 600
@export_range(0, 1000, 1) var wind_amount := 120
@export_range(0, 1000, 1) var heat_dust_amount := 80


@onready var overlay: ColorRect = $Overlay
@onready var icon: TextureRect = $Icons/WeatherIcon

@onready var rain: CPUParticles2D = $Particles/Rain
@onready var wind: CPUParticles2D = $Particles/Wind
@onready var heat: CPUParticles2D = $Particles/Heat


@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var heat_distort: ColorRect = $HeatWaveDistort

var _current := "SUNNY"

func _ready() -> void:
	overlay.color = Color(0,0,0,0)
	icon.texture = null
	rain.emitting = false
	wind.emitting = false
	heat.emitting = false
	if heat_distort:
		heat_distort.visible = false


	if Engine.has_singleton("WeatherManager"):
		var wm = WeatherManager
		wm.weather_changed.connect(_on_weather_changed)
		_apply(wm.current())

func _on_weather_changed(id: String) -> void:
	_apply(id)

func _apply(id: String) -> void:
	_current = id
	emit_signal("fx_changed", _current)

	_set_overlay(Color(0,0,0,0))
	_set_icon(null)
	_enable_particles(false, false, false)
	_set_heat_distort(false)

	match id:
		"SUNNY":
			# 保持原样：啥都不开
			pass

		"OVERCAST":
			if enable_overlay: _set_overlay(col_overcast)
			if enable_icons: _set_icon(icon_overcast)

		"RAIN":
			if enable_overlay: _set_overlay(col_rain)
			if enable_icons: _set_icon(icon_rain)
			if enable_particles: _enable_particles(true, false, false, rain_amount)
	

		"WINDY":
			if enable_overlay: _set_overlay(col_windy)
			if enable_icons: _set_icon(icon_windy)
			if enable_particles: _enable_particles(false, true, false, 0, wind_amount)

		"HEATWAVE":
			if enable_overlay: _set_overlay(col_heatwave)
			if enable_icons: _set_icon(icon_heatwave)
			if enable_particles: _enable_particles(false, false, true, 0, 0, heat_dust_amount)
			if enable_heat_distortion: _set_heat_distort(true)

		_:
			pass

func _set_overlay(c: Color) -> void:
	if not overlay: return
	# 小淡入动画（避免突变）
	if anim.has_animation("overlay_fade"):
		overlay.modulate = Color(1,1,1,1)
		anim.stop(true)
		anim.play("overlay_fade", -1, 1.0, false)  
	overlay.color = c

func _set_icon(tex: Texture2D) -> void:
	if not icon: return
	icon.visible = enable_icons and tex != null
	icon.texture = tex

func _enable_particles(rain_on: bool, wind_on: bool, heat_on: bool, r_amt := -1, w_amt := -1, h_amt := -1) -> void:
	if rain:
		rain.emitting = rain_on
		if r_amt >= 0: rain.amount = r_amt
	if wind:
		wind.emitting = wind_on
		if w_amt >= 0: wind.amount = w_amt
	if heat:
		heat.emitting = heat_on
		if h_amt >= 0: heat.amount = h_amt

func _set_heat_distort(on: bool) -> void:
	if not heat_distort: return
	heat_distort.visible = on
