# Cagebound

A small, asset-free 2D MMA prototype built with Godot 4. Open `project.godot` in Godot 4 and run the project. The main menu offers Career, Exhibition, Settings, and Quit.

The FPS counter appears at the top-right and the build version at the bottom-right. Bump `application/config/version` in `project.godot` for every gameplay or presentation revision.

See [CHANGELOG.md](CHANGELOG.md) for version history.

## Play

- Career: train for $50 per session, choose an unlocked promotion, and build a record. Harbor Fight League is the debut circuit; two wins open Northstar Combat, and five wins unlock the Apex Championship. Each promotion has a different opponent, purse, and story/news coverage.
- Exhibition: jump into a quick fight against one of three opponents. Exhibition results do not affect career record or cash.
- AI vs AI: watch two adaptive fighters spar. This showcase does not affect career record or cash.
- Career record, cash, attributes, promotion choice, and latest headline save locally between runs.
- Settings: toggle fullscreen, impact camera shake, FPS counter, and synthesized fight sound effects. Settings save locally.

### Keyboard

| Input | Action |
| --- | --- |
| A / D or left / right arrows | Move horizontally |
| J | Jab |
| K | Cross |
| Left mouse button | Jab |
| Right mouse button | Cross |
| I | Teep kick |
| O | Round kick |
| Hold L | Guard |
| Esc | Pause / resume bout, or return to the main menu |

Mouse strikes work during player-controlled bouts: left click jabs and right click throws a cross. The fight prototype stays on one horizontal movement line. Evade telegraphed hands and kicks; guarding reduces damage but drains stamina. Punches and kicks have different ranges, stamina costs, wind-ups, and recovery, so powerful attacks are riskier to throw. Fighters accelerate and recoil on impact; smooth wind-up, extension, and recovery poses accompany hit-stun, damage callouts, impact particles, synthesized sound effects, and brief hit-stop. Technique and power improve strikes; conditioning increases stamina capacity and recovery.

The presentation uses an original red, black, and white fight-night style. This is an early prototype: it has one arena, simple opponent behavior, no ground game, and procedural rather than recorded audio.
