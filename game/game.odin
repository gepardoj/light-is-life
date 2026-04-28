package game

import p "../particle"
import "core:fmt"
import rl "vendor:raylib"

UI_H1 :: 40
UI_H2 :: 30
UI_H3 :: 20

CAMERA_POSITION :: rl.Vector3{}
CAMERA_TARGET :: rl.Vector3{10, 0, 0}

PLAYER_SPEED :: 30
MOUSE_SENSITIVITY :: 0.2
MAX_LIFE :: 7.5

DISTANCE_TO_FINISH_MIN :: 600
DISTANCE_TO_FINISH_MAX :: 800
DISTANCE_TO_FINISH_Y_MIN :: -300
DISTANCE_TO_FINISH_Y_MAX :: 300

STEP :: 75
LIGHTS_NUM :: 2000

LIGHT_COLOR :: rl.WHITE
LIGHT_IN_PATH_COLOR :: rl.Color{255, 200, 200, 255}
FINISH_LIGHT :: rl.RED

CAMERA_MAX_VIEW :: 500

GAME_STATE :: enum {
	START,
	RUNNING,
	DEFEAT,
	FINISH,
}

Vars :: struct {
	lights:        [dynamic]p.System,
	finish_light:  p.System,
	game_state:    GAME_STATE,
	lights_number: int,
	my_life:       f32,
}


v: Vars = {
	lights_number = 0,
	my_life       = MAX_LIFE,
	game_state    = .START,
}

GameLoopParams :: struct {
	camera:     rl.Camera,
	circle_tex: rl.Texture,
	fx_hit:     rl.Sound,
}

updateGameLoop :: proc(params: ^GameLoopParams, dt: f32) {
	// fmt.printf("LOOP: %v\n", v.game_state)
	switch v.game_state {
	case .START:
		updateStart(params, dt)
	case .RUNNING:
		updateRun(params, dt)
	case .DEFEAT:
		updateDefeat(params, dt)
	case .FINISH:
		updateFinish(params, dt)
	}
}
