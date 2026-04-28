package main

import "core:fmt"
import "core:thread"
import "core:time"
import "game"
import "particle"
import rl "vendor:raylib"
import "vendor:raylib/rlgl"

AudioContext :: struct {
	music:   rl.Music,
	enabled: bool,
}


main :: proc() {

	rl.InitWindow(800, 600, "Light is a life!")
	defer rl.CloseWindow()

	rl.InitAudioDevice()
	defer rl.CloseAudioDevice()
	fx_hit := rl.LoadSound("assets/hit.mp3")
	defer rl.UnloadSound(fx_hit)

	music := rl.LoadMusicStream("assets/background.mp3")
	defer rl.UnloadMusicStream(music)
	rl.PlayMusicStream(music)

	// background music in another thread
	music_ctx := new(AudioContext)
	music_ctx.music = music
	music_ctx.enabled = true
	music_thread := thread.create(audio_thread_proc)
	music_thread.data = music_ctx
	thread.start(music_thread)

	circle_tex := rl.LoadTexture("assets/circle-particle.png")
	defer rl.UnloadTexture(circle_tex)

	camera: rl.Camera3D
	camera.up = rl.Vector3{0, 1, 0}
	camera.fovy = 45.0
	camera.projection = .PERSPECTIVE
	rlgl.SetClipPlanes(0.1, game.CAMERA_MAX_VIEW)

	rl.DisableCursor()
	rl.SetTargetFPS(60)

	rotationAngle: f32 = 0.0
	particlePos := rl.Vector3{}

	params: game.GameLoopParams = {
		camera     = camera,
		circle_tex = circle_tex,
		fx_hit     = fx_hit,
	}

	for !rl.WindowShouldClose() {
		dt := rl.GetFrameTime()
		game.updateGameLoop(&params, dt)
	}

	fmt.println("CLEANUP")
	particle.cleanup_systems(game.v.lights)
	delete(game.v.finish_light.particles)
	// free music thread
	music_ctx.enabled = false
	thread.join(music_thread)
	thread.destroy(music_thread)
	free(music_ctx)
}

audio_thread_proc :: proc(t: ^thread.Thread) {
	ctx := (^AudioContext)(t.data)
	for ctx.enabled {
		rl.UpdateMusicStream(ctx.music)
		time.sleep(10 * time.Millisecond)
	}
}
