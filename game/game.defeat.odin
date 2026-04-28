package game

import rl "vendor:raylib"

updateDefeat :: proc(params: ^GameLoopParams, dt: f32) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.BLACK)

	rl.DrawText("Your soul has faded!", 200, 50, UI_H1, rl.RED)

	rl.DrawText("Press W to start", 250, 400, UI_H2, rl.RED)

	if rl.IsKeyPressed(.W) {
		startGame(params)
	}

	rl.EndDrawing()
}
