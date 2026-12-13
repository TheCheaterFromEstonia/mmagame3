# Cagebound: MMA Career

A small, asset-free 2D MMA career prototype built with Godot 4. Open `project.godot` in Godot 4 and run the project.

## Play

- Train at camp: each session costs $50 and increases one attribute (cap 10).
- Start a bout against Leo Varga. Move around the cage, close the distance, and win by KO or by having more health when time expires.
- A win pays $180, a loss pays $80, and an even decision is a draw worth $100. Use the purse to prepare for the next bout.
- Career record, cash, and attributes are saved locally between runs.

### Keyboard

| Input | Action |
| --- | --- |
| WASD or arrow keys | Move |
| J | Jab |
| K | Heavy strike |
| Hold L | Guard |

Use movement to evade Leo's telegraphed attacks; guarding reduces damage but drains stamina. Strikes cost stamina, have recovery, and can be punished when they miss. A well-timed strike during Leo's wind-up deals bonus counter damage. Technique and power improve strikes; conditioning increases stamina capacity and recovery.

This is a prototype: it has one opponent and one arena, simple opponent behavior, and no animation/audio assets.
