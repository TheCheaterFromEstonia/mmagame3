# Cagebound

A small, asset-free 2D MMA prototype built with Godot 4. Open `project.godot` in Godot 4 and run the project. The main menu offers Career, Exhibition, AI vs AI, Settings, and Quit.

The FPS counter appears at the top-right and the build version at the bottom-right. Bump `application/config/version` in `project.godot` for every gameplay or presentation revision.

See [CHANGELOG.md](CHANGELOG.md) for version history.

## Play

- Career: train for $50 per session, choose an unlocked promotion, and build a record. Harbor Fight League is the debut circuit; two wins open Northstar Combat, and five wins unlock the Apex Championship. Each promotion has a different opponent, purse, and story/news coverage.
- Exhibition: jump into a quick fight against one of three opponents. Exhibition results do not affect career record or cash.
- AI vs AI: watch two adaptive fighters spar. This showcase does not affect career record or cash.
- Career record, cash, attributes, promotion choice, and latest headline save locally between runs.
- Settings: toggle fullscreen, impact camera shake, FPS counter, synthesized fight sound effects, and the optional hitbox overlay. Settings save locally.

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

Every bout is three one-minute rounds with short corner breaks. Left and right hooks, jab, cross, front kick, and rear kick have distinct wind-ups, stamina costs, and recovery. The jab is a low-damage range tool; the rear cross chambers at the chin and drives forward on a smoother arc. Stamina regeneration waits 0.7 seconds after each strike; holding block drains 12 stamina per second, with an additional cost when a strike is blocked. At zero stamina, the guard stays exhausted until stamina recovers to 20. Both fighters' stamina is shown in the fight HUD, and both slowly regenerate health at 0.1 HP per second, up to 100. Attacks resolve against the animated fist or foot and the opponent's head/torso hurtboxes; enable **SHOW HITBOXES** in Settings to inspect those shapes. Clean counter hooks and crosses can rock a fighter for 2-4 seconds; a rocked player cannot guard, and a rocked opponent slows and pauses attacks. Fighters have visible feet and varied skin tones, hair colors, and haircuts; an existing cut can produce a brief blood splash on punch impact and round droplet-shaped mat stains that merge into larger puddles. Knockouts use an articulated, settling fall with results shown after about five seconds; press Space or click to skip early.

Scheduled bouts are scored round by round by three judge cards using a 10-point-must-inspired striking model: effective clean strikes and damage lead, while clean counters and rocked moments add impact evidence. Unblocked hits count as significant strikes; attempts and blocks are shown separately, and blocks do not earn scoring credit. The decision is the judges' majority, not the remaining health bars. This prototype has no grappling, so it only approximates the striking portion of MMA judging. The model follows the ABC's emphasis on effective offense and damage; aggression and fighting-area control are not used to outweigh effective striking.

The presentation uses an original red, black, and white fight-night style, with a chain-link octagon, a shadowed crowd, and layered side-on guards. The fight HUD uses corner-specific fighter cards and a lower-center round clock; layered voice-like cheers and claps swell on impactful strikes. Fighters are drawn procedurally shirtless, with shorts colors randomized per bout, more balanced torso-to-leg proportions, fingerless gloves with exposed fingers at rest, and added facial and muscle details, rather than imported sprites. Opponents pursue more consistently, vary their punches and kicks, sometimes backstep, and telegraph a two-second blitz every 20-40 seconds. This is an early prototype: it has one arena, no ground game, and procedural rather than recorded audio.

### Judging references

- [ABC MMA Officials Handbook](https://www.abcboxing.com/wp-content/uploads/2025/02/ABC-MMA-Officials-Handbook.pdf)
- [ABC July 2025 MMA scoring-criteria clarification](https://www.abcboxing.com/wp-content/uploads/2025/08/ABC-MMA-Scoring-Criteira-Clarification-7.2025.pdf)
