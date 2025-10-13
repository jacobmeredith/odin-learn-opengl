package main

import "base:runtime"
import "core:c"
import "core:fmt"
import "core:math"
import "core:os"
import "core:strings"

import glm "core:math/linalg/glsl"
import gl "vendor:OpenGL"
import glfw "vendor:glfw"

GL_MAJOR_VERSION: c.int : 3
GL_MINOR_VERSION :: 3

SCR_WIDTH :: 800
SCR_HEIGHT :: 600

camera: Camera
last_x: f32 = SCR_WIDTH / 2
last_y: f32 = SCR_HEIGHT / 2
first_mouse := true

delta_time: f32 = 0
last_frame: f32 = 0

point_light_positions := [4]glm.vec3{{0.7, 0.2, 2}, {2.3, -3.3, -4}, {-4, 2, -12}, {0, 0, -3}}

main :: proc() {
	glfw_success := glfw.Init()
	assert(glfw_success == true)
	defer glfw.Terminate()

	glfw.WindowHint(glfw.RESIZABLE, 1)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, GL_MAJOR_VERSION)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, GL_MINOR_VERSION)
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)

	window := glfw.CreateWindow(SCR_WIDTH, SCR_HEIGHT, "Learnopengl", nil, nil)
	assert(window != nil)
	defer glfw.DestroyWindow(window)

	glfw.MakeContextCurrent(window)
	glfw.SwapInterval(1)
	glfw.SetFramebufferSizeCallback(window, framebuffer_size_callback)
	glfw.SetCursorPosCallback(window, mouse_callback)
	glfw.SetScrollCallback(window, scroll_callback)

	glfw.SetInputMode(window, glfw.CURSOR, glfw.CURSOR_DISABLED)

	gl.load_up_to(int(GL_MAJOR_VERSION), GL_MINOR_VERSION, glfw.gl_set_proc_address)

	gl.Enable(gl.DEPTH_TEST)

	camera = camera_new(glm.vec3{0, 0, 3})

	vertex_source := string(#load("../res/shaders/vertex.glsl"))
	fragment_source := string(#load("../res/shaders/fragment.glsl"))

	lighting_shader, lighting_shader_ok := shader_create(
		string(#load("../res/shaders/3.1.materials.vs")),
		string(#load("../res/shaders/3.1.materials.fs")),
	)
	light_cube_shader, light_cube_shader_ok := shader_create(
		string(#load("../res/shaders/3.1.light_cube.vs")),
		string(#load("../res/shaders/3.1.light_cube.fs")),
	)

	if !light_cube_shader_ok || !lighting_shader_ok {
		fmt.eprintln("Unable to load shaders")
		os.exit(1)
	}

	vertices := [?]f32 {
		-0.5,
		-0.5,
		-0.5,
		0.0,
		0.0,
		-1.0,
		0.0,
		0.0,
		0.5,
		-0.5,
		-0.5,
		0.0,
		0.0,
		-1.0,
		1.0,
		0.0,
		0.5,
		0.5,
		-0.5,
		0.0,
		0.0,
		-1.0,
		1.0,
		1.0,
		0.5,
		0.5,
		-0.5,
		0.0,
		0.0,
		-1.0,
		1.0,
		1.0,
		-0.5,
		0.5,
		-0.5,
		0.0,
		0.0,
		-1.0,
		0.0,
		1.0,
		-0.5,
		-0.5,
		-0.5,
		0.0,
		0.0,
		-1.0,
		0.0,
		0.0,
		-0.5,
		-0.5,
		0.5,
		0.0,
		0.0,
		1.0,
		0.0,
		0.0,
		0.5,
		-0.5,
		0.5,
		0.0,
		0.0,
		1.0,
		1.0,
		0.0,
		0.5,
		0.5,
		0.5,
		0.0,
		0.0,
		1.0,
		1.0,
		1.0,
		0.5,
		0.5,
		0.5,
		0.0,
		0.0,
		1.0,
		1.0,
		1.0,
		-0.5,
		0.5,
		0.5,
		0.0,
		0.0,
		1.0,
		0.0,
		1.0,
		-0.5,
		-0.5,
		0.5,
		0.0,
		0.0,
		1.0,
		0.0,
		0.0,
		-0.5,
		0.5,
		0.5,
		-1.0,
		0.0,
		0.0,
		1.0,
		0.0,
		-0.5,
		0.5,
		-0.5,
		-1.0,
		0.0,
		0.0,
		1.0,
		1.0,
		-0.5,
		-0.5,
		-0.5,
		-1.0,
		0.0,
		0.0,
		0.0,
		1.0,
		-0.5,
		-0.5,
		-0.5,
		-1.0,
		0.0,
		0.0,
		0.0,
		1.0,
		-0.5,
		-0.5,
		0.5,
		-1.0,
		0.0,
		0.0,
		0.0,
		0.0,
		-0.5,
		0.5,
		0.5,
		-1.0,
		0.0,
		0.0,
		1.0,
		0.0,
		0.5,
		0.5,
		0.5,
		1.0,
		0.0,
		0.0,
		1.0,
		0.0,
		0.5,
		0.5,
		-0.5,
		1.0,
		0.0,
		0.0,
		1.0,
		1.0,
		0.5,
		-0.5,
		-0.5,
		1.0,
		0.0,
		0.0,
		0.0,
		1.0,
		0.5,
		-0.5,
		-0.5,
		1.0,
		0.0,
		0.0,
		0.0,
		1.0,
		0.5,
		-0.5,
		0.5,
		1.0,
		0.0,
		0.0,
		0.0,
		0.0,
		0.5,
		0.5,
		0.5,
		1.0,
		0.0,
		0.0,
		1.0,
		0.0,
		-0.5,
		-0.5,
		-0.5,
		0.0,
		-1.0,
		0.0,
		0.0,
		1.0,
		0.5,
		-0.5,
		-0.5,
		0.0,
		-1.0,
		0.0,
		1.0,
		1.0,
		0.5,
		-0.5,
		0.5,
		0.0,
		-1.0,
		0.0,
		1.0,
		0.0,
		0.5,
		-0.5,
		0.5,
		0.0,
		-1.0,
		0.0,
		1.0,
		0.0,
		-0.5,
		-0.5,
		0.5,
		0.0,
		-1.0,
		0.0,
		0.0,
		0.0,
		-0.5,
		-0.5,
		-0.5,
		0.0,
		-1.0,
		0.0,
		0.0,
		1.0,
		-0.5,
		0.5,
		-0.5,
		0.0,
		1.0,
		0.0,
		0.0,
		1.0,
		0.5,
		0.5,
		-0.5,
		0.0,
		1.0,
		0.0,
		1.0,
		1.0,
		0.5,
		0.5,
		0.5,
		0.0,
		1.0,
		0.0,
		1.0,
		0.0,
		0.5,
		0.5,
		0.5,
		0.0,
		1.0,
		0.0,
		1.0,
		0.0,
		-0.5,
		0.5,
		0.5,
		0.0,
		1.0,
		0.0,
		0.0,
		0.0,
		-0.5,
		0.5,
		-0.5,
		0.0,
		1.0,
		0.0,
		0.0,
		1.0,
	}

	cube_positions := [?]glm.vec3 {
		{0.0, 0.0, 0.0},
		{2.0, 5.0, -15.0},
		{-1.5, -2.2, -2.5},
		{-3.8, -2.0, -12.3},
		{2.4, -0.4, -3.5},
		{-1.7, 3.0, -7.5},
		{1.3, -2.0, -2.5},
		{1.5, 2.0, -2.5},
		{1.5, 0.2, -1.5},
		{-1.3, 1.0, -1.5},
	}

	VBO, cube_vao: u32

	gl.GenVertexArrays(1, &cube_vao)
	gl.GenBuffers(1, &VBO)

	gl.BindBuffer(gl.ARRAY_BUFFER, VBO)
	gl.BufferData(gl.ARRAY_BUFFER, size_of(vertices), &vertices, gl.STATIC_DRAW)

	gl.BindVertexArray(cube_vao)

	// Position
	gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 8 * size_of(f32), 0)
	gl.EnableVertexAttribArray(0)

	// Normal
	gl.VertexAttribPointer(1, 3, gl.FLOAT, gl.FALSE, 8 * size_of(f32), 3 * size_of(f32))
	gl.EnableVertexAttribArray(1)

	// Texture coordinate
	gl.VertexAttribPointer(2, 2, gl.FLOAT, gl.FALSE, 8 * size_of(f32), 6 * size_of(f32))
	gl.EnableVertexAttribArray(2)

	light_cube_vao: u32
	gl.GenVertexArrays(1, &light_cube_vao)
	gl.BindVertexArray(light_cube_vao)

	gl.BindBuffer(gl.ARRAY_BUFFER, VBO)

	gl.VertexAttribPointer(0, 3, gl.FLOAT, gl.FALSE, 8 * size_of(f32), 0)
	gl.EnableVertexAttribArray(0)

	diffuse_map, diffuse_map_ok := texture_load("res/assets/container2.png")
	if !diffuse_map_ok {
		fmt.eprintln("Unable to load diffuse map texture")
		os.exit(1)
	}

	specular_map, specular_map_ok := texture_load("res/assets/container2_specular.png")
	if !specular_map_ok {
		fmt.eprintln("Unable to load specular map texture")
		os.exit(1)
	}

	shader_use(lighting_shader)
	shader_set_int(lighting_shader, "material.diffuse", 0)
	shader_set_int(lighting_shader, "material.specular", 1)

	for !glfw.WindowShouldClose(window) {
		current_frame := f32(glfw.GetTime())
		delta_time = current_frame - last_frame
		last_frame = current_frame

		process_input(window)

		gl.ClearColor(0.1, 0.1, 0.1, 1)
		gl.Clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT)

		gl.UseProgram(lighting_shader)
		shader_set_vec3v(lighting_shader, "viewPos", &camera.position)
		shader_set_float(lighting_shader, "material.shininess", 32)

		shader_set_vec3(lighting_shader, "dirLight.direction", -0.2, -1, -0.3)
		shader_set_vec3(lighting_shader, "dirLight.ambient", 0.05, 0.05, 0.05)
		shader_set_vec3(lighting_shader, "dirLight.diffuse", 0.4, 0.4, 0.4)
		shader_set_vec3(lighting_shader, "dirLight.specular", 0.5, 0.5, 0.5)

		for i := 0; i < len(point_light_positions); i += 1 {

			shader_set_vec3v(
				lighting_shader,
				strings.clone_to_cstring(fmt.tprintf("pointLights[%v].position", i)),
				&point_light_positions[i],
			)
			shader_set_vec3(
				lighting_shader,
				strings.clone_to_cstring(fmt.tprintf("pointLights[%v].ambient", i)),
				0.05,
				0.05,
				0.05,
			)
			shader_set_vec3(
				lighting_shader,
				strings.clone_to_cstring(fmt.tprintf("pointLights[%v].diffuse", i)),
				0.8,
				0.8,
				0.8,
			)
			shader_set_vec3(
				lighting_shader,
				strings.clone_to_cstring(fmt.tprintf("pointLights[%v].specular", i)),
				1.0,
				1.0,
				1.0,
			)
			shader_set_float(
				lighting_shader,
				strings.clone_to_cstring(fmt.tprintf("pointLights[%v].constant", i)),
				1.0,
			)
			shader_set_float(
				lighting_shader,
				strings.clone_to_cstring(fmt.tprintf("pointLights[%v].linear", i)),
				0.09,
			)
			shader_set_float(
				lighting_shader,
				strings.clone_to_cstring(fmt.tprintf("pointLights[%v].quadratic", i)),
				0.032,
			)
		}

		shader_set_vec3v(lighting_shader, "spotLight.position", &camera.position)
		shader_set_vec3v(lighting_shader, "spotLight.direction", &camera.front)
		shader_set_vec3(lighting_shader, "spotLight.ambient", 0.0, 0.0, 0.0)
		shader_set_vec3(lighting_shader, "spotLight.diffuse", 1.0, 1.0, 1.0)
		shader_set_vec3(lighting_shader, "spotLight.specular", 1.0, 1.0, 1.0)
		shader_set_float(lighting_shader, "spotLight.constant", 1.0)
		shader_set_float(lighting_shader, "spotLight.linear", 0.09)
		shader_set_float(lighting_shader, "spotLight.quadratic", 0.032)
		shader_set_float(lighting_shader, "spotLight.cutOff", glm.cos_f32(glm.radians_f32(12.5)))
		shader_set_float(
			lighting_shader,
			"spotLight.outerCutOff",
			glm.cos_f32(glm.radians_f32(15.0)),
		)

		projection := glm.mat4Perspective(
			glm.radians(camera.zoom),
			f32(SCR_WIDTH) / f32(SCR_HEIGHT),
			0.1,
			100,
		)
		view := camera_get_view_matrix(&camera)
		shader_set_mat4(lighting_shader, "projection", &projection)
		shader_set_mat4(lighting_shader, "view", &view)

		model := glm.mat4(1.0)
		shader_set_mat4(lighting_shader, "model", &model)

		gl.ActiveTexture(gl.TEXTURE0)
		gl.BindTexture(gl.TEXTURE_2D, diffuse_map)

		gl.ActiveTexture(gl.TEXTURE1)
		gl.BindTexture(gl.TEXTURE_2D, specular_map)

		gl.BindVertexArray(cube_vao)
		// gl.DrawArrays(gl.TRIANGLES, 0, 36)

		for i := 0; i < 10; i += 1 {
			model := glm.mat4(1.0)
			model = model * glm.mat4Translate(cube_positions[i])
			angle: f32 = 20.0 * f32(i)
			model = model * glm.mat4Rotate({1.0, 0.3, 0.5}, glm.radians(angle))
			shader_set_mat4(lighting_shader, "model", &model)
			gl.DrawArrays(gl.TRIANGLES, 0, 36)
		}

		shader_use(light_cube_shader)
		shader_set_mat4(light_cube_shader, "projection", &projection)
		shader_set_mat4(light_cube_shader, "view", &view)

		gl.BindVertexArray(light_cube_vao)
		for i := 0; i < len(point_light_positions); i += 1 {
			model := model * glm.mat4(1.0)
			model = model * glm.mat4Translate(point_light_positions[i])
			model = model * glm.mat4Scale(0.2)
			shader_set_mat4(light_cube_shader, "model", &model)

			gl.DrawArrays(gl.TRIANGLES, 0, 36)
		}

		// shader_use(light_cube_shader)
		// shader_set_mat4(light_cube_shader, "projection", &projection)
		// shader_set_mat4(light_cube_shader, "view", &view)
		// model = model * glm.mat4(1.0)
		// model = model * glm.mat4Translate(light_pos)
		// model = model * glm.mat4Scale(0.2)
		// shader_set_mat4(light_cube_shader, "model", &model)
		//
		// gl.BindVertexArray(light_cube_vao)
		// gl.DrawArrays(gl.TRIANGLES, 0, 36)

		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}

	gl.DeleteVertexArrays(1, &cube_vao)
	gl.DeleteVertexArrays(1, &light_cube_vao)

	gl.DeleteBuffers(1, &VBO)

	gl.DeleteProgram(light_cube_shader)
	gl.DeleteProgram(lighting_shader)
}

process_input :: proc(window: glfw.WindowHandle) {
	if (glfw.GetKey(window, glfw.KEY_ESCAPE) == glfw.PRESS) {
		glfw.SetWindowShouldClose(window, true)
	}

	if glfw.GetKey(window, glfw.KEY_W) == glfw.PRESS {
		camera_process_keyboard(&camera, .FORWARD, delta_time)
	}
	if glfw.GetKey(window, glfw.KEY_S) == glfw.PRESS {
		camera_process_keyboard(&camera, .BACKWARD, delta_time)
	}
	if glfw.GetKey(window, glfw.KEY_A) == glfw.PRESS {
		camera_process_keyboard(&camera, .LEFT, delta_time)
	}
	if glfw.GetKey(window, glfw.KEY_D) == glfw.PRESS {
		camera_process_keyboard(&camera, .RIGHT, delta_time)
	}
}

framebuffer_size_callback :: proc "c" (window: glfw.WindowHandle, width, height: i32) {
	gl.Viewport(0, 0, width, height)
}

mouse_callback :: proc "c" (window: glfw.WindowHandle, xposIn, yposIn: f64) {
	context = runtime.default_context()
	xpos := f32(xposIn)
	ypos := f32(yposIn)

	if first_mouse {
		last_x = xpos
		last_y = ypos
		first_mouse = false
	}

	xoffset := xpos - last_x
	yoffset := last_y - ypos

	last_x = xpos
	last_y = ypos

	camera_process_mouse_movement(&camera, xoffset, yoffset)
}

scroll_callback :: proc "c" (window: glfw.WindowHandle, xoffset, yoffset: f64) {
	context = runtime.default_context()
	camera_process_mouse_scroll(&camera, f32(yoffset))
}
