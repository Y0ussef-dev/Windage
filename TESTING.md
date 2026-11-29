# Playtest Checklist

Dev keys: **F1** 10x speed · **F2** +$1000 · **F3** +10 rep · **F9** reset all progress.
Write down anything that feels wrong, even small things. "This felt slow" counts as a bug.

## 1. First minute (play fresh, no dev keys)
- [ ] Is it obvious what to do first? (hold SPACE / the button to set up a target)
- [ ] Does the target pop up with a sound?
- [ ] Shooting starts on its own. Do the shot sound, recoil, bolt cycle and casing feel good?
- [ ] Hits leave holes in the paper, show "+$" in green, and play a cash blip
- [ ] Misses kick up dust and show "miss"
- [ ] When the target runs out it tips over, then you set up another

## 2. Controls & UI
- [ ] Lanes: click a distance sign on the range, use the < > buttons, or press Left/Right (A/D). The target drops and pops up at the new lane
- [ ] Hovering a sign shows its distance. The locked sign (padlock) says how many clears are still needed
- [ ] Clearing targets at your record lane fills the yellow bar, then "NEW RECORD" appears and you step back automatically
- [ ] Streak: the HUD shows STREAK N xM, it pulses as it grows, and "streak lost" appears on a miss
- [ ] Hit % turns green (50%+), yellow (25%+) or red as you change lanes
- [ ] Holding the button with the mouse and holding SPACE both work
- [ ] Shop: buttons are grey until you can afford them, and buying plays a sound and flashes the row
- [ ] Shop scrolls with the mouse wheel down to Range Hand
- [ ] Stat level-ups show "Aim up! Lv X" and a jingle
- [ ] Is all text readable at your window size? Try resizing and fullscreen (the scale should stay pixel-crisp)

## 2b. Wind (arrives when your record reaches 150m)
- [ ] "THE WIND PICKS UP" banner appears with a gust sound
- [ ] The windsock hangs when calm, angles in a breeze, and stands straight out when strong. It flips to show direction
- [ ] The Wind readout (calm / 6mph >> / << 12mph) and Wind effect % change live, and Hit % drops in gusts
- [ ] Misses land on the downwind side, and long shots visibly curve
- [ ] Clouds and grass follow the wind, and the wind ambience gets louder in gusts
- [ ] Steadiness levels up from shooting in wind, and Wind Flags (shop) reduce the wind effect
- [ ] Does waiting out a gust or dropping to a closer lane feel like a real decision?

## 2c. Events & acts
- [ ] EVENTS tab: shows "EVENTS!" when there's a new event you can enter. Rows show requirements (red), win %, duration and reward
- [ ] Entering opens the scope minigame: the view sways, click or SPACE fires, each shot auto-fires after 5s, holes show on the paper
- [ ] "Beat <rival> (about N)" shows the score to beat; AUTO-FINISH plays out the remaining shots instantly
- [ ] Random clicking scores about the shown Win %; well-timed shots do better. Higher Steadiness = less sway
- [ ] Quitting mid-match: on reload the event finishes in the background (progress panel) as before
- [ ] Result card: place, leaderboard with portraits, rewards (first win = double rep), a rival quote; auto-closes after 9s or on NICE
- [ ] Cooldown: the same event shows "Next one in 3:00", and repeat wins pay half cash and +1 rep
- [ ] At the act's record cap, the range panel says "Win the X to go further"
- [ ] Winning the act final: "ACT 2 UNLOCKED", then the ACT banner, and the top banner updates
- [ ] Act 2 brings wind once your record reaches 150m

## 2d. Ammo bench (Act 2+)
- [ ] AMMO tab: unlock with rep, buy boxes of 25 with cash. Each type keeps its own stock; USE picks the one active type (press again for standard rounds). Buying never changes the active type
- [ ] The HUD (top right) shows the active type + rounds, turning red at 5 or fewer
- [ ] Each ammo has its own tracer colour (Tracer/Heavy are thicker)
- [ ] Mastery bar fills as you fire, with an "X mastery N!" pop-up
- [ ] Effects show up in the numbers: Match → Hit %, Heavy → Wind effect, Hand-loaded → Cash/hit, Rapid → Shot time
- [ ] Event win % reflects your loaded ammo (try loading Heavy Grain before a windy final)

## 2e. Target types (one new per act; the "Target" button in the RANGE panel cycles them)
- [ ] Steel (Act 2): rings when hit (smaller/farther = higher pitch), rocks, flashes, leaves lead splashes, lasts 3x longer
- [ ] Clays (Act 3): 5 clays on a rack, each hit shatters one with orange crumbs and a crack sound
- [ ] Mover (Act 4): red plate slides along a rail, holes follow it, -15% hit but x3.5 cash and 2x bullseyes
- [ ] Changing type while a target is up shows "next target" and applies on the next setup
- [ ] Unlock message when an act brings a new target type
- [ ] New events: Clay Masters (Act 3, clays), Moving Target Open + Pro Tour Finals (Act 4)

## 2f. Achievements & Locker
- [ ] TROPHIES button (top right) shows N/27. The screen lists every achievement by group with progress bars, DONE marks and rewards
- [ ] Unlocking pops a toast (top right) with sound, plus "New in Locker: X" when it gives a cosmetic, and LOCKER gets a "!"
- [ ] LOCKER: hover an item to preview it on the 2x shooter, click to equip (gold "> name"). Locked items say which achievement earns them
- [ ] Equipped rifle / outfit / extra show on the range in every animation (idle, recoil, bolt)
- [ ] ESC closes the windows
- [ ] Staff: Spotter (Act 2) and Coach (Act 3) appear in the shop, then show up at the firing point once hired
- [ ] Stats stop at Lv 40
- [ ] Old saves: achievements you already earned unlock silently on load (no toast spam)

