extends Node3D

var sky_mat := ShaderMaterial.new()

static func height(x: float,z: float) -> float:
	var edge := smoothstep(16,78,absf(x)) + smoothstep(62,101,absf(z))
	return sin(z*.14)*.56 + sin(x*.21)*.24 + edge*(12+6*sin(x*.11+z*.07)+4*cos(z*.18))

func _ready():
	var noise := NoiseTexture2D.new()
	noise.seamless = true
	noise.noise = FastNoiseLite.new()
	noise.noise.frequency = .065
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://materials/valley.gdshader")
	mat.set_shader_parameter("grain",noise)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(-110,111):
		for x in range(-110,111):
			surface.set_uv(Vector2(x,z))
			surface.add_vertex(Vector3(x,height(x,z),z))
			if x<110 and z<110:
				var idx := (z+110)*221+x+110
				for offset in [0,1,221,1,222,221]:
					surface.add_index(idx+offset)
	surface.generate_normals()
	surface.generate_tangents()
	var ground := MeshInstance3D.new()
	ground.mesh = surface.commit()
	ground.material_override = mat
	add_child(ground)
	ground.create_trimesh_collision()
	var sky := Sky.new()
	sky_mat.shader = preload("res://materials/overcast.gdshader")
	var weather := NoiseTexture2D.new()
	weather.seamless = true
	weather.noise = FastNoiseLite.new()
	weather.noise.frequency = .016
	sky_mat.set_shader_parameter("clouds",weather)
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	sky.sky_material = ProceduralSkyMaterial.new() if OS.has_feature("lite") else sky_mat
	var env := Environment.new()
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = .009
	env.fog_light_color = Color("c3c8c5")
	env.fog_sun_scatter = .16
	env.ssao_enabled = not OS.has_feature("lite")
	env.glow_enabled = not OS.has_feature("lite")
	env.adjustment_enabled = true
	env.adjustment_saturation = .89
	env.adjustment_contrast = 1.045
	var atmosphere := WorldEnvironment.new()
	atmosphere.environment = env
	add_child(atmosphere)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-31,-114,0)
	sun.light_color = Color("ffdda8")
	sun.light_energy = 2.6
	sun.shadow_enabled = not OS.has_feature("lite")
	sun.directional_shadow_max_distance = 85
	add_child(sun)
