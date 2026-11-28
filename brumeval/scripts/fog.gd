extends ColorRect
## Brume animée plein écran, dégagée autour du joueur.
## Plus le joueur porte d'éclats, plus elle s'éclaircit ; la lanterne agrandit le halo.

const SHADER := """
shader_type canvas_item;

uniform vec2 center = vec2(640.0, 360.0);
uniform vec2 screen_size = vec2(1280.0, 720.0);
uniform float radius = 120.0;
uniform float density = 0.8;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int k = 0; k < 4; k++) {
		v += a * noise(p);
		p *= 2.0;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 px = UV * screen_size;
	float n = fbm(px / 170.0 + vec2(TIME * 0.06, TIME * 0.025));
	float n2 = fbm(px / 90.0 - vec2(TIME * 0.04, 0.0));
	float d = distance(px, center);
	float open = smoothstep(radius * 0.45, radius * 1.4, d);
	float a = density * open * (0.45 + 0.55 * n + 0.2 * n2);
	COLOR = vec4(0.8, 0.84, 0.9, clamp(a, 0.0, 0.94));
}
"""

var target: Node2D = null

var _radius := 110.0
var _density := 0.85


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color.WHITE
	var sh := Shader.new()
	sh.code = SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	material = mat


func _process(delta: float) -> void:
	if target == null:
		return
	var goal_r := 210.0 if GameState.has_item("lanterne") else 110.0
	var goal_d := clampf(0.85 - 0.15 * GameState.eclat_count(), 0.3, 0.9)
	_radius = lerpf(_radius, goal_r, clampf(delta * 1.5, 0.0, 1.0))
	_density = lerpf(_density, goal_d, clampf(delta * 1.5, 0.0, 1.0))
	var p := target.get_global_transform_with_canvas().origin + Vector2(0, -16)
	var mat := material as ShaderMaterial
	mat.set_shader_parameter("center", p)
	mat.set_shader_parameter("screen_size", size)
	mat.set_shader_parameter("radius", _radius)
	mat.set_shader_parameter("density", _density)
