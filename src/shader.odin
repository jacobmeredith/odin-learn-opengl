package main

import glm "core:math/linalg/glsl"
import gl "vendor:OpenGL"

shader_create :: proc(vertex_source, fragment_source: string) -> (u32, bool) {
	return gl.load_shaders_source(vertex_source, fragment_source)
}

shader_use :: proc(shader: u32) {
	gl.UseProgram(shader)
}

shader_set_bool :: proc(shader: u32, name: cstring, value: bool) {
	gl.Uniform1i(gl.GetUniformLocation(shader, name), i32(value))
}

shader_set_int :: proc(shader: u32, name: cstring, value: i32) {
	gl.Uniform1i(gl.GetUniformLocation(shader, name), value)
}

shader_set_float :: proc(shader: u32, name: cstring, value: f32) {
	gl.Uniform1f(gl.GetUniformLocation(shader, name), value)
}

shader_set_vec2v :: proc(shader: u32, name: cstring, value: ^glm.vec2) {
	gl.Uniform2fv(gl.GetUniformLocation(shader, name), 1, &value[0])
}

shader_set_vec2 :: proc(shader: u32, name: cstring, x, y: f32) {
	gl.Uniform2f(gl.GetUniformLocation(shader, name), x, y)
}

shader_set_vec3v :: proc(shader: u32, name: cstring, value: ^glm.vec3) {
	gl.Uniform3fv(gl.GetUniformLocation(shader, name), 1, &value[0])
}

shader_set_vec3 :: proc(shader: u32, name: cstring, x, y, z: f32) {
	gl.Uniform3f(gl.GetUniformLocation(shader, name), x, y, z)
}

shader_set_vec4v :: proc(shader: u32, name: cstring, value: ^glm.vec4) {
	gl.Uniform4fv(gl.GetUniformLocation(shader, name), 1, &value[0])
}

shader_set_vec4 :: proc(shader: u32, name: cstring, x, y, z, w: f32) {
	gl.Uniform4f(gl.GetUniformLocation(shader, name), x, y, z, w)
}

shader_set_mat2 :: proc(shader: u32, name: cstring, value: ^glm.mat2) {
	gl.UniformMatrix2fv(gl.GetUniformLocation(shader, name), 1, gl.FALSE, &value[0, 0])
}

shader_set_mat3 :: proc(shader: u32, name: cstring, value: ^glm.mat3) {
	gl.UniformMatrix3fv(gl.GetUniformLocation(shader, name), 1, gl.FALSE, &value[0, 0])
}

shader_set_mat4 :: proc(shader: u32, name: cstring, value: ^glm.mat4) {
	gl.UniformMatrix4fv(gl.GetUniformLocation(shader, name), 1, gl.FALSE, &value[0, 0])
}
