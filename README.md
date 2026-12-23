# STEEL FRONT · Operation Iron Valley

Standalone Linux and Windows x86-64 builds with offline matches and LAN Duel. See [connection instructions](builds/CONNECT.txt). Run builds/game.exe on Windows or builds/game.x86_64 on Linux. No editor needed for either build.

## Launch

Run `./play.sh` from this directory. Use `./play.sh --editor` to edit or `./play.sh --fullscreen` to play fullscreen. The launcher first checks the local portable editor under .tools, then godot4 and godot on PATH. On a new machine install the standard Linux x86-64 build from the [Godot 4.4.1 archive](https://godotengine.org/download/archive/4.4.1-stable/), unzip, make the executable runnable, and import project.godot. Press F6 with scenes/front.tscn open or F5 from the project. The level is generated at runtime.

## Mission

Choose Team Deathmatch to join 0–8 blue bots against 1–8 red bots. Click Friendly Bots and Enemy Bots to cycle each count. Choose Iron Valley, Port Meridian, Frost Mill, Amber Crossing or Slate Works. The cottages in Iron Valley and Amber Crossing have open doorways on both ends. Play continues until you restart or leave. Everyone respawns after three seconds with brief protection. Your highest single-match kill count is saved locally in user://arena.cfg.

You start with Sable and earn 100 points per personal kill. The animated multiplier counts consecutive eliminations in one life, not bonus currency. Press B to unlock Swift (300), Onyx (500), Tern (700), Vista (900), Cobalt (1100), Atlas (1400) or Eclipse (1800). Pulse bombs cost 200 each, with a limit of three carried. Purchases survive respawns and reset when you restart or leave. Spending never lowers your ranking. Esc shows the full standings and highlights the most kills, using fewer deaths to break ties. Tied leaders share MVP.

Choose Campaign to advance from Checkpoint to Relay and North Post. Clear the current guards, then hold E within 3.5 m of the marker for two seconds. Each capture restores health and ammunition. Death ends the mission.

| Input | Action |
| --- | --- |
| WASD / mouse | Move / look |
| Shift / Ctrl / Space | Sprint / crouch / jump |
| Left / right mouse | Fire / focus |
| R / E | Reload / interact |
| 1–8 | Switch between unlocked guns (all available in Campaign) |
| Q / G | Cycle / throw a purchased Pulse, Echo or Nova in Deathmatch |
| B | Pause for the buy menu or resume Deathmatch |
| Tab | Hold for team standings |
| Esc | Pause or resume; show Deathmatch rankings |

Settings → Show FPS toggles a live counter. Presets cycle through Low, Balanced and High (67%, 84%, 100% render scale; 35, 60, 85 m shadow distance). High uses SSAO and both upper presets use TAA. Audio cycles in 10% increments. Settings last for the session.

## Development

scenes/front.tscn boots front.gd, which owns the round and pause lifecycle. world/ creates the terrain collision mesh, batched foliage and checkpoint. actors/ handles movement, guard state and the fictional Sable. models/kit.gd provides common geometry. materials/ contains spatial shaders. ui/ draws menus and HUD; audio/ synthesizes the sound bank.

The playable perimeter is about 64 × 128 m with hills extending beyond. Soldiers have articulated procedural animations, hit particles and animated falls. All art and sound are original procedural stand-ins. No external art packs are included. The local Godot executable is an unmodified development tool from godotengine/godot-builds, release 4.4.1-stable ([engine license](https://godotengine.org/license/)).

Deathmatch bots use a shared navigation grid, varied patrol destinations and temporary cover. Some opponents are veterans. The grid covers the main battle lanes; bots may still snag on narrow openings. Campaign guards retain local patrols. The graphics are procedural, not photorealistic. Short 1080p V-Sync runs are not sustained performance benchmarks.
