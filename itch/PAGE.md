# itch.io page: Windage

Copy/paste into the itch.io "Create new project" form.

## Upload checklist
1. itch.io → your avatar → **Upload new project**
2. **Kind of project: HTML**
3. Uploads:
   - `uploads/Windage-web.zip` → tick **"This file will be played in the browser"**
   - `uploads/Windage-windows.zip` → tick **Windows** as the platform
4. Embed options: **1280 x 720**, **Fullscreen button** on, SharedArrayBuffer **off**
5. Cover = `cover.png`, screenshots = `screenshot_1..5.png`, paste the text below
6. Save as **Draft**, open the page and test before publishing:
   - the game loads and the music plays after your first click (browsers block sound until you click)
   - play a minute, **reload the page**, and check the title screen now shows **CONTINUE** (proves browser saving works)
7. Visibility → **Public** → Save

To rebuild after changes: `godot --headless --path . --export-release "Web" builds/web/index.html`
(and `"Windows Desktop" builds/windows/Windage.exe`), then re-zip.

## Basics
- **Title:** Windage
- **Short description / tagline:** Read the wind. Push the record. A cosy pixel-art idle game about long-range sport shooting.
- **Classification:** Games
- **Kind of project:** HTML (upload the web build zip) *plus* a downloadable Windows build
- **Release status:** Released (or "In development" if you want feedback first)
- **Pricing:** Free, or "No payments" / "Donate" for a portfolio piece (see notes below)
- **Genre:** Simulation
- **Tags (max 10):** idle, incremental, clicker, pixel-art, sports, shooting, cozy, casual, singleplayer, 2d
- **Made with:** Godot (its own field, so it doesn't use up a tag)
- **Inputs:** Mouse, Keyboard  ·  **Average session:** A few hours  ·  **Languages:** English
- **Embed options (web build):** Viewport **1280 x 720**, enable **Fullscreen button**, enable **Click to launch in fullscreen** off. Leave SharedArrayBuffer **unchecked** (the web build is single-threaded and doesn't need it)
- **Cover image:** `cover.png` (630x500)
- **Screenshots:** `screenshot_1.png` ... `screenshot_5.png` (1280x720)
- **Page theme tip:** background `#191426`, text `#fbf4e2`, links/buttons `#f4b84a` to match the game's palette

## Description

**Read the wind. Push the record.**

Train a backyard plinker into the greatest long-range shooter in the world.
Windage is a short, cosy incremental game about sport shooting: set up targets,
watch your shooter work the bolt, and push your distance record from 25 meters
all the way to 2 kilometers.

**How it plays**
- Your shooter fires automatically. You choose *where*: click the lane signs to pick a distance
- Land hits at your record lane to unlock the next one. Farther pays more, but you'll hit less
- Build **streaks** for up to x3 cash. One miss and it's gone
- **Wind** arrives in Act 2. Watch the windsock, wait for calm spells, or play it safe at closer lanes
- Enter **events** from the Local Club Shoot to the **World Championship** to win cash and reputation
- Unlock **special ammo** (Match Grade, Heavy Grain, Tracer, Gold-tip...) and level up its mastery
- Shoot paper, ringing **steel gongs**, shattering **clays** and **moving plates**

**Features**
- 4 acts, 13 events, 16 distance lanes, 4 target types, 6 ammo types
- 27 achievements that unlock **cosmetics**: rifle skins, outfits and accessories
- A definite ending, roughly 3-5 hours to become World Champion
- Hand-made pixel art, synthesized sound effects and music
- Saves automatically

**Controls**
- **Hold SPACE** (or the button) to set up a target
- **Click lane signs** or **A / D, Left / Right** to change distance
- **ESC** for settings, **F11** for fullscreen
- Everything else is mouse

Made with Godot.

## Notes
- **Pricing for a portfolio piece:** free gets the most plays and feedback. "Name your own price" with a $0 minimum lets people tip you if they like it.
- **Devlog:** itch lets you post devlogs on the page. A short "how I made the pixel art in code" post is great portfolio material.
- **Web save:** browser saves live in the player's browser storage, so clearing site data resets progress. Worth one line in the description if players ask.
