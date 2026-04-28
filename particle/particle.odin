package particle

import "core:math/rand"
import rl "vendor:raylib"


System :: struct {
	position:  rl.Vector3,
	radius:    f32,
	enabled:   bool,
	particles: [dynamic]Particle,
}

Particle :: struct {
	position: rl.Vector3,
	velocity: rl.Vector3,
	color:    rl.Color,
	life:     f32,
	max_life: f32,
	size:     f32,
}

SYSTEM_RADIUS :: 5

InitSystemParams :: struct {
	position:      rl.Vector3,
	num_particles: int,
	color:         rl.Color,
}

VELOCITY_MIN_UP :: 0.5
VELOCITY_MAX_UP :: 5.0

init_system :: proc(p: InitSystemParams) -> System {
	particles := make([dynamic]Particle)
	different_particles_num := p.num_particles / 5
	velocity: rl.Vector3
	reserve(&particles, p.num_particles)
	for i in 0 ..< p.num_particles {
		if i <= different_particles_num {
			velocity = {
				rand.float32_range(-1.0, 1.0),
				rand.float32_range(-1.0, 1.0),
				rand.float32_range(-1.0, 1.0),
			}
		} else {
			velocity = {
				rand.float32_range(-1.0, 1.0),
				rand.float32_range(VELOCITY_MIN_UP, VELOCITY_MAX_UP),
				rand.float32_range(-1.0, 1.0),
			}
		}
		life := rand.float32_range(1.0, 3.0)
		p := Particle {
			position = p.position,
			velocity = velocity,
			color    = p.color,
			life     = life,
			max_life = life,
			size     = rand.float32_range(0.1, 0.3),
		}
		append(&particles, p)
	}
	return {p.position, SYSTEM_RADIUS, true, particles}
}

update :: proc(system: ^System, dt: f32) {
	for &p in system.particles {
		if p.life > 0 {
			p.position += p.velocity * dt
			p.life -= dt
			p.color.a = u8(255 * (p.life / p.max_life))
		} else {
			p.position = system.position
			p.life = p.max_life
			p.color.a = 255
		}
	}
}

cleanup_systems :: proc(systems: [dynamic]System) {
	for s in systems {
		delete(s.particles)
	}
	delete(systems)
}
