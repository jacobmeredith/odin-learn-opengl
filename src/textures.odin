package main

import "core:c"
import "core:image"
import "core:os"

import gl "vendor:OpenGL"
import stbi "vendor:stb/image"

texture_load :: proc(path: cstring) -> (u32, bool) {
	texture_id: u32
	gl.GenTextures(1, &texture_id)

	width, height, nr_components: c.int
	data := stbi.load(path, &width, &height, &nr_components, 0)

	if data == nil {
		stbi.image_free(data)
		return 0, false
	}

	format: i32
	switch (nr_components) {
	case 1:
		format = gl.RED
	case 3:
		format = gl.RGB
	case 4:
		format = gl.RGBA
	}

	gl.BindTexture(gl.TEXTURE_2D, texture_id)
	gl.TexImage2D(gl.TEXTURE_2D, 0, format, width, height, 0, u32(format), gl.UNSIGNED_BYTE, data)
	gl.GenerateMipmap(gl.TEXTURE_2D)

	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.REPEAT)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.REPEAT)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR_MIPMAP_LINEAR)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)

	stbi.image_free(data)

	return texture_id, true
}
