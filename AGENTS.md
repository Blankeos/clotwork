# Clotwork

A macOS pomodoro timer drawn as liquid blood. Written in Blood (pre-alpha; version pinned in `package.blood`). The liquid is the timer: how full the window is shows the progress.

## Commands

- `just test`: all tests. `blood check`: types only.
- `just run`: builds and opens `build/Clotwork.app`. `just bundle` only builds it.
- `just rehearse`: a minute lasts a second.
- `just film`: records the video and redraws the README's pictures (about 2 minutes).
- `just tag [patch|minor|major]`: bumps the version, updates the changelog, commits, tags and pushes.

Flags of the binary: `--start`, `--rehearse`, `--stats` (frames, GPU time and dropped frames every 5 seconds) and `--shots DIR [W H]` (five stills at any window size, without opening a window). Look at the stills after every change to the liquid.

## Files

- `timer.blood`: sessions and deadlines. No drawing, no system calls.
- `blood.blood`: the shader, in WGSL. `liquid.blood`: its uniforms and the GPU binding.
- `sim.blood`: what moves: drips, splashes, slosh, heartbeat, flood.
- `clot.blood`: the app's state and messages. `face.blood`: the controls over the liquid.
- `sound.blood`: the synthesizer. `desk.blood`: settings, notifications, sound output.
- `main.blood`: the window loop. `film.blood`: recordings.
- `mac/liquid.m`: Metal. `mac/desk.m`: the parts of AppKit that `ui` has no door for.

## Rules

- The time must read at a glance at every level of the pool. `look_tests.blood` checks the contrast.
- Never show a state by colour alone. The title names it.
- Nothing flashes. The heartbeat swells, slowly.
- With Reduce Motion the liquid holds still and only the level and the digits change.
- Paused, hidden or covered: draw nothing.
- Stylized, never gore.
- Lengths are in digit heights, from the middle of the time, y down.
- The shape of the surface exists twice, in the shader and in `Sim.surface`. Change both.

## Blood traps met here

- `ui` ties an encoded frame to the external texture it was made with. Bind a new one and `present` drops the old frame without an error, so call `encode` again after each new picture.
- Blood's own clock stops while the Mac sleeps. Use `Gpu.now()`.
- The shader language has no arrays, matrices or textures, and a budget of 256 loop steps. That is why each drip is a uniform of its own.
- `shader.render_frame` runs on the CPU and is slow. Tests render only a few rows.
- In a struct literal the spread goes last: `Drip { a: 1, ..old }`.
- A new C function must start with `clot_`, or be listed under `symbols` in `package.blood`.
