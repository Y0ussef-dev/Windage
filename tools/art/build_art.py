"""Export all game art into the Godot project. Run: python build_art.py"""
import json
import os
from pix import Canvas, strip
from palette import P
import shooter
import sprites as S
import font

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets")
manifest = {}


def save(name, canvas, sub="sprites"):
    path = os.path.join(OUT, sub, name + ".png")
    os.makedirs(os.path.dirname(path), exist_ok=True)  # name may contain a subfolder, e.g. desert/sky
    canvas.save(path)


def anim(name, frames, fps, loop=True):
    save(name, strip(frames))
    manifest[name] = {
        "file": "res://assets/sprites/%s.png" % name,
        "w": frames[0].w, "h": frames[0].h, "frames": len(frames), "fps": fps, "loop": loop,
    }


fr = shooter.frames()
anim("shooter_idle", fr["idle"], 2.5)
anim("shooter_fire", fr["fire"], 18, loop=False)
anim("shooter_bolt", fr["bolt"], 12, loop=False)


def shooter_set(prefix, fset):
    for a, frames_ in fset.items():
        anim("%s_%s" % (prefix, a), frames_, shooter.ANIM_FPS[a], loop=(a == "idle"))


# layered cosmetics: body/arms per outfit, rifle per skin, accessory overlays
for oid in shooter.OUTFITS:
    shooter_set("body_" + oid, shooter.outfit_frames(oid, "body"))
    shooter_set("arms_" + oid, shooter.outfit_frames(oid, "arms"))
for rid in shooter.RIFLES:
    shooter_set("rifle_" + rid, shooter.rifle_frames(rid))
for aid in shooter.ACCESSORIES:
    shooter_set("acc_" + aid, shooter.acc_frames(aid))
for oid in shooter.OUTFITS:
    save("cos_outfit_" + oid, shooter.cosmetic_icon("outfit", oid), "icons")
for rid in shooter.RIFLES:
    save("cos_rifle_" + rid, shooter.cosmetic_icon("rifle", rid), "icons")
for aid in shooter.ACCESSORIES:
    save("cos_acc_" + aid, shooter.cosmetic_icon("acc", aid), "icons")
anim("spotter", S.staff_frames(S.SPOTTER, 7), 1.2)
anim("coach", S.staff_frames(S.COACH, 6), 0.9)
anim("muzzle_flash", S.muzzle_flash(), 30, loop=False)
anim("smoke", S.smoke(), 12, loop=False)
anim("dust", S.dust(), 14, loop=False)
anim("sparkle", S.sparkle(), 16, loop=False)
anim("casing", S.casing(), 18)
anim("windsock", S.windsock(), 6)
for lv in range(3):
    anim("windsock_%d" % lv, S.windsock_state(lv), [3, 6, 10][lv])
anim("grass", [S.grass_strip(0), S.grass_strip(1)], 1.5)

for i, r in enumerate(S.TARGET_RADII):
    save("paper_%d" % i, S.paper_target(r))
    save("steel_%d" % i, S.steel_target(r))
    save("clay_%d" % i, S.clay_piece(i))
    save("rack_%d" % i, S.clay_rack(i))
    save("rail_%d" % i, S.mover_rail(i))
    save("mover_%d" % i, S.mover_plate(r))
save("hole", S.hole())
save("splash", S.splash())
save("distance_post", S.distance_post())
save("ammo_crate", S.ammo_crate())
save("spotting_scope", S.spotting_scope())
save("water_bottle", S.water_bottle())
save("deck", S.firing_deck(130, 12))
save("pole", S.pole(40))
save("away_sign", S.away_sign())

# background
save("sky", S.sky(), "bg")
save("mountains", S.ridge(4, S.VIEW_W, 40, 34, 0.6, [P["mtn0"], P["mtn1"], P["mtn2"]], snow=P["cloud1"]), "bg")
save("treeline", S.treeline(S.VIEW_W, 14), "bg")
save("ground", S.ground(), "bg")
save("berm", S.berm(300, 9), "bg")
save("cloud_0", S.cloud(1, 70, 20), "bg")
save("cloud_1", S.cloud(2, 48, 15), "bg")
save("cloud_2", S.cloud(3, 90, 24), "bg")

# desert range (act 2, Red Mesa)
save("desert/sky", S.desert_sky(), "bg")
save("desert/mountains", S.mesas(), "bg")
save("desert/treeline", S.desert_scrub(), "bg")
save("desert/ground", S.desert_ground(), "bg")
save("desert/berm", S.desert_berm(300, 9), "bg")
save("big_saguaro", S.big_saguaro())
anim("grass_desert", [S.desert_strip(0), S.desert_strip(1)], 1.2)
anim("tumbleweed", S.tumbleweed(), 10)

