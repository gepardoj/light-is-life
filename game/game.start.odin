package game

import p "../particle"
import "core:fmt"
import "core:math"
import "core:math/rand"
import rl "vendor:raylib"

startGame :: proc(params: ^GameLoopParams) {

	p.cleanup_systems(v.lights)
	delete(v.finish_light.particles)

	fmt.println("CLEANUP AT START COMPLETED")

	params.camera.position = CAMERA_POSITION
	params.camera.target = CAMERA_TARGET

	v.game_state = .RUNNING
	v.lights_number = 0
	v.my_life = MAX_LIFE
	v.lights = initLights()
	finish_pos, finish_light := initFinishLight()
	v.finish_light = finish_light
	appendLightsInPath(finish_pos)

}

initLights :: proc() -> [dynamic]p.System {
	//// Lights around
	lights := make([dynamic]p.System)
	for i in 1 ..= LIGHTS_NUM {
		particles := p.init_system(
			{
				{
					rand.float32_range(-DISTANCE_TO_FINISH_MAX, DISTANCE_TO_FINISH_MAX),
					rand.float32_range(-DISTANCE_TO_FINISH_MAX, DISTANCE_TO_FINISH_MAX),
					rand.float32_range(-DISTANCE_TO_FINISH_MAX, DISTANCE_TO_FINISH_MAX),
				},
				100,
				LIGHT_COLOR,
			},
		)
		append(&lights, particles)
	}
	return lights
}

initFinishLight :: proc() -> (rl.Vector3, p.System) {
	//// Finish Light
	x_sign := rand.choice([]int{-1, 1})
	x := x_sign * rand.int_range(DISTANCE_TO_FINISH_MIN, DISTANCE_TO_FINISH_MAX)
	y := rand.int_range(DISTANCE_TO_FINISH_Y_MIN, DISTANCE_TO_FINISH_Y_MAX)
	z_sign := rand.choice([]int{-1, 1})
	z := z_sign * rand.int_range(DISTANCE_TO_FINISH_MIN, DISTANCE_TO_FINISH_MAX)
	finish_pos := rl.Vector3{f32(x), f32(y), f32(z)}
	finish_light := p.init_system({finish_pos, 1000, FINISH_LIGHT})
	return finish_pos, finish_light
}

appendLightsInPath :: proc(finish_pos: rl.Vector3) {
	//// Lights in path
	lights_in_path_num := int(rl.Vector3Length(finish_pos)) / STEP
	lights_in_path := make([dynamic]p.System)
	for i in 1 ..< lights_in_path_num {
		t := f32(i) / f32(lights_in_path_num) // 0..1
		bump := math.sin(t * math.PI) * 2 // 0..2..0,5
		if i == lights_in_path_num - 1 {
			bump = 0.9 // hack to make the last light in the path to be near the Finish Light
		}
		particles := p.init_system(
			{
				{
					finish_pos.x * (f32(i) / f32(lights_in_path_num)),
					finish_pos.y * bump,
					finish_pos.z * (f32(i) / f32(lights_in_path_num)),
				},
				100,
				LIGHT_IN_PATH_COLOR,
			},
		)
		append(&v.lights, particles)
	}
}


updateStart :: proc(params: ^GameLoopParams, dt: f32) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.BLACK)

	OFF :: 0

	rl.DrawText("Goal: find the red light", OFF + 150, OFF + 50, UI_H1, rl.RED)

	rl.DrawText("Fly forward", OFF + 160, OFF + 150, UI_H3, rl.RED)
	rl.DrawRectangleLinesEx({OFF + 203, OFF + 200, 50, 50}, 3, rl.MAROON) // W
	rl.DrawText("W", OFF + 218, OFF + 213, UI_H2, rl.RED)
	rl.DrawRectangleLinesEx({OFF + 150, OFF + 253, 50, 50}, 3, rl.MAROON) // A
	rl.DrawRectangleLinesEx({OFF + 203, OFF + 253, 50, 50}, 3, rl.MAROON) // S
	rl.DrawRectangleLinesEx({OFF + 256, OFF + 253, 50, 50}, 3, rl.MAROON) // D

	OFF_M :: 25
	rl.DrawText("Look around", OFF + 490, OFF + 150, UI_H3, rl.RED)
	rl.DrawRectangleRoundedLinesEx(
		{OFF + OFF_M + 500, OFF + OFF_M + 175, 50, 100},
		5.0,
		5,
		3,
		rl.MAROON,
	)
	rl.DrawLineEx(
		{OFF + OFF_M + 525, OFF + OFF_M + 176},
		{OFF + OFF_M + 525, OFF + OFF_M + 195},
		3,
		rl.MAROON,
	)

	rl.DrawText("Press W to start", 250, 400, UI_H2, rl.RED)

	if rl.IsKeyPressed(.W) {
		startGame(params)
	}

	rl.EndDrawing()
}
