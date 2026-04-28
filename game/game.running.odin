package game

import "../particle"
import "core:fmt"
import rl "vendor:raylib"
import "vendor:raylib/rlgl"

updateRun :: proc(params: ^GameLoopParams, dt: f32) {
	//// CONTROL ////
	dir := params.camera.target - params.camera.position
	forward := rl.Vector3Normalize(dir)
	move_step := forward * PLAYER_SPEED * dt

	if rl.IsKeyDown(.LEFT_SHIFT) {
		// move_step *= 5
	}
	if rl.IsKeyDown(.W) {
		params.camera.position += move_step
		params.camera.target += move_step
	}
	mouse_delta := rl.GetMouseDelta()
	rotation := rl.Vector3{mouse_delta.x * MOUSE_SENSITIVITY, mouse_delta.y * MOUSE_SENSITIVITY, 0}

	rl.UpdateCameraPro(&params.camera, {0, 0, 0}, rotation, 0)

	//// UPDATE //////
	v.my_life -= dt
	if v.my_life <= 0 {
		v.game_state = .DEFEAT
	}

	for &system in v.lights {
		// do not update particles that far away
		if rl.Vector3Distance(params^.camera.position, system.position) > CAMERA_MAX_VIEW {
			continue
		}
		// hit the light
		if system.enabled &&
		   rl.Vector3Distance(params^.camera.position, system.position) < system.radius {
			v.lights_number += 1
			v.my_life = MAX_LIFE
			system.enabled = false
			clear(&system.particles)
			rl.PlaySound(params.fx_hit)
			continue
		}
		particle.update(&system, dt)
	}
	// hit the red (finish) light
	if v.finish_light.enabled &&
	   rl.Vector3Distance(params^.camera.position, v.finish_light.position) <
		   v.finish_light.radius {
		v.lights_number += 3
		v.game_state = .FINISH
		v.finish_light.enabled = false
		rl.PlaySound(params.fx_hit)
	}
	particle.update(&v.finish_light, dt)

	//// DRAW ///////
	rl.BeginDrawing()
	rl.ClearBackground(rl.BLACK)

	rl.BeginMode3D(params^.camera)
	// rl.DrawGrid(100, 5)

	rlgl.DisableDepthMask()
	rl.BeginBlendMode(.ADDITIVE)
	for &system in v.lights {
		if rl.Vector3Distance(params^.camera.position, system.position) > CAMERA_MAX_VIEW {
			continue
		}
		for p in system.particles {
			if p.life > 0 {
				rl.DrawBillboard(params^.camera, params^.circle_tex, p.position, p.size, p.color)
			}
		}
	}
	for p in v.finish_light.particles {
		if p.life > 0 {
			rl.DrawBillboard(params.camera, params.circle_tex, p.position, p.size, p.color)
		}
	}
	rl.EndBlendMode()
	rlgl.EnableDepthMask()


	rl.EndMode3D()

	///// GUI /////
	// rl.DrawFPS(10, 50)
	label := fmt.ctprintf("lights: %v", v.lights_number)
	rl.DrawText(label, 250, 5, 30, rl.RED)
	rl.DrawRectangle(10, 5, i32(200 * (v.my_life / MAX_LIFE)), 30, rl.RED)
	rl.DrawRectangleLinesEx({10, 5, 200, 30}, 5.0, rl.MAROON)

	rl.EndDrawing()
}
