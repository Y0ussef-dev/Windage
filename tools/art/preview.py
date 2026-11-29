"""Render preview images for reviewing art. Usage: python preview.py <out_dir>"""
import sys
import os
from pix import Canvas, hex_rgba
from palette import P
import shooter
import sprites as S

out = sys.argv[1]
os.makedirs(out, exist_ok=True)

# ---- shooter sheet
bg = hex_rgba("#80bd4f")
fr = shooter.frames()
rows = [fr["idle"], fr["fire"], fr["bolt"]]
W = shooter.FW * 5 + 8 * 6
Hh = shooter.FH * 3 + 8 * 4
sheet = Canvas(W, Hh, bg)
for j, row in enumerate(rows):
    for i, f in enumerate(row):
        sheet.paste(f, 8 + i * (shooter.FW + 8), 8 + j * (shooter.FH + 8))
sheet.scaled(5).save(os.path.join(out, "shooter_preview.png"))

# ---- full range mock (640x200 view)
v = Canvas(S.VIEW_W, S.VIEW_H)
v.paste(S.sky(), 0, 0)
v.paste(S.cloud(1, 70, 20), 60, 18)
v.paste(S.cloud(2, 48, 15), 300, 40)
v.paste(S.cloud(3, 90, 24), 470, 10)
v.paste(S.ridge(4, S.VIEW_W, 40, 34, 0.6, [P["mtn0"], P["mtn1"], P["mtn2"]], snow=P["cloud1"]), 0, S.HORIZON - 40 + 2)
v.paste(S.treeline(S.VIEW_W, 14), 0, S.HORIZON - 12)
v.paste(S.ground(), 0, S.HORIZON)
v.paste(S.berm(300, 9), 330, S.HORIZON - 6)

def place_target(t, x, y_ground):
    v.paste(t, x - t.w // 2, y_ground - t.h)

# targets at various distances (pseudo perspective)
place_target(S.paper_target(10), 250, 182)
place_target(S.paper_target(7), 360, 160)
place_target(S.steel_target(5), 450, 142)
place_target(S.paper_target(3), 540, 128)
for i, (x, y) in enumerate([(180, 190), (290, 170), (390, 152), (480, 138), (560, 127)]):
    v.paste(S.distance_post(), x, y - 10)
# windsock + pole
v.paste(S.pole(40), 150, 140)
v.paste(S.windsock()[0], 152, 140)
# deck + shooter + props
deck = S.firing_deck(130, 12)
v.paste(deck, -2, 184)
v.paste(fr["idle"][0], 8, 184 - shooter.FH + 4 + shooter.HEADROOM)
v.paste(S.ammo_crate(), 96, 175)
v.paste(S.spotting_scope(), 112, 175)
v.paste(S.water_bottle(), 90, 176)
for x in range(0, S.VIEW_W, 64):
    v.paste(S.grass_strip(0), x, S.VIEW_H - 10)
# fx samples
v.paste(S.muzzle_flash()[0], 80, 167)
v.paste(S.smoke()[2], 70, 150)
v.paste(S.dust()[1], 355, 148)
v.paste(S.sparkle()[3], 247, 160)
v.paste(S.casing()[0], 60, 168)

v.scaled(2).save(os.path.join(out, "range_mock.png"))

# ---- UI kit
ui = Canvas(220, 70, P["n0"])
pn = S.panel(P["n1"], P["n2"], P["n0"])
ui.paste(pn, 4, 4)
ui.paste(S.button(P["y2"], P["y3"], P["y1"]), 26, 4)
ui.paste(S.button(P["y2"], P["y3"], P["y1"], pressed=True), 42, 4)
ui.paste(S.button(P["n3"], P["sky2"], P["n2"]), 58, 4)
ui.paste(S.bar_frame(), 76, 4)
ui.paste(S.bar_fill(P["$1"], P["$2"], P["$0"]), 86, 5)
ui.paste(S.slider_grabber(), 96, 4)
ui.paste(S.slider_track(), 106, 6)
for i, (k, ic) in enumerate(S.icons().items()):
    ui.paste(ic, 4 + i * 12, 30)
for i, f in enumerate(S.smoke()):
    ui.paste(f, 4 + i * 20, 46)
for i, f in enumerate(S.sparkle()):
    ui.paste(f, 150 + i * 9, 46)
ui.scaled(4).save(os.path.join(out, "ui_kit.png"))
print("ok")