## 2g. Front-end (v0.6)
- [ ] Window title and taskbar show "Windage" with the bullseye icon
- [ ] Title: bobbing logo, music starts, CONTINUE shows your act/record/play time, NEW GAME asks for confirmation if you have progress
- [ ] ESC in game opens Settings (ESC again closes): volume sliders work live, Fullscreen and Screen shake toggles stick after restarting
- [ ] F11 toggles fullscreen and stays pixel-crisp
- [ ] Music loops seamlessly (about 42s), and the victory fanfare plays on 1st place / World Champion
- [ ] Tips appear once each (setup, lanes, streak, events, act cap, wind, trophies) and never again after GOT IT
- [ ] Your old save carried over after the rename

## 2h. Seasons are acts (v0.8)
Each act is a new season at a new range. Preview any act without touching your save: `godot --path . -- --act=N`
- [ ] Act 1 SPRING - The Backyard: green grass, rain showers come and go (sky greys, soft rain sound)
- [ ] Act 2 SUMMER - Red Mesa: mesas, saguaros, sand, tumbleweeds, day cycle with heat shimmer at noon. Time + Heat readouts
- [ ] Act 3 AUTUMN - Alpine Ridge: orange/red trees, falling leaves, occasional rain. Uphill/downhill lanes with Slope readouts
- [ ] Act 4 WINTER - Frostline: snowfield ground, snowy pines, steady snowfall, snow squalls that white out far targets. Snow / Visibility readouts
- [ ] Moving up an act fades to a title card ("SUMMER - RED MESA") and you arrive at the new range with its own music
- [ ] Each range has its own music; the title screen plays the current range's music
- [ ] Rain/snow/leaves drift with the wind and look crisp (whole pixels, no blur)
- [ ] Winning the World Championship shows "Thanks for playing!" with KEEP SHOOTING

## 2i. Sound pass (v0.8)
- [ ] Gunshots are muffled and vary (3 variants), never piercing
- [ ] Bolt, cash, ding and glass sounds are soft enough to hear for an hour
- [ ] Rain and wind ambience loop without clicks

## 2j. Late shop (v0.8)
- [ ] New items appear by act: Trigger Job + Ammo Press (Act 2), Rangefinder + Coach (Act 3), 75x / 100x scopes late
- [ ] Bipod, Range Hand, Spotter and Coach have several levels; Wind Flags, Angle Indicator and Better Rifle level in small steps
- [ ] Angle Indicator only at Alpine Ridge
- [ ] The shop should not be fully maxed before the World Championship

## 2k. Rivals (v0.8)
- [ ] Events tab: each event shows its rivals' portraits and "vs Rosa 1/3"; hovering a portrait shows their bio
- [ ] The line turns green when today's conditions hurt a rival (wind for Rosa, rain for Henrik, squalls for Ingrid) and red when they help
- [ ] Cal shows up at every act's final
- [ ] Beating a rival 3 times (Cal: 4) shows RIVALRY SETTLED and their gift, which applies from then on

## 2l. Range travel (v0.8)
- [ ] TRAVEL (top right) appears from Act 2 and lists all four ranges; locked ones show the act that opens them
- [ ] GO fades to the range's title card; you arrive with its music, weather and twist, and the header says VISITING
- [ ] Events, shop, record and rivals stay with your real act; the Angle Indicator only shows at Alpine Ridge
- [ ] Winning an act's final always takes you to the new act's range
- [ ] Quitting and reopening keeps the range you were visiting
## 2m. Holiday event (Dec 1 – Jan 6; preview any time with `godot --path . -- --holiday --act=2`)
- [ ] GIFTS button (top left) and a Holiday Village row in TRAVEL appear only during the event, from any act
- [ ] Holiday Village: dusk sky, snowy village with lit windows, lights on the deck, a snowman, gentle snowfall, Jingle Bells music
- [ ] Target button offers Gifts and Ornaments only at the village; gift hits sometimes pop "+1 PRESENT", ornaments shatter into glitter
- [ ] Holiday Cup (top of EVENTS): three events matched to your act, paying cash and Presents; still open after winning the game
- [ ] Portraits wear Santa hats during the event
- [ ] Holiday shop: 10 festive cosmetics with icons; hovering one previews it on your shooter at 2x; buying equips it and it stays in the Locker after the event
- [ ] Treats: Hot Cocoa (+50% XP for 10 min, stacks to 1 hour, shows as COCOA on the GIFTS button) and Gift Card (about 5 minutes of income)
- [ ] After Jan 6 everything holiday disappears, and a player left in the village wakes up at their own range

## 3. Upgrades (F2 to afford them, F3 for +10 rep)
- [ ] Scope: Hit % goes up at long distance
- [ ] Bipod: Hit % goes up with each level
- [ ] Range Hand: targets set themselves up ("auto...")
- [ ] Smooth Bolt: shot time goes down

## 4. Save
- [ ] Play a bit, close the window, reopen: cash, stats, upgrades and distance are kept
- [ ] F9 resets to a fresh game

## 5. Feel (the important part)
- How long until you got bored, if you did?
- Was holding the button to set up targets fun or tedious?
- Did any upgrade feel pointless?
- Did picking lanes feel like a real choice?
- Any animation or sound that got annoying after a while?
- Anything that looked off (art, alignment, colours)?
