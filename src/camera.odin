package main

import "core:math"
import glm "core:math/linalg/glsl"

Camera_Movement :: enum {
	FORWARD,
	BACKWARD,
	LEFT,
	RIGHT,
}

YAW :: -90.0
PITCH :: 0.0
SPEED :: 2.5
SENSITIVITY :: 0.005
ZOOM :: 45.0

Camera :: struct {
	position, front, up, right, world_up:    glm.vec3,
	yaw, pitch:                              f32,
	movement_speed, mouse_sensitivity, zoom: f32,
}

camera_new :: proc(
	position: glm.vec3 = {0, 0, 0},
	up: glm.vec3 = {0, 1, 0},
	yaw: f32 = YAW,
	pitch: f32 = PITCH,
) -> Camera {
	c := Camera {
		position          = position,
		world_up          = up,
		yaw               = yaw,
		pitch             = pitch,
		front             = glm.vec3{0, 0, -1},
		movement_speed    = SPEED,
		mouse_sensitivity = SENSITIVITY,
		zoom              = ZOOM,
	}

	camera_update_vectors(&c)

	return c
}

camera_get_view_matrix :: proc(camera: ^Camera) -> glm.mat4 {
	return glm.mat4LookAt(camera.position, camera.position + camera.front, camera.up)
}

camera_process_keyboard :: proc(camera: ^Camera, direction: Camera_Movement, delta_time: f32) {
	velocity := camera.movement_speed * delta_time
	switch (direction) {
	case .FORWARD:
		camera.position += camera.front * velocity
	case .BACKWARD:
		camera.position -= camera.front * velocity
	case .LEFT:
		camera.position -= camera.right * velocity
	case .RIGHT:
		camera.position += camera.right * velocity
	}
}

camera_process_mouse_movement :: proc(
	camera: ^Camera,
	xoffset_, yoffset_: f32,
	constrain_pitch: bool = true,
) {
	xoffset := xoffset_ * camera.mouse_sensitivity
	yoffset := yoffset_ * camera.mouse_sensitivity

	camera.yaw += xoffset_
	camera.pitch += yoffset_

	if constrain_pitch {
		if camera.pitch > 89.0 do camera.pitch = 89.0
		if camera.pitch < -89.0 do camera.pitch = -89.0
	}

	camera_update_vectors(camera)
}

camera_process_mouse_scroll :: proc(camera: ^Camera, yoffset: f32) {
	camera.zoom -= yoffset
	if camera.zoom < 1 do camera.zoom = 1
	if camera.zoom > 45 do camera.zoom = 45
}

camera_update_vectors :: proc(camera: ^Camera) {
	front: glm.vec3
	front.x = math.cos(glm.radians(camera.yaw) * math.cos(glm.radians(camera.pitch)))
	front.y = math.sin(glm.radians(camera.pitch))
	front.z = math.sin(glm.radians(camera.yaw)) * math.cos(glm.radians(camera.pitch))
	camera.front = glm.normalize(front)

	camera.right = glm.normalize(glm.cross(camera.front, camera.world_up))
	camera.up = glm.normalize(glm.cross(camera.right, camera.front))
}
