package game


import "core:fmt"
import rl "vendor:raylib"


updateFinish :: proc(params: ^GameLoopParams, dt: f32) {

	if rl.IsKeyPressed(.W) {
		startGame(params)
	}

	rl.BeginDrawing()
	rl.ClearBackground(rl.BLACK)

	title: cstring
	x: i32
	if v.lights_number >= 60 {
		title = fmt.caprintf("Your soul is so bright, the others follow you!")
		x = 75
	} else if v.lights_number >= 40 {
		title = fmt.ctprintf("Your soul has ascended!")
		x = 200
	} else if v.lights_number >= 20 {
		title = fmt.ctprintf("Your soul glows with purpose")
		x = 200
	} else {
		title = fmt.ctprintf("The red light was found, but the soul is dim")
		x = 80
	}
	rl.DrawText(title, x, 50, UI_H2, rl.RED)

	label_light_total := fmt.ctprintf("Lights collected: %v", v.lights_number)
	rl.DrawText(label_light_total, 250, 200, UI_H2, rl.RED)

	rl.DrawText("Press W to start", 250, 400, UI_H2, rl.RED)

	rl.EndDrawing()
}
