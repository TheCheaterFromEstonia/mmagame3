# Cagebound

A small, asset-free 2D MMA prototype built with Godot 4. Open `project.godot` in Godot 4 and run the project. The main menu offers Career, Exhibition, Settings, and Quit.

The FPS counter appears at the top-right and the build version at the bottom-right. Bump `application/config/version` in `project.godot` for every gameplay or presentation revision.

See [CHANGELOG.md](CHANGELOG.md) for version history.

## Play

- Career: train for $50 per session, choose an unlocked promotion, and build a record. Harbor Fight League is the debut circuit; two wins open Northstar Combat, and five wins unlock the Apex Championship. Each promotion has a different opponent, purse, and story/news coverage.
- Exhibition: jump into a quick fight against one of three opponents. Exhibition results do not affect career record or cash.
- Career record, cash, attributes, promotion choice, and latest headline save locally between runs.
- Settings: toggle fullscreen, impact camera shake, and the FPS counter. Settings save locally.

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

Mouse strikes work during bouts: left click jabs and right click throws a cross. The fight prototype stays on one horizontal movement line. Evade telegraphed hands and kicks; guarding reduces damage but drains stamina. Punches and kicks have different ranges, stamina costs, wind-ups, and recovery, so powerful attacks are riskier to throw. Fighters accelerate and recoil on impact; clean hits produce hit-stun, damage callouts, particles, and brief hit-stop. Technique and power improve strikes; conditioning increases stamina capacity and recovery.

This is an early prototype: it has one arena, simple opponent behavior, and no ground game or animation/audio assets yet.