# alpine range (act 3, Alpine Ridge)
save("mountain/sky", S.sky(), "bg")
save("mountain/mountains", S.alpine_peaks(), "bg")
save("mountain/treeline", S.autumn_band(), "bg")  # act 3 is autumn at Alpine Ridge
save("mountain/ground", S.autumn_ground(), "bg")
save("mountain/berm", S.alpine_berm(300, 9), "bg")
save("big_pine", S.big_pine())
save("big_maple", S.big_maple())
for t in range(4):
    save("rock_column_%d" % t, S.rock_column(t))
anim("grass_alpine", [S.autumn_strip(0), S.autumn_strip(1)], 1.5)

# winter range (act 4, Frostline)
save("winter/sky", S.winter_sky(), "bg")
save("winter/mountains", S.alpine_peaks(winter=True), "bg")
save("winter/treeline", S.snowy_pines(), "bg")
save("winter/ground", S.snowfield(), "bg")
save("winter/berm", S.snow_bank(300, 9), "bg")
save("big_snow_pine", S.big_snow_pine())
save("deck_snow", S.deck_snow())
anim("grass_winter", [S.snow_strip(0), S.snow_strip(1)], 0.8)

# holiday village (limited-time December range)
import holiday as HOL
save("holiday/sky", HOL.dusk_sky(), "bg")
save("holiday/mountains", HOL.dusk_peaks(), "bg")
save("holiday/treeline", HOL.village(), "bg")
save("holiday/ground", S.snowfield(), "bg")
save("holiday/berm", S.snow_bank(300, 9), "bg")
save("snowman", HOL.snowman())
save("deck_lights", HOL.deck_lights())
for i, r in enumerate(S.TARGET_RADII):
    for k, (wrap, bow) in enumerate(HOL.GIFT_COLS):
        save("gift_%d_%d" % (i, k), HOL.gift_target(r, wrap, bow))
    for k, col in enumerate(HOL.ORNAMENT_COLS):
        save("bauble_%d_%d" % (i, k), HOL.bauble(i, col))
    save("garland_%d" % i, HOL.garland_rack(i))
save("treat_cocoa", HOL.cocoa_icon(), "icons")
save("treat_giftcard", HOL.giftcard_icon(), "icons")

# UI
save("panel", S.panel(P["n1"], P["n2"], P["n0"]), "ui")
save("panel_inset", S.panel(P["n0"], P["ink2"], P["n1"]), "ui")
save("btn_normal", S.button(P["y2"], P["y3"], P["y1"]), "ui")
save("btn_hover", S.button(P["y3"], P["cloud"], P["y2"]), "ui")
save("btn_pressed", S.button(P["y1"], P["y2"], P["y0"], pressed=True), "ui")
save("btn_disabled", S.button(P["m2"], P["m3"], P["m1"]), "ui")
save("tab_normal", S.button(P["n2"], P["n3"], P["n1"]), "ui")
save("tab_hover", S.button(P["n3"], P["sky2"], P["n2"]), "ui")
save("tab_active", S.button(P["n3"], P["sky2"], P["n2"], pressed=True), "ui")
save("bar_frame", S.bar_frame(), "ui")
save("bar_fill_green", S.bar_fill(P["$1"], P["$2"], P["$0"]), "ui")
save("bar_fill_yellow", S.bar_fill(P["y2"], P["y3"], P["y1"]), "ui")
save("bar_fill_blue", S.bar_fill(P["n3"], P["sky2"], P["n2"]), "ui")
save("bar_fill_red", S.bar_fill(P["r2"], P["r3"], P["r1"]), "ui")
save("slider_grabber", S.slider_grabber(), "ui")
save("slider_grabber_hl", S.slider_grabber(True), "ui")
save("slider_track", S.slider_track(), "ui")
for k, ic in S.icons().items():
    save(k, ic, "icons")
import portraits
for k, pc in portraits.portraits().items():
    save(k, pc, "icons")

# font
fd = os.path.join(OUT, "fonts")
os.makedirs(fd, exist_ok=True)
font.build(os.path.join(fd, "range.png"), os.path.join(fd, "range.fnt"), "range.png")

with open(os.path.join(OUT, "sprites", "manifest.json"), "w", newline="\n") as f:
    json.dump(manifest, f, indent=1)

# game icon
import icon
icon.export(os.path.join(OUT, "icon"))
import logo
logo.export(os.path.join(OUT, "ui"))

# keep Godot from importing the tools folder
open(os.path.join(ROOT, "tools", ".gdignore"), "w").close()
print("exported to", OUT)
