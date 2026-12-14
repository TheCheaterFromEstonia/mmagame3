# Changelog

Notable changes to the Cagebound prototype.

## 0.0.9

### Changed

- Separated the guard: the rear glove rests under the chin while the lead hand stays forward; blocking brings both back in.
- Kept the support leg visible during kicks and removed the heavy dark outline from the striking leg.
- Enlarged fighters modestly and added more clothing, glove, and limb shading details.
- Replaced the isolated dots above the cage with a readable shadowed audience silhouette.
- Added an original corner-card fight HUD and a lower-center round clock.
- Reworked the crowd sound with layered pitch-varying cheers and scattered claps.
- Increased red-corner activity in AI showcases with stronger pursuit and more frequent attacks.
- Matched strike contact to the animated fists/feet and head/torso hurtboxes; added a persistent hitbox-visibility setting.
- Added opponent stamina display and reduced strike damage for both fighters.
- Reduced guard drain, extended post-strike stamina recovery delay to 0.7 seconds, and added a 2-4 second rocked state after clean counter hooks/crosses.
- Added slow 0.1 HP/second recovery for both fighters and a guard-exhaustion lockout until stamina recovers to 20.
- Added three round-by-round judge cards, decision scoring based on effective striking and damage, and end-of-fight significant-strike/block statistics.
- Added cut-triggered punch splashes and round droplet-shaped mat stains for already-cut fighters; corrected planted-foot placement and randomized skin tones, hair colors, and hairstyles.
- Replaced female-coded roster names with male names and a generic player label.
- Increased opponent attack frequency and pursuit so it engages outside point-blank range.
- Reworked the rear cross chamber and extension for cleaner motion and better contact; reduced jab damage by 40%.
- Drew fighters shirtless with randomized shorts colors, more defined torso shading, and additional facial features.
- Expanded opponent strike selection to all punches and kicks, added occasional backsteps, and added a telegraphed two-second blitz every 20-40 seconds.
- Reduced the limb outlines and added a restrained head contour for a more consistent fighter style.
- Added fingerless MMA glove shapes with shorter exposed fingers at rest and closed striking/blocking poses; rebalanced torso-to-leg proportions and refined muscle contours.
- Reworked knockout falls around constrained joints with ground and body-part collision; removed the referee, added a five-second pre-result screenshot window, retained the Space/click skip, and merged nearby blood drops into larger puddles.
- Added delayed, stamina-limited opponent guard reactions; placed blood effects at actual head impacts, aligned KO facial details with the fallen head, removed visible joint beads, and increased front-kick pushback.
- Reworked knockout impulses to carry the fighter away from the strike with a braced, more rigid fall and controlled head recoil on clean face punches.
- Added center-seeking movement and a close-in, strike, then retreat rhythm for both AI fighters; standardized guard timing and added a fixed recovery after blocks to prevent repeated block chains.
- Wrapped the fight-week notes explicitly to keep copy inside the main-menu panel.
- Updated the displayed build version to `v0.0.9`.

## 0.0.8

### Added

- Subtle facial cuts and swelling that build during a bout and clear when the next bout begins.
- A chain-link octagon fence in place of horizontal ring ropes.

### Changed

- Kept both hands raised in a side-on guard, layered the lead glove in front, and brought both arms toward the head while blocking.
- Removed numeric damage callouts in favor of clean-hit, counter, block, and whiff feedback.
- Increased the kick-heavy showcase opponent's engagement, including a stronger response to opponents' attacks.
- Allowed long career and fight-week notes to wrap instead of clipping to an ellipsis.
- Updated the displayed build version to `v0.0.8`.

## 0.0.7

### Changed

- Set player controls to A/D movement, Q/E hooks, left/right mouse jab/cross, R/F front/rear kicks, and hold W to block.
- Made bouts three one-minute rounds with short corner breaks.
- Slowed the pace and lowered strike damage so clean reads and counters matter more than attack volume.
- Tightened combat-control hints, restrained UI labels to their panels, and added a fight-card accent and a more visible fighter backdrop.
- Updated the displayed build version to `v0.0.7`.

## 0.0.6

### Added

- AI vs AI fight showcase with no effect on career records or cash.
- Procedurally synthesized jab, cross, kick, impact, and block sounds, with a saved sound-effects setting.
- Smooth eased punch extension and staged kick chamber, strike, and retraction poses.

### Changed

- Mouse jab and cross input is handled consistently during player-controlled fights.
- Opponent pressure is less constant, with more spacing, pauses, retreating, and readable attack wind-ups.
- Reworked the menus, career desk, arena, fighters, and hit feedback in an original red/black/white fight-night palette.
- Updated the displayed build version to `v0.0.6`.

## 0.0.5

### Added

- Left-click jab and right-click cross controls during bouts.

### Changed

- Renamed the heavy straight to a cross and updated keyboard, menu, and in-game control hints.
- Updated the displayed build version to `v0.0.5`.

## 0.0.4

### Added

- Main menu with Career and Exhibition modes, a pause screen, and settings for fullscreen, impact shake, and FPS visibility.
- Teep and round kicks with different range, stamina cost, wind-up, and recovery.
- Three career promotions with unlock milestones, new opponents, purses, story updates, and fight news.

### Changed

- Fighter movement is constrained to one horizontal line.
- Build label now displays `application/config/version` (`v0.0.4`).

## 0.0.3

### Added

- Velocity-based movement, spacing, hit knockback, and opponent footwork.
- More articulated fighter arms and movement animation.
- Punch trails and impact particles.

## 0.0.2

### Added

- Top-right FPS counter and bottom-right build label.
- Attack wind-ups, recovery, clearer hit feedback, and improved fighter visuals.

## 0.0.1

### Added

- Initial playable career prototype with training, attributes, bouts, purses, and locally saved progress.
