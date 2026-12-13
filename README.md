# Cagebound

A small, asset-free 2D MMA prototype built with Godot 4. Open `project.godot` in Godot 4 and run the project. The main menu offers Career, Exhibition, AI vs AI, Settings, and Quit.

The FPS counter appears at the top-right and the build version at the bottom-right. Bump `application/config/version` in `project.godot` for every gameplay or presentation revision.

See [CHANGELOG.md](CHANGELOG.md) for version history.

## Play

- Career: train for $50 per session, choose an unlocked promotion, and build a record. Harbor Fight League is the debut circuit; two wins open Northstar Combat, and five wins unlock the Apex Championship. Each promotion has a different opponent, purse, and story/news coverage.
- Exhibition: jump into a quick fight against one of three opponents. Exhibition results do not affect career record or cash.
- AI vs AI: watch two adaptive fighters spar. This showcase does not affect career record or cash.
- Career record, cash, attributes, promotion choice, and latest headline save locally between runs.
- Settings: toggle fullscreen, impact camera shake, FPS counter, and synthesized fight sound effects. Settings save locally.

### Controls

| Input | Action |
| --- | --- |
| A / D | Move horizontally |
| Q | Left hook |
| E | Right hook |
| Left mouse button | Jab |
| Right mouse button | Cross |
| R | Front kick |
| F | Rear kick |
| Hold W | Block |
| Esc | Pause / resume bout, or return to the main menu |

Every bout is three one-minute rounds with short corner breaks. Left and right hooks, jab, cross, front kick, and rear kick have distinct ranges, wind-ups, stamina costs, and recovery. Blocks reduce damage but drain stamina; clean reads and counters matter more than attack volume. Fighters accelerate and recoil on impact; smooth strike poses, hit-stun, qualitative strike feedback, visible facial cuts and swelling, impact particles, synthesized sound effects, and brief hit-stop sell the action. Technique and power improve strikes; conditioning increases stamina capacity and recovery.

The presentation uses an original red, black, and white fight-night style, with a chain-link octagon and layered side-on guards. This is an early prototype: it has one arena, simple opponent behavior, no ground game, and procedural rather than recorded audio.
