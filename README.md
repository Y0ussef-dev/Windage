# Windage

![Windage: four seasons, four ranges](itch/devlog_v0.8.png)

An idle / incremental sport-shooting game made in Godot 4.7. Train a backyard plinker into the best long-range shooter in the world: push your record from 25m to 2km, beat your rivals across four seasonal ranges, and win the World Championship.

Every pixel, note and sound effect is generated from code (Python scripts in `tools/`).

**Run it:** open `project.godot` in Godot 4.7 and press F5. Hold Space to set up targets; the shooter fires on its own.

---

# Devlog

## In progress
- *(add a line here for each new commit)*

---

## v0.8: Four Seasons
**Added**
- Four acts, one per season, each at its own range:
  - **Spring – The Backyard:** passing rain showers
  - **Summer – Red Mesa:** desert day cycle, heat shimmer at midday
  - **Autumn – Alpine Ridge:** falling leaves, rain, uphill/downhill lanes
  - **Winter – Frostline:** snowfield, snowfall, squalls that hide far targets
- Title card and arrival when moving to a new act
- Pixel-crisp weather: rain, snow and leaves that drift with the wind
- **Rival shooters:** Dale, Rosa, Henrik, Ingrid and Cal "Clutch" Mercer, with portraits, quotes and weaknesses tied to conditions
- Event leaderboards with portraits for every competitor
- Rivalries: beat a rival 3 times (Cal: 4) to earn a permanent gift
- **Range travel:** revisit any unlocked range without losing progress
- New shop items: Trigger Job, Ammo Press, Rangefinder, Angle Indicator, 75x and 100x scopes
- Ammo stock per type with a USE button to pick the active ammo
- New music for every range: ukulele and marimba, campfire guitar, folk waltz, fireside piano
- Rain and wind ambience
- Tips for each range's twist

**Tuned**
- Bipod, Range Hand, Spotter and Coach now have multiple levels
- Wind Flags (10 levels), Angle Indicator (6) and Better Rifle (14) upgrade in smaller steps
- Longer road to the World Championship; winter is now the toughest act
- Softer, varied gunshots and quieter UI sounds for long sessions

**Fixed**
- Shop and ammo text running off the screen
- Buying ammo replacing the ammo you had selected
- Music not starting in act previews

---

## v0.6: First itch.io release
**Added**
- Title screen with animated logo, Continue / New Game
- Settings: music, SFX and master volume, fullscreen, screen shake
- Game name, icon and logo
- First-time tips
- Web and Windows builds

**Fixed**
- Release build freezing on New Game
- No audio in the web build
- Harsh, high-pitched music replaced with softer tracks

## Earlier builds
**Achievements and Locker**
- 27 achievements with progress bars and toasts
- Locker with rifle skins, outfits and accessories earned from achievements

**Target types**
- Steel gongs, clay racks and moving plates, one new type per act

**Ammo bench**
- Six special ammo types unlocked with reputation, each with mastery levels

**Events and acts**
- Events board with requirements, win chance, cooldowns and repeat rewards
- Four acts gated by each act's final event
- Staff: Range Hand, Spotter, Coach

**Wind**
- Wind arrives at 150m: windsock, gusts, curving shots, misses landing downwind

**Lanes, records and streaks**
- Fixed lanes from 25m to 2000m replace the distance slider; clear targets at your record lane to unlock the next one
- Hit streaks with a cash multiplier

**Core prototype**
- Automatic shooting, hit chance, cash, stats (Aim, Handling, Fieldcraft, Steadiness)
- Target setup and durability, shop, save/load
- Code-generated pixel art, font and sound effects
