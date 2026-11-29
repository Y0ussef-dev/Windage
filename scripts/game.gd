extends Node
## Global game state + simulation. UI and visuals read from here and listen to signals.

signal shot_fired(result: Dictionary)
signal target_ready
signal stat_leveled(id: String, lvl: int)
signal bought(id: String, lvl: int)
signal lane_unlocked(index: int)
signal streak_broken(length: int)
signal wind_arrived
signal gust
signal event_started(ev: Dictionary)
signal event_finished(result: Dictionary)
signal act_changed(act: int)
signal ammo_changed
signal ammo_mastered(id: String, lvl: int)
signal game_won
signal achievement_unlocked(id: String)
signal cosmetics_changed

const SAVE_PATH := "user://save.json"

const STATS := {
	"aim": {"name": "Aim", "icon": "aim"},
	"handling": {"name": "Handling", "icon": "handling"},
	"fieldcraft": {"name": "Fieldcraft", "icon": "fieldcraft"},
	"steadiness": {"name": "Steadiness", "icon": "wind"},
}

## Shop. Either `costs` (fixed tiers) or `base`/`growth`/`max`.
const UPGRADES := [
	{"id": "bipod", "name": "Bipod", "icon": "bipod", "desc": "+5% hit, then +1.5% per level", "base": 25.0, "growth": 4.5, "max": 6},
	{"id": "scope", "name": "Scope", "icon": "scope", "desc": "Less distance penalty", "costs": [45.0, 450.0, 4000.0, 30000.0, 600000.0, 6000000.0]},
	{"id": "paper", "name": "Thick Paper", "icon": "target", "desc": "+5 target durability", "base": 20.0, "growth": 1.7, "max": 15},
	{"id": "bolt", "name": "Smooth Bolt", "icon": "handling", "desc": "Faster shots", "base": 30.0, "growth": 1.8, "max": 14},
	{"id": "rifle", "name": "Better Rifle", "icon": "bullet", "desc": "x1.35 cash per hit", "base": 150.0, "growth": 2.85, "max": 14},
	{"id": "flags", "name": "Wind Flags", "icon": "wind", "desc": "-8% wind effect per level", "base": 300.0, "growth": 2.6, "max": 10},
	{"id": "trigger", "name": "Trigger Job", "icon": "aim", "desc": "+1.5% hit chance", "base": 3000.0, "growth": 3.5, "max": 6, "act": 2},
	{"id": "press", "name": "Ammo Press", "icon": "bullet", "desc": "-10% special ammo cost", "base": 5000.0, "growth": 3.0, "max": 5, "act": 2},
	{"id": "rangefinder", "name": "Rangefinder", "icon": "land", "desc": "-4% distance penalty", "base": 150000.0, "growth": 3.5, "max": 6, "act": 3},
	{"id": "hand", "name": "Range Hand", "icon": "fieldcraft", "desc": "Sets up targets for you; +25% setup speed per level", "base": 750.0, "growth": 6.0, "max": 5},
	{"id": "spotter", "name": "Spotter", "icon": "scope", "desc": "+2% hit, -8% wind effect per level", "base": 25000.0, "growth": 4.0, "max": 4, "act": 2},
	{"id": "cosine", "name": "Angle Indicator", "icon": "scope", "desc": "-13% slope effect per level", "base": 400.0, "growth": 3.5, "max": 6, "venue": "mountain"},
	{"id": "coach", "name": "Coach", "icon": "rep", "desc": "Stats gain XP over time (more per level)", "base": 400000.0, "growth": 5.0, "max": 4, "act": 3},
]
## Stats stop levelling here.
const STAT_CAP := 40

# ---------------------------------------------------------------- achievements & cosmetics
## Steam API name for each = "ACH_" + id.to_upper(). Order = display order.
const ACHIEVEMENTS := [
	{"id": "first_shot", "group": "Distance", "name": "First Shot", "desc": "Fire your very first shot."},
	{"id": "first_bull", "group": "Distance", "name": "First Bullseye", "desc": "Hit your first bullseye."},
	{"id": "club100", "group": "Distance", "name": "100m Club", "desc": "Set a distance record of 100m."},
	{"id": "club500", "group": "Distance", "name": "500m Club", "desc": "Set a distance record of 500m."},
	{"id": "club1k", "group": "Distance", "name": "1km Club", "desc": "Set a distance record of 1,000m."},
	{"id": "club2k", "group": "Distance", "name": "2km Club", "desc": "Set a distance record of 2,000m."},
	{"id": "local_hero", "group": "Events", "name": "Local Hero", "desc": "Win the Local Club Shoot."},
	{"id": "county_champ", "group": "Events", "name": "County Champ", "desc": "Win the County Championship."},
	{"id": "state_champ", "group": "Events", "name": "State Champ", "desc": "Win the State Long-Range Cup."},
	{"id": "national_champ", "group": "Events", "name": "National Champ", "desc": "Win the National Championship."},
	{"id": "world_champion", "group": "Events", "name": "World Champion", "desc": "Win the World Championship and finish the game."},
	{"id": "peak", "group": "Mastery", "name": "Peak Performance", "desc": "Raise any shooter stat to its maximum level."},
	{"id": "fully_trained", "group": "Mastery", "name": "Fully Trained", "desc": "Raise every shooter stat to its maximum level."},
	{"id": "ammo_specialist", "group": "Mastery", "name": "Ammo Specialist", "desc": "Reach max mastery with any ammo type."},
	{"id": "master_reloader", "group": "Mastery", "name": "Master Reloader", "desc": "Reach max mastery with every ammo type."},
	{"id": "hits_1k", "group": "Volume", "name": "Getting the Hang of It", "desc": "Land 1,000 hits."},
	{"id": "hits_10k", "group": "Volume", "name": "Seasoned Shooter", "desc": "Land 10,000 hits."},
	{"id": "hits_100k", "group": "Volume", "name": "Hundred Thousand Club", "desc": "Land 100,000 hits."},
	{"id": "millionaire", "group": "Volume", "name": "Millionaire Marksman", "desc": "Earn $1,000,000 in total."},
	{"id": "top_rifle", "group": "Gear", "name": "Top of the Line", "desc": "Fully upgrade your rifle."},
	{"id": "eagle_eye", "group": "Gear", "name": "Eagle Eye", "desc": "Upgrade to the 50x competition scope."},
	{"id": "full_crew", "group": "Gear", "name": "Full Crew", "desc": "Hire all range staff."},
	{"id": "ten_in_row", "group": "Skill", "name": "Ten in a Row", "desc": "Hit 10 bullseyes in a row."},
	{"id": "lead_target", "group": "Skill", "name": "Lead the Target", "desc": "Hit a moving plate at 1,000m or more."},
	{"id": "underdog", "group": "Skill", "name": "Against the Odds", "desc": "Win an event with less than a 20% chance of winning."},
	{"id": "quick_draw", "group": "Skill", "name": "Quick Draw", "desc": "Win the World Championship in under 4 hours of play time."},
	{"id": "diy", "group": "Skill", "name": "Do It Yourself", "desc": "Win the World Championship without ever hiring a Range Hand."},
]
## Cosmetics: purely visual. `ach` = achievement that unlocks it ("" = always owned).
const COSMETICS := [
	{"id": "rifle_default", "slot": "rifle", "name": "Standard Issue", "ach": ""},
	{"id": "rifle_walnut", "slot": "rifle", "name": "Walnut Classic", "ach": "club1k"},
	{"id": "rifle_camo", "slot": "rifle", "name": "Hunter Camo", "ach": "lead_target"},
	{"id": "rifle_neon", "slot": "rifle", "name": "Neon Arcade", "ach": "master_reloader"},
	{"id": "rifle_gold", "slot": "rifle", "name": "Champion Gold", "ach": "world_champion"},
	{"id": "outfit_default", "slot": "outfit", "name": "Range Day", "ach": ""},
	{"id": "outfit_club", "slot": "outfit", "name": "Club Jacket", "ach": "local_hero"},
	{"id": "outfit_pro", "slot": "outfit", "name": "Long-Range Pro", "ach": "club2k"},
	{"id": "outfit_hunter", "slot": "outfit", "name": "Hunter Camo", "ach": "lead_target"},
	{"id": "outfit_arctic", "slot": "outfit", "name": "Arctic", "ach": "fully_trained"},
	{"id": "acc_none", "slot": "acc", "name": "None", "ach": ""},
	{"id": "acc_sweatband", "slot": "acc", "name": "Sweatband", "ach": "club100"},
	{"id": "acc_champcap", "slot": "acc", "name": "Champion's Cap", "ach": "national_champ"},
	{"id": "acc_earmuffs", "slot": "acc", "name": "Golden Earmuffs", "ach": "hits_100k"},
	{"id": "acc_shades", "slot": "acc", "name": "Cool Shades", "ach": "ten_in_row"},
	{"id": "acc_headband", "slot": "acc", "name": "Racing Headband", "ach": "quick_draw"},
	{"id": "acc_gloves", "slot": "acc", "name": "Work Gloves", "ach": "diy"},
	{"id": "acc_santa", "slot": "acc", "name": "Santa Hat", "ach": "", "presents": 15},
	{"id": "acc_antlers", "slot": "acc", "name": "Reindeer Antlers", "ach": "", "presents": 15},
	{"id": "outfit_sweater", "slot": "outfit", "name": "Ugly Sweater", "ach": "", "presents": 30},
	{"id": "rifle_candy", "slot": "rifle", "name": "Candy Cane", "ach": "", "presents": 40},
	{"id": "acc_elfhat", "slot": "acc", "name": "Elf Hat", "ach": "", "presents": 20},
	{"id": "acc_scarf", "slot": "acc", "name": "Knit Scarf", "ach": "", "presents": 20},
	{"id": "outfit_snowsuit", "slot": "outfit", "name": "Snowsuit", "ach": "", "presents": 45},
	{"id": "outfit_soldier", "slot": "outfit", "name": "Toy Soldier", "ach": "", "presents": 60},
	{"id": "rifle_gingerbread", "slot": "rifle", "name": "Gingerbread", "ach": "", "presents": 50},
	{"id": "rifle_frosted", "slot": "rifle", "name": "Frosted", "ach": "", "presents": 75},
]
## Holiday treats: spend Presents on a boost (buyable again and again during the event).
const TREATS := [
	{"id": "cocoa", "name": "Hot Cocoa", "desc": "+50% stat XP for 10 minutes (stacks up to 1 hour)", "presents": 5},
	{"id": "giftcard", "name": "Gift Card", "desc": "Cash worth about 5 minutes of your current income", "presents": 8},
]
const COCOA_TIME := 600.0
const COCOA_MAX := 3600.0
const SLOTS := ["rifle", "outfit", "acc"]
## Fixed shooting lanes. Farther lanes are unlocked by clearing targets at your record lane.
const LANES := [25, 50, 75, 100, 150, 200, 275, 350, 500, 600, 800, 1000, 1250, 1500, 1750, 2000]
## The visible field length grows in steps so the view doesn't rescale on every unlock.
const ZONES := [100, 350, 1000, 2000]
## Wind arrives once your record reaches this lane (150m), which is only possible in Act 2.
const WIND_LANE := 4
const STREAK_STEP := 0.1
const STREAK_CAP := 3.0
const SCOPE_PENALTY := [0.40, 0.25, 0.15, 0.09, 0.055, 0.048, 0.042]
const SCOPE_NAMES := ["Iron sights", "4x", "10x", "25x", "50x", "75x", "100x"]

## Target types: one new type per act. Each trades hit chance / setup for value.
const TARGETS := [
	{"id": "paper", "name": "Paper", "act": 1, "desc": "Reliable all-rounder", "value": 1.0, "hit": 0.0, "bull": 1.0, "xp": 1.0},
	{"id": "steel", "name": "Steel", "act": 2, "desc": "Lasts 3x longer, rings!", "value": 1.25, "hit": 0.0, "bull": 1.0, "xp": 1.0},
	{"id": "clay", "name": "Clays", "act": 3, "desc": "5 per rack, x2.5 cash, +50% XP", "value": 2.5, "hit": -0.08, "bull": 1.0, "xp": 1.5},
	{"id": "mover", "name": "Mover", "act": 4, "desc": "Moving plate: x3.5 cash, 2x bullseyes", "value": 3.5, "hit": -0.15, "bull": 2.0, "xp": 1.2},
	{"id": "gift", "name": "Gifts", "act": 1, "holiday": true, "desc": "Hits can drop Presents", "value": 1.0, "hit": 0.0, "bull": 1.0, "xp": 1.0},
	{"id": "ornament", "name": "Ornaments", "act": 1, "holiday": true, "desc": "5 per bough, x2 cash", "value": 2.0, "hit": -0.05, "bull": 1.0, "xp": 1.3},
]

# ---------------------------------------------------------------- acts & events

# ---------------------------------------------------------------- ranges (one per act)
## Each act takes place at its own range with its own art, music and one twist,
## so the scenery keeps changing through a single playthrough.
## weather: what falls from the sky there (rain showers, leaves, snow).
const VENUES := {
	"home": {"name": "Home Range", "season": "Spring", "music": "range_day", "twist": "", "weather": "showers"},
	"desert": {"name": "Red Mesa", "season": "Summer", "music": "desert", "twist": "mirage", "weather": ""},
	"mountain": {"name": "Alpine Ridge", "season": "Autumn", "music": "alpine", "twist": "slope", "weather": "autumn"},
	"winter": {"name": "Frostline", "season": "Winter", "music": "winter", "twist": "squall", "weather": "snow"},
	"holiday": {"name": "Holiday Village", "season": "Holiday", "music": "holiday", "twist": "", "weather": "flurries"},
}
## Each act is a season at its own range: spring -> summer -> autumn -> winter.
const ACT_VENUE := ["", "home", "desert", "mountain", "winter"]
const ACT_TITLES := ["", "SPRING  -  THE BACKYARD", "SUMMER  -  RED MESA", "AUTUMN  -  ALPINE RIDGE", "WINTER  -  FROSTLINE"]
## Holiday event: a limited-time range open Dec 1 - Jan 6 (player's clock), reached via Travel.
const HOLIDAY_VISIT := 9
const HOLIDAY_TITLE := "HOLIDAY  -  THE VILLAGE"
## Chance that a hit on a gift box drops a Present.
const PRESENT_CHANCE := 0.25
## Alpine Ridge: angle of each lane in degrees (+ uphill, - downhill). Gentle up close, steep far out.
const LANE_ANGLES := [0, 4, -3, 8, -6, 12, 6, -10, 16, 10, -14, 20, 14, -18, 24, 22]
## Desert day: one full dawn -> noon -> dusk cycle every DAY_LEN seconds.
const DAY_LEN := 300.0
## Highest lane index your record can reach in each act. Win the act's final to go further.
const ACT_CAP := [0, 3, 8, 11, 15]
## podium = hits needed for [1st, 2nd, 3rd]. wind = typical crosswind on the day.
const EVENTS := [
	{"id": "fair", "act": 1, "name": "Fair Turkey Shoot", "dist": 50, "shots": 10, "dur": 20.0, "cash": 40.0, "rep": 1, "need": {"record": 50}, "podium": [7, 5, 3], "wind": 0.0},
	{"id": "hood", "act": 1, "name": "Neighbourhood Cup", "dist": 75, "shots": 10, "dur": 25.0, "cash": 90.0, "rep": 2, "need": {"record": 75}, "podium": [7, 5, 4], "wind": 0.0},
	{"id": "club", "act": 1, "name": "Local Club Shoot", "dist": 100, "shots": 12, "dur": 30.0, "cash": 250.0, "rep": 5, "need": {"record": 100, "aim": 10}, "podium": [10, 8, 6], "wind": 0.0, "final": true},
	{"id": "county", "act": 2, "name": "County Championship", "dist": 200, "shots": 12, "dur": 35.0, "cash": 700.0, "rep": 4, "need": {"record": 200}, "podium": [8, 6, 4], "wind": 5.0},
	{"id": "steel", "act": 2, "name": "Steel Challenge", "dist": 275, "shots": 12, "dur": 40.0, "cash": 1600.0, "rep": 6, "need": {"record": 275, "steadiness": 4}, "podium": [8, 6, 5], "wind": 7.0},
	{"id": "state", "act": 2, "name": "State Long-Range Cup", "dist": 500, "shots": 15, "dur": 60.0, "cash": 9000.0, "rep": 15, "need": {"record": 500, "aim": 20}, "podium": [11, 9, 7], "wind": 8.0, "final": true},
	{"id": "invit", "act": 3, "name": "Sponsor Invitational", "dist": 600, "shots": 15, "dur": 60.0, "cash": 30000.0, "rep": 12, "need": {"record": 600}, "podium": [10, 8, 6], "wind": 9.0},
	{"id": "qual", "act": 3, "name": "Nationals Qualifier", "dist": 800, "shots": 15, "dur": 70.0, "cash": 70000.0, "rep": 18, "need": {"record": 800, "steadiness": 15}, "podium": [10, 8, 6], "wind": 10.0},
	{"id": "claymasters", "act": 3, "name": "Clay Masters", "dist": 500, "shots": 15, "dur": 50.0, "cash": 45000.0, "rep": 14, "need": {"record": 600}, "podium": [10, 8, 6], "wind": 7.0, "target": "clay"},
	{"id": "nationals", "act": 3, "name": "National Championship", "dist": 1000, "shots": 20, "dur": 90.0, "cash": 250000.0, "rep": 40, "need": {"record": 1000, "aim": 28}, "podium": [14, 11, 9], "wind": 11.0, "final": true},
	{"id": "intl", "act": 4, "name": "International Cup", "dist": 1500, "shots": 20, "dur": 90.0, "cash": 900000.0, "rep": 50, "need": {"record": 1500}, "podium": [12, 10, 8], "wind": 10.0},
	{"id": "movers", "act": 4, "name": "Moving Target Open", "dist": 1000, "shots": 20, "dur": 80.0, "cash": 1500000.0, "rep": 40, "need": {"record": 1250}, "podium": [11, 9, 7], "wind": 8.0, "target": "mover"},
	{"id": "protour", "act": 4, "name": "Pro Tour Finals", "dist": 1750, "shots": 20, "dur": 100.0, "cash": 3000000.0, "rep": 60, "need": {"record": 1750, "aim": 32}, "podium": [11, 9, 7], "wind": 9.0},
	{"id": "world", "act": 4, "name": "World Championship", "dist": 2000, "shots": 20, "dur": 120.0, "cash": 5000000.0, "rep": 100, "need": {"record": 2000, "aim": 36, "steadiness": 26}, "podium": [14, 11, 9], "wind": 10.0, "final": true},
]
## Holiday Cup: three events per act (only that act's set is shown). Pays cash and Presents,
## never moves you to a new act, and stays open after you've won the game.
const HOLIDAY_EVENTS := [
	{"id": "hol1a", "act": 1, "holiday": true, "name": "Snowman Shootout", "dist": 50, "shots": 10, "dur": 20.0, "cash": 30.0, "rep": 1, "presents": 3, "need": {"record": 50}, "podium": [7, 5, 3], "wind": 0.0, "target": "gift"},
	{"id": "hol1b", "act": 1, "holiday": true, "name": "Ornament Open", "dist": 75, "shots": 10, "dur": 25.0, "cash": 60.0, "rep": 1, "presents": 5, "need": {"record": 75}, "podium": [7, 5, 4], "wind": 0.0, "target": "ornament"},
	{"id": "hol1c", "act": 1, "holiday": true, "cup": true, "name": "Holiday Cup", "dist": 100, "shots": 12, "dur": 30.0, "cash": 150.0, "rep": 2, "presents": 10, "need": {"record": 100}, "podium": [10, 8, 6], "wind": 0.0, "target": "gift"},
	{"id": "hol2a", "act": 2, "holiday": true, "name": "Snowman Shootout", "dist": 200, "shots": 12, "dur": 35.0, "cash": 400.0, "rep": 2, "presents": 3, "need": {"record": 200}, "podium": [8, 6, 4], "wind": 5.0, "target": "gift"},
	{"id": "hol2b", "act": 2, "holiday": true, "name": "Ornament Open", "dist": 275, "shots": 12, "dur": 40.0, "cash": 900.0, "rep": 3, "presents": 5, "need": {"record": 275}, "podium": [8, 6, 5], "wind": 6.0, "target": "ornament"},
	{"id": "hol2c", "act": 2, "holiday": true, "cup": true, "name": "Holiday Cup", "dist": 350, "shots": 15, "dur": 50.0, "cash": 2000.0, "rep": 4, "presents": 10, "need": {"record": 350}, "podium": [11, 9, 7], "wind": 6.0, "target": "gift"},
	{"id": "hol3a", "act": 3, "holiday": true, "name": "Snowman Shootout", "dist": 600, "shots": 15, "dur": 60.0, "cash": 15000.0, "rep": 4, "presents": 3, "need": {"record": 600}, "podium": [10, 8, 6], "wind": 8.0, "target": "gift"},
	{"id": "hol3b", "act": 3, "holiday": true, "name": "Ornament Open", "dist": 800, "shots": 15, "dur": 70.0, "cash": 35000.0, "rep": 5, "presents": 5, "need": {"record": 800}, "podium": [10, 8, 6], "wind": 9.0, "target": "ornament"},
	{"id": "hol3c", "act": 3, "holiday": true, "cup": true, "name": "Holiday Cup", "dist": 1000, "shots": 20, "dur": 90.0, "cash": 90000.0, "rep": 8, "presents": 10, "need": {"record": 1000}, "podium": [14, 11, 9], "wind": 9.0, "target": "gift"},
	{"id": "hol4a", "act": 4, "holiday": true, "name": "Snowman Shootout", "dist": 1250, "shots": 20, "dur": 80.0, "cash": 450000.0, "rep": 8, "presents": 3, "need": {"record": 1250}, "podium": [12, 10, 8], "wind": 9.0, "target": "gift"},
	{"id": "hol4b", "act": 4, "holiday": true, "name": "Ornament Open", "dist": 1500, "shots": 20, "dur": 90.0, "cash": 700000.0, "rep": 10, "presents": 5, "need": {"record": 1500}, "podium": [12, 10, 8], "wind": 9.0, "target": "ornament"},
	{"id": "hol4c", "act": 4, "holiday": true, "cup": true, "name": "Holiday Cup", "dist": 1750, "shots": 20, "dur": 100.0, "cash": 1500000.0, "rep": 12, "presents": 10, "need": {"record": 1750}, "podium": [14, 11, 9], "wind": 9.0, "target": "gift"},
]
const PLACE_SHARE := [0.1, 1.0, 0.5, 0.25]  ## reward share for [no podium, 1st, 2nd, 3rd]

## Rivals: named opponents on the leaderboard. Each event's field scores around its podium
## numbers, then the conditions you enter with push a rival up or down (see rival_mod).
## Beat a rival `settle` times to settle the rivalry and earn their gift.
const RIVALS := {
	"dale": {"name": "Dale Pruitt", "act": 1, "settle": 3,
		"blurb": "Steady up close, cracks at 100m and beyond",
		"gift": "Dale's shooting bag: +2% hit chance",
		"win": ["Back to the backyard, kid.", "That's how my granddad did it.", "Want me to set up your targets too?"],
		"lose": ["Must've been the sun in my eyes.", "Huh. Lucky streak.", "Alright, alright. Not bad."],
		"settled": "Fine. You earned this. Don't tell the guys at the club."},
	"rosa": {"name": "Rosa Vega", "act": 2, "settle": 3,
		"blurb": "Unbothered by heat, rattled by strong wind",
		"gift": "Rosa's shade trick: -30% heat shimmer",
		"win": ["The mesa doesn't forgive.", "Heat's just weather. Shoot through it.", "Come back at noon."],
		"lose": ["That wind had my number.", "Okay. You can read a flag.", "Hm. Well shot."],
		"settled": "You shoot like a local now. Here, this keeps the shimmer off your glass."},
	"henrik": {"name": "Henrik Aas", "act": 3, "settle": 3,
		"blurb": "Masters slopes, hates shooting in the rain",
		"gift": "Henrik's angle notes: -20% slope effect",
		"win": ["The mountain decides. Today it chose me.", "Patience. You have none.", "Again tomorrow."],
		"lose": ["Wet powder, wet gloves. No excuses.", "Good. Very good.", "The rain likes you more than me."],
		"settled": "Forty years of notes. Uphill, downhill. Take them."},
	"ingrid": {"name": "Ingrid Solheim", "act": 4, "settle": 3,
		"blurb": "Fast in the cold, shaky when a squall rolls in",
		"gift": "Ingrid's cold hands: -30% squall effect",
		"win": ["Too slow.", "Cold is a skill. Learn it.", "Next."],
		"lose": ["I couldn't see. Neither could you. You still hit.", "Hm.", "Fine. Again."],
		"settled": "Biathlon trick. Breathe out, shoot between gusts. It's yours."},
	"cal": {"name": "Cal \"Clutch\" Mercer", "act": 0, "settle": 4,
		"blurb": "Sponsored star. Shows up at every final, sharper every act",
		"gift": "Cal's sponsor deal: +10% cash per hit",
		"win": ["Smile for the cameras, rookie.", "They call me Clutch for a reason.", "Nice try. Sign my hat?"],
		"lose": ["Equipment failure. Obviously.", "My sponsor is NOT going to like this.", "...Enjoy it while it lasts."],
		"settled": "Okay. OKAY. You're the real deal. My sponsor wants you now. Take the deal."},
}
const FIELD_NAMES := ["J. Okafor", "M. Lindqvist", "T. Brennan", "A. Novak", "R. Kowalski", "S. Moreau", "K. Ito", "L. Haddad"]
## After entering an event you must wait before entering it again, and repeat wins pay less,
## so events are milestones rather than a farm.
const EVENT_COOLDOWN := 180.0
const REPEAT_CASH := 0.5

# ---------------------------------------------------------------- ammo bench
const BATCH := 25
const AMMO := [
	{"id": "match", "name": "Match Grade", "desc": "+12% hit chance", "act": 2, "unlock": 3, "price": 25.0},
	{"id": "tracer", "name": "Tracer", "desc": "+60% stat XP", "act": 2, "unlock": 5, "price": 20.0},
	{"id": "heavy", "name": "Heavy Grain", "desc": "-50% wind effect", "act": 2, "unlock": 8, "price": 40.0},
	{"id": "hand", "name": "Hand-loaded", "desc": "+80% cash per hit", "act": 3, "unlock": 20, "price": 120.0},
	{"id": "rapid", "name": "Rapid-cycle", "desc": "-35% shot time", "act": 3, "unlock": 30, "price": 160.0},
	{"id": "gold", "name": "Gold-tip", "desc": "Bullseyes pay x10", "act": 4, "unlock": 60, "price": 600.0},
]
const AMMO_COLOR := {
	"": Color(1.0, 0.95, 0.75, 0.85), "match": Color("#e6eef5"), "tracer": Color("#ff9a72"),
	"heavy": Color("#b2bccf"), "hand": Color("#ffe27a"), "rapid": Color("#c3e6fb"), "gold": Color("#ffe27a"),
}
const MASTERY_MAX := 10

var cash := 0.0
var total_earned := 0.0
var rep := 0
var act := 1
var won := false
var day_t := 0.15         ## desert time of day, 0 = dawn, 0.5 = noon, 1 = dusk
var _squall := 0.0        ## winter snow squall intensity 0..1
var _squall_on := false
var _squall_timer := 40.0
var achieved := {}        ## achievement id -> true
var flags := {}           ## one-off feats: lead_target, underdog, quick_draw, diy, hired_hand
var bull_streak := 0      ## consecutive bullseye shots
var best_bull_streak := 0
var equipped := {"rifle": "rifle_default", "outfit": "outfit_default", "acc": "acc_none"}
var _ach_timer := 0.0
var play_time := 0.0
var shots := 0
var hits := 0
var bullseyes := 0
var best_hit := 0.0
var stats := {}
var levels := {}
var distance := 25.0
var lane := 0
var frontier := 0          ## highest unlocked lane index (= your record)
var frontier_clears := 0   ## hits landed at the record lane toward the next unlock
var streak := 0
var best_streak := 0
## Crosswind in mph. Positive blows left -> right.
var wind := 0.0
var _wind_target := 0.0
var _wind_timer := 0.0
var _wind_t := 0.0
var target_hp := 0
var target_max := 10
var target_type := "paper"     ## type the player has selected (used for the next setup)
var current_type := "paper"    ## type of the target standing right now
var setup_progress := 0.0
var setting_up := false
var shot_timer := 0.0
var time_scale := 1.0
## events
var away := {}             ## event the shooter is currently at (empty = on the range)
var away_left := 0.0
var away_odds := 1.0       ## win chance when the event was entered
var away_p := 0.5          ## hit chance locked in at entry (used to simulate the event)
var away_field: Array = []
var match_live := false    ## the player is shooting the event in the scope minigame  ## rival field locked in at entry
var event_wins := {}       ## id -> number of 1st places
var rival_beats := {}      ## rival id -> times you finished above them
var raining := false       ## set by the range view (spring/autumn showers)
var event_cooldown := {}   ## id -> seconds until it can be entered again
## ammo
var ammo_unlocked := {}    ## id -> true
var mastery := {}          ## id -> {"lvl", "xp"}
var loaded := ""           ## the ONE active ammo type ("" = standard rounds)
var rounds := 0             ## rounds left of the active type
var ammo_stock := {}        ## id -> rounds owned of the other (inactive) types
## Visual systems bump this while an animation must finish before the next target.
var busy := 0
## Dev/screenshot runs set this so they never touch the real save.
var no_save := false
## True on the title screen: the simulation waits.
var paused := false
## Set before reloading the scene for a new act's range, so it doesn't show the title screen.
var cocoa_left := 0.0      ## seconds of Hot Cocoa XP boost remaining
var presents := 0          ## holiday currency, from gift boxes and the Holiday Cup
var holiday_owned := {}    ## cosmetic id -> true, bought with Presents
var holiday_forced := false  ## dev: --holiday opens the event outside December
var visit := 0             ## act index of the range you travelled back to (0 = your current act's)
var arrived_by_visit := false  ## the next scene arrival is a trip, not an act-up
var skip_title := false
## Trailer only: the next shot is a guaranteed bullseye.
var force_bull := false
var _bull_next := false
var tips_seen := {}
var _save_timer := 0.0


func _ready() -> void:
	_init_state()
	load_game()
	check_achievements(true)


func _init_state() -> void:
	for k in STATS:
		stats[k] = {"lvl": 1, "xp": 0.0}
	for u in UPGRADES:
		levels[u.id] = 0
	for a in AMMO:
		mastery[a.id] = {"lvl": 1, "xp": 0.0}


# ---------------------------------------------------------------- derived values

func lvl(id: String) -> int:
	return int(levels.get(id, 0))


func stat(id: String) -> int:
	return int(stats[id].lvl)


func max_range() -> float:
	## Length of the visible field: the zone that fits the next locked lane.
	var nxt: int = LANES[mini(frontier + 1, LANES.size() - 1)]
	for z in ZONES:
		if z >= nxt:
			return float(z)
	return float(ZONES[-1])


func set_lane(i: int) -> void:
	lane = clampi(i, 0, frontier)
	distance = float(LANES[lane])


## Hits you must land at your record lane to unlock the next one.
func clears_needed() -> int:
	return 8 + frontier * 6


func at_max_lane() -> bool:
	return frontier >= LANES.size() - 1


## True when the record can't go further until you win this act's final event.
func at_act_cap() -> bool:
	return frontier >= ACT_CAP[act] and not at_max_lane()


func act_final() -> Dictionary:
	for e in EVENTS:
		if e.act == act and e.get("final", false):
			return e
	return {}


func streak_mult(s: int = -1) -> float:
	if s < 0:
		s = streak
	return minf(STREAK_CAP, 1.0 + s * STREAK_STEP)


# ---------------------------------------------------------------- ranges

## The act whose range you are standing at. Normally your current act, but you can
## travel back to any range you've already unlocked (progress stays with `act`).
func range_act() -> int:
	return visit if visit >= 1 and visit <= act else act


func visiting() -> bool:
	return range_act() != act or at_holiday()


func holiday_active() -> bool:
	if holiday_forced:
		return true
	var d := Time.get_date_dict_from_system()
	return d.month == 12 or (d.month == 1 and d.day <= 6)


func at_holiday() -> bool:
	return visit == HOLIDAY_VISIT and holiday_active()


## Header title for the range you're standing at.
func range_title() -> String:
	return HOLIDAY_TITLE if at_holiday() else ACT_TITLES[range_act()]


func venue_id(a: int = -1) -> String:
	if a < 0 and at_holiday():
		return "holiday"
	return ACT_VENUE[range_act() if a < 0 else a]


## Portrait icon name, festive while the holiday event is on.
func portrait(name: String) -> String:
	return name + ("_xmas" if holiday_active() else "")


func venue() -> Dictionary:
	return VENUES[venue_id()]


func act_name() -> String:
	return ACT_TITLES[act]


# ---------------------------------------------------------------- desert: day cycle + heat mirage

func is_twist(t: String) -> bool:
	return venue().twist == t


## 0..1, how hot the air is right now (peaks at noon, gone at dawn/dusk).
func heat() -> float:
	if not is_twist("mirage"):
		return 0.0
	var sun := sin(PI * day_t)
	return clampf((sun - 0.55) / 0.45, 0.0, 1.0)  # mornings and evenings stay calm


## Hit chance lost to mirage: nothing up close, a lot at long range in the midday heat.
func mirage_penalty(d: float = -1.0) -> float:
	if d < 0.0:
		d = distance
	return minf(0.35, heat() * 0.28 * pow(d / 500.0, 1.2)) * (0.7 if rival_settled("rosa") else 1.0)


# ---------------------------------------------------------------- mountain: lane slopes

## Angle of the lane at distance d (0 outside Alpine Ridge).
func slope_of(d: float = -1.0) -> int:
	if not is_twist("slope"):
		return 0
	if d < 0.0:
		d = distance
	var i := LANES.find(int(d))
	return LANE_ANGLES[i] if i >= 0 else 0


## Hit chance lost to the angle: steep + far is hard, gentle slopes barely matter.
func slope_penalty(d: float = -1.0) -> float:
	if d < 0.0:
		d = distance
	var a := absf(slope_of(d))
	var red := maxf(0.2, 1.0 - 0.13 * lvl("cosine")) * (0.8 if rival_settled("henrik") else 1.0)
	return minf(0.4, pow(a / 24.0, 1.4) * 0.32 * minf(1.6, 0.4 + d / 800.0)) * red


## Thin-air bonus: steep lanes pay more.
func slope_bonus(d: float = -1.0) -> float:
	return 1.0 + absf(slope_of(d)) / 24.0 * 0.6


# ---------------------------------------------------------------- winter: snow squalls

## 0..1 how hard it's snowing right now (squalls come and go).
func squall() -> float:
	return _squall if is_twist("squall") else 0.0


## Hit chance lost while a squall hides the far targets.
func squall_penalty(d: float = -1.0) -> float:
	if d < 0.0:
		d = distance
	return minf(0.35, squall() * 0.3 * pow(d / 800.0, 1.1)) * (0.7 if rival_settled("ingrid") else 1.0)


func _update_squall(delta: float) -> void:
	if not is_twist("squall"):
		_squall = 0.0
		return
	_squall_timer -= delta
	if _squall_timer <= 0.0:
		# calm spells between squalls; squalls last 25-45 s
		_squall_on = not _squall_on
		_squall_timer = randf_range(25.0, 45.0) if _squall_on else randf_range(45.0, 90.0)
		if _squall_on:
			gust.emit()
	_squall = move_toward(_squall, 1.0 if _squall_on else 0.0, delta / 6.0)


func time_of_day_name() -> String:
	if day_t < 0.18:
		return "Dawn"
	if day_t < 0.4:
		return "Morning"
	if day_t < 0.6:
		return "Noon"
	if day_t < 0.82:
		return "Afternoon"
	return "Dusk"


func shot_interval() -> float:
	# Smooth Bolt: -8% per level for the first 8 levels, then -3% per level
	var b := lvl("bolt")
	var t := 2.4 * pow(0.97, stat("handling") - 1) * pow(0.92, mini(b, 8)) * pow(0.97, maxi(0, b - 8))
	if ammo_on("rapid"):
		t *= 1.0 - minf(0.6, 0.35 * ammo_power("rapid"))
	return maxf(0.3, t)


func setup_time() -> float:
	return 2.2 / (1.0 + (stat("fieldcraft") - 1) * 0.12) / (1.0 + 0.25 * maxi(0, lvl("hand") - 1))


func durability(type: String = "") -> int:
	if type == "":
		type = target_type
	match type:
		"steel":
			return 3 * (10 + 5 * lvl("paper"))
		"clay", "ornament":
			return 5
		"mover":
			return 15 + 5 * lvl("paper")
	return 10 + 5 * lvl("paper")


func target_def(id: String) -> Dictionary:
	for t in TARGETS:
		if t.id == id:
			return t
	return TARGETS[0]


func target_available(t: Dictionary) -> bool:
	if t.get("holiday", false):
		return at_holiday()
	return act >= t.act


## Type that shooting stats apply to: the standing target, else the selected one.
func active_type() -> String:
	return current_type if target_hp > 0 else target_type


func cycle_target_type(dir: int = 1) -> void:
	var avail := []
	for t in TARGETS:
		if target_available(t):
			avail.append(t.id)
	var i := avail.find(target_type)
	target_type = avail[posmod(i + dir, avail.size())]


## Hit chance at distance d. Pass w to evaluate a different crosswind (events), else the live wind.
## type picks the target kind (defaults to the one in play).
func hit_chance(d: float = -1.0, w: float = INF, type: String = "") -> float:
	if d < 0.0:
		d = distance
	if type == "":
		type = active_type()
	var c := 0.58 + (stat("aim") - 1) * 0.025 + (0.05 + 0.015 * (lvl("bipod") - 1) if lvl("bipod") > 0 else 0.0)
	c += 0.02 * lvl("spotter")
	c += 0.02 if rival_settled("dale") else 0.0
	c += float(target_def(type).hit)
	c += 0.015 * lvl("trigger")
	c -= d * SCOPE_PENALTY[lvl("scope")] / 100.0 * pow(0.96, lvl("rangefinder"))
	c -= wind_penalty(d, w)
	c -= mirage_penalty(d)
	c -= slope_penalty(d)
	c -= squall_penalty(d)
	if ammo_on("match"):
		c += 0.12 * ammo_power("match")
	return clampf(c, 0.05, 0.98)


func bullseye_chance(type: String = "") -> float:
	if type == "":
		type = active_type()
	var b := 0.06 + (stat("aim") - 1) * 0.004
	if ammo_on("gold"):
		b += 0.05 * ammo_power("gold")
	b *= float(target_def(type).bull)
	return minf(0.5, b)


func cash_per_hit(d: float = -1.0, type: String = "") -> float:
	if d < 0.0:
		d = distance
	if type == "":
		type = active_type()
	var v := pow(1.0 + d / 25.0, 1.15) * pow(1.35, lvl("rifle")) * float(target_def(type).value) * slope_bonus(d) * (1.1 if rival_settled("cal") else 1.0)
	if ammo_on("hand"):
		v *= 1.0 + 0.8 * ammo_power("hand")
	return v


func xp_mult() -> float:
	var m := 1.5 if cocoa_left > 0.0 else 1.0
	return m * (1.0 + 0.6 * ammo_power("tracer")) if ammo_on("tracer") else m


func xp_needed(level: int) -> float:
	return 8.0 * pow(1.22, level - 1)


# ---------------------------------------------------------------- wind

func wind_on() -> bool:
	return frontier >= WIND_LANE


func wind_max() -> float:
	if not wind_on():
		return 0.0
	var m := minf(18.0, 7.0 + (frontier - WIND_LANE) * 1.1)
	return m * (0.6 if is_twist("mirage") else 1.0)  # the desert's enemy is heat, not wind


## Steadiness, wind flags and heavy ammo all shrink how much wind matters.
func wind_reduction() -> float:
	var r := pow(0.92, lvl("flags")) / (1.0 + (stat("steadiness") - 1) * 0.035)
	r *= pow(0.92, lvl("spotter"))
	if ammo_on("heavy"):
		r *= 1.0 - minf(0.9, 0.5 * ammo_power("heavy"))
	return r


## Hit-chance lost to wind. Grows fast with distance: a breeze barely matters at 50m, a lot at 600m.
func wind_penalty(d: float = -1.0, w: float = INF) -> float:
	if d < 0.0:
		d = distance
	if is_inf(w):
		w = wind
	return minf(0.75, absf(w) / 10.0 * pow(d / 500.0, 1.25) * 0.5) * wind_reduction()


## 0 calm, 1 breeze, 2 strong (drives the windsock)
func wind_level() -> int:
	var w := absf(wind)
	return 0 if w < 3.0 else (1 if w < 9.0 else 2)


func _update_wind(delta: float) -> void:
	_wind_t += delta
	if not wind_on():
		wind = move_toward(wind, 0.0, delta * 2.0)
		return
	_wind_timer -= delta
	if _wind_timer <= 0.0:
		_wind_timer = randf_range(10.0, 26.0)
		if randf() < 0.3:
			_wind_target = randf_range(-1.5, 1.5)  # calm spell: your window for long shots
		else:
			var dir := -1.0 if randf() < 0.5 else 1.0
			var t := dir * randf_range(0.35, 1.0) * wind_max()
			if absf(t) - absf(_wind_target) > 5.0:
				gust.emit()
			_wind_target = t
	# drift toward the target, plus small gusty wobble on top
	var wobble := (sin(_wind_t * 0.9) * 0.6 + sin(_wind_t * 2.7) * 0.3) * absf(_wind_target) * 0.12
	wind = move_toward(wind, _wind_target, delta * 1.2) + wobble * delta * 3.0


# ---------------------------------------------------------------- shop

func upgrade_def(id: String) -> Dictionary:
	for u in UPGRADES:
		if u.id == id:
			return u
	return {}


func upgrade_max(u: Dictionary) -> int:
	return u.costs.size() if u.has("costs") else int(u.max)


func upgrade_cost(u: Dictionary) -> float:
	var l := lvl(u.id)
	if l >= upgrade_max(u):
		return INF
	if u.has("costs"):
		return u.costs[l]
	return u.base * pow(u.growth, l)


func upgrade_available(u: Dictionary) -> bool:
	return act >= int(u.get("act", 1)) and (not u.has("venue") or u.venue == venue_id())


func can_buy(u: Dictionary) -> bool:
	return upgrade_available(u) and cash >= upgrade_cost(u)


func buy(id: String) -> bool:
	var u := upgrade_def(id)
	if u.is_empty() or not can_buy(u):
		return false
	cash -= upgrade_cost(u)
	levels[id] = lvl(id) + 1
	if id == "hand":
		flags["hired_hand"] = true
	bought.emit(id, lvl(id))
	save_game()
	return true


# ---------------------------------------------------------------- events

## Every event, holiday and regular (holiday ones are hidden outside the event).
func all_events() -> Array:
	return HOLIDAY_EVENTS + EVENTS  # holiday first, so the event is easy to find


func event_def(id: String) -> Dictionary:
	for e in all_events():
		if e.id == id:
			return e
	return {}


func event_visible(ev: Dictionary) -> bool:
	if ev.get("holiday", false):
		return holiday_active() and ev.act == act
	return ev.act <= act


## List of unmet requirements as short strings (empty = can enter).
func event_missing(ev: Dictionary) -> Array:
	var out := []
	for k in ev.need:
		var v: int = ev.need[k]
		if k == "record":
			if LANES[frontier] < v:
				out.append("Record %dm" % v)
		elif stat(k) < v:
			out.append("%s %d" % [STATS[k].name, v])
	return out


func can_enter(ev: Dictionary) -> bool:
	return away.is_empty() and event_visible(ev) and event_missing(ev).is_empty() \
		and (not won or ev.get("holiday", false)) and cooldown_left(ev) <= 0.0


func cooldown_left(ev: Dictionary) -> float:
	return float(event_cooldown.get(ev.id, 0.0))


func event_hit_chance(ev: Dictionary) -> float:
	return hit_chance(float(ev.dist), float(ev.wind), ev.get("target", "paper"))


## Chance of at least `need` hits out of n (binomial tail).
static func binom_at_least(n: int, p: float, need: int) -> float:
	var total := 0.0
	for k in range(need, n + 1):
		var c := 1.0
		for i in k:
			c = c * float(n - i) / float(i + 1)
		total += c * pow(p, k) * pow(1.0 - p, n - k)
	return clampf(total, 0.0, 1.0)


func event_win_chance(ev: Dictionary) -> float:
	# rival scores wobble by -1..+1, so average the three thresholds
	var need := best_rival_score(ev) + 1
	var n := int(ev.shots)
	var p := event_hit_chance(ev)
	return (binom_at_least(n, p, need - 1) + binom_at_least(n, p, need) + binom_at_least(n, p, need + 1)) / 3.0


# ---------------------------------------------------------------- rivals

func rival_settled(id: String) -> bool:
	return int(rival_beats.get(id, 0)) >= int(RIVALS[id].settle)


## The named rivals in an event: Cal at every final, plus the act's own rival everywhere.
func event_rivals(ev: Dictionary) -> Array:
	var out := []
	if ev.get("final", false) or ev.get("cup", false):
		out.append("cal")
	for k in RIVALS:
		if RIVALS[k].act == ev.act:
			out.append(k)
	return out


## How today's conditions push a rival's score: [hits, reason or ""].
func rival_mod(id: String, ev: Dictionary) -> Array:
	match id:
		"dale":
			if ev.dist >= 100:
				return [-2, "Dale cracks at 100m"]
		"rosa":
			if absf(wind) >= 6.0:
				return [-2, "Rosa is rattled by the wind"]
			if heat() > 0.5:
				return [1, "Rosa loves the heat"]
		"henrik":
			if raining:
				return [-2, "Henrik hates the rain"]
		"ingrid":
			if squall() > 0.3:
				return [-2, "Ingrid can't see in the squall"]
			if is_twist("squall") and squall() < 0.05:
				return [1, "Calm and cold: Ingrid's weather"]
		"cal":
			if ev.act >= 4:
				return [2, "Cal is at his peak"]
			if ev.act >= 2:
				return [1, "Cal is in top form"]
	return [0, ""]


## Opponents as [{id, name, base}], strongest slot first. Base scores sit on the podium
## lines (podium[i] - 1), so beating the top slot means hitting at least podium[0].
func event_field(ev: Dictionary) -> Array:
	var named := event_rivals(ev)
	var field := []
	for i in 3:
		var base: int = int(ev.podium[i]) - 1
		if i < named.size():
			var rid: String = named[i]
			field.append({"id": rid, "name": RIVALS[rid].name, "pic": "rival_" + rid, "base": base + int(rival_mod(rid, ev)[0])})
		else:
			var k: int = absi(hash(ev.id)) + i * 3
			field.append({"id": "", "name": FIELD_NAMES[k % FIELD_NAMES.size()], "pic": "field_%d" % (k % FIELD_NAMES.size()), "base": base})
	return field


func best_rival_score(ev: Dictionary) -> int:
	var best := 0
	for o in event_field(ev):
		best = maxi(best, int(o.base))
	return best


func enter_event(id: String) -> bool:
	var ev := event_def(id)
	if ev.is_empty() or not can_enter(ev):
		return false
	away = ev
	away_left = float(ev.dur)
	away_odds = event_win_chance(ev)
	away_p = event_hit_chance(ev)  # conditions lock in when you enter: picking a calm dawn pays off
	away_field = event_field(ev)   # ...and so do your rivals' moods
	event_cooldown[ev.id] = EVENT_COOLDOWN + float(ev.dur)
	setting_up = false
	event_started.emit(ev)
	return true


## Leaderboard order: most hits first; on a tie the rival ranks above you.
static func _board_order(a: Dictionary, b: Dictionary) -> bool:
	if a.hits != b.hits:
		return a.hits > b.hits
	return b.id == "you" and a.id != "you"


## End the match the player shot in the minigame (hits = their score).
func finish_match(hits: int) -> void:
	if away.is_empty():
		return
	match_live = false
	_finish_event(hits)


## Score the event. hits < 0 simulates every shot from the hit chance locked in at entry.
func _finish_event(hits: int = -1) -> void:
	var ev := away
	var p := away_p
	var n: int = ev.shots
	var h := 0
	for i in n:
		if hits < 0 and randf() < p:
			h += 1
		_use_round()
	if hits >= 0:
		h = clampi(hits, 0, n)
	# rivals shoot too: each wobbles -1..+1 around their form on the day
	var board := []
	for o in away_field:
		board.append({"id": o.id, "name": o.name, "pic": o.get("pic", ""), "hits": clampi(int(o.base) + randi_range(-1, 1), 0, n)})
	var above := 0
	var beaten := []
	var settled := []
	for o in board:
		if o.hits >= h:
			above += 1  # ties go to the rival
		elif o.id != "":
			beaten.append(o.id)
	var place := above + 1 if above < 3 else 0
	for rid in beaten:
		var was := rival_settled(rid)
		rival_beats[rid] = int(rival_beats.get(rid, 0)) + 1
		if not was and rival_settled(rid):
			settled.append(rid)
	board.append({"id": "you", "name": "You", "hits": h})
	board.sort_custom(_board_order)
	var already_won := int(event_wins.get(ev.id, 0)) > 0
	var first_win: bool = place == 1 and not already_won
	var share: float = PLACE_SHARE[place]
	var c: float = ev.cash * share
	var r := int(round(ev.rep * share)) if place > 0 else 0
	if first_win:
		r *= 2  # first win of an event counts double for reputation
	elif already_won:
		c *= REPEAT_CASH  # you've proven yourself here: smaller purse, little extra fame
		r = 1 if place == 1 else 0
	cash += c
	total_earned += c
	rep += r
	add_xp("aim", n * (1.0 + ev.dist / 100.0) * 0.5 * xp_mult())
	if place == 1:
		event_wins[ev.id] = int(event_wins.get(ev.id, 0)) + 1
		if away_odds < 0.2:
			flags["underdog"] = true
		if ev.id == "world":
			if play_time < 4.0 * 3600.0:
				flags["quick_draw"] = true
			if not flags.get("hired_hand", false) and lvl("hand") == 0:
				flags["diy"] = true
	var gifts := 0
	if ev.get("holiday", false) and place > 0:
		gifts = maxi(1, int(round(int(ev.presents) * PLACE_SHARE[place])))
		presents += gifts
	var res := {"event": ev, "hits": h, "shots": n, "place": place, "cash": c, "rep": r, "first": first_win, "act_up": false, "won_game": false,
		"presents": gifts,
		"board": board, "beaten": beaten, "settled": settled}
	away = {}
	away_left = 0.0
	if place == 1 and ev.get("final", false) and ev.act == act:
		if act < 4:
			act += 1
			visit = 0  # a new act always takes you to its new range
			res.act_up = true
		else:
			won = true
			res.won_game = true
	event_finished.emit(res)
	if res.act_up:
		act_changed.emit(act)
	if res.won_game:
		game_won.emit()
	save_game()


# ---------------------------------------------------------------- ammo

func ammo_def(id: String) -> Dictionary:
	for a in AMMO:
		if a.id == id:
			return a
	return {}


func ammo_on(id: String) -> bool:
	return loaded == id and rounds > 0


func ammo_power(id: String) -> float:
	return 1.0 + 0.15 * (int(mastery[id].lvl) - 1)


func ammo_price(a: Dictionary) -> float:
	return a.price * pow(1.0 + frontier, 1.25) * pow(0.9, lvl("press"))


func ammo_available(a: Dictionary) -> bool:
	return act >= a.act


func unlock_ammo(id: String) -> bool:
	var a := ammo_def(id)
	if a.is_empty() or ammo_unlocked.has(id) or not ammo_available(a) or rep < a.unlock:
		return false
	rep -= int(a.unlock)
	ammo_unlocked[id] = true
	ammo_changed.emit()
	save_game()
	return true


## Rounds owned of a type (active or not).
func ammo_count(id: String) -> int:
	return rounds if id == loaded else int(ammo_stock.get(id, 0))


## Buy a box. It goes into that type's stock; it never replaces the ammo you chose.
## (Only if nothing is active yet does the new box become active, for convenience.)
func buy_ammo(id: String) -> bool:
	var a := ammo_def(id)
	if not ammo_unlocked.has(id) or cash < ammo_price(a):
		return false
	cash -= ammo_price(a)
	if loaded == "":
		loaded = id
	if id == loaded:
		rounds += BATCH
	else:
		ammo_stock[id] = int(ammo_stock.get(id, 0)) + BATCH
	ammo_changed.emit()
	return true


## Make `id` the one active type (leftover rounds of the old type stay in stock).
## Selecting the active type again switches back to standard rounds.
func select_ammo(id: String) -> void:
	if id != "" and not ammo_unlocked.has(id):
		return
	if loaded != "":
		ammo_stock[loaded] = rounds
	loaded = "" if id == loaded else id
	rounds = int(ammo_stock.get(loaded, 0)) if loaded != "" else 0
	if loaded != "":
		ammo_stock.erase(loaded)
	ammo_changed.emit()


## Buy a box and make it the active type (used by the bot and dev tools).
func load_ammo(id: String) -> bool:
	if not buy_ammo(id):
		return false
	if loaded != id:
		select_ammo(id)
	return true


func mastery_needed(level: int) -> float:
	return 40.0 * level


func _use_round() -> void:
	if rounds <= 0 or loaded == "":
		return
	rounds -= 1
	var m: Dictionary = mastery[loaded]
	if m.lvl < MASTERY_MAX:
		m.xp += 1.0
		if m.xp >= mastery_needed(m.lvl):
			m.xp -= mastery_needed(m.lvl)
			m.lvl += 1
			ammo_mastered.emit(loaded, m.lvl)
	if rounds == 0:
		ammo_changed.emit()


# ---------------------------------------------------------------- simulation

func _process(delta: float) -> void:
	if paused:
		return
	delta *= time_scale
	play_time += delta
	_update_wind(delta)
	if is_twist("mirage"):
		day_t = fmod(day_t + delta / DAY_LEN, 1.0)  # dusk rolls straight into the next dawn
	_update_squall(delta)
	cocoa_left = maxf(0.0, cocoa_left - delta)
	for k in event_cooldown.keys():
		event_cooldown[k] = maxf(0.0, event_cooldown[k] - delta)
	if not away.is_empty():
		if not match_live:  # while the player shoots the match themselves, the clock waits
			away_left -= delta
			if away_left <= 0.0:
				_finish_event()
	elif target_hp <= 0:
		if busy <= 0 and (setting_up or lvl("hand") > 0):
			setup_progress += delta / setup_time()
			if setup_progress >= 1.0:
				setup_progress = 0.0
				if not target_available(target_def(target_type)):
					target_type = "paper"
				current_type = target_type
				target_max = durability(current_type)
				target_hp = target_max
				shot_timer = shot_interval() * 0.5
				add_xp("fieldcraft", 3.0)
				target_ready.emit()
	else:
		shot_timer += delta
		if shot_timer >= shot_interval():
			shot_timer = 0.0
			_fire()
	# coach: every stat slowly gains XP on its own
	if lvl("coach") > 0:
		for k in stats:
			add_xp(k, xp_needed(stat(k)) * 0.0007 * lvl("coach") * delta)
	_ach_timer += delta
	if _ach_timer > 0.5:
		_ach_timer = 0.0
		check_achievements()
	_save_timer += delta
	if _save_timer > 30.0:
		_save_timer = 0.0
		save_game()


func _fire() -> void:
	shots += 1
	var d := distance
	var r := {"hit": randf() < hit_chance(d), "distance": d, "bullseye": false, "cash": 0.0, "broken": false,
		"wind": wind, "ammo": loaded if rounds > 0 else "", "type": current_type}
	if force_bull:  # trailer: staged hero shot (guaranteed bullseye)
		force_bull = false
		r.hit = true
		_bull_next = true
	var xm := xp_mult() * float(target_def(current_type).xp)
	add_xp("handling", 0.6 * xm)
	if absf(wind) > 1.0:
		add_xp("steadiness", absf(wind) / 20.0 * (1.0 + d / 300.0) * xm)
	if r.hit:
		hits += 1
		streak += 1
		best_streak = maxi(best_streak, streak)
		r.streak = streak
		r.mult = streak_mult()
		r.bullseye = randf() < bullseye_chance() or _bull_next
		_bull_next = false
		var bull_mult := (10.0 if ammo_on("gold") else 3.0) if r.bullseye else 1.0
		r.cash = cash_per_hit(d) * r.mult * bull_mult
		if r.bullseye:
			bullseyes += 1
			bull_streak += 1
			best_bull_streak = maxi(best_bull_streak, bull_streak)
		else:
			bull_streak = 0
		if current_type == "mover" and d >= 1000.0:
			flags["lead_target"] = true
		if current_type == "gift" and randf() < PRESENT_CHANCE:
			presents += 1
			r.present = true
		cash += r.cash
		total_earned += r.cash
		add_xp("aim", (1.0 + d / 100.0) * xm)
		target_hp -= 1
		r.broken = target_hp <= 0
		best_hit = maxf(best_hit, d)
	else:
		add_xp("aim", 0.4 * xm)
		bull_streak = 0
		if streak >= 3:
			streak_broken.emit(streak)
		streak = 0
	_use_round()
	shot_fired.emit(r)
	if r.hit and lane == frontier and not at_max_lane() and not at_act_cap():
		frontier_clears += 1
		if frontier_clears >= clears_needed():
			frontier += 1
			frontier_clears = 0
			set_lane(frontier)  # you were pushing the record, so step back to the new lane
			lane_unlocked.emit(frontier)
			if frontier == WIND_LANE:
				_wind_timer = 0.0
				wind_arrived.emit()
			save_game()


# ---------------------------------------------------------------- achievements

func ach_def(id: String) -> Dictionary:
	for a in ACHIEVEMENTS:
		if a.id == id:
			return a
	return {}


## [current, goal] for progress bars. Feats are 0/1.
func ach_progress(id: String) -> Array:
	var max_lvl := 0
	var min_lvl := 999
	for k in stats:
		max_lvl = maxi(max_lvl, stat(k))
		min_lvl = mini(min_lvl, stat(k))
	var max_m := 0
	var mastered := 0
	for a in AMMO:
		max_m = maxi(max_m, int(mastery[a.id].lvl))
		if int(mastery[a.id].lvl) >= MASTERY_MAX:
			mastered += 1
	var rec: int = LANES[frontier]
	match id:
		"first_shot": return [mini(shots, 1), 1]
		"first_bull": return [mini(bullseyes, 1), 1]
		"club100": return [mini(rec, 100), 100]
		"club500": return [mini(rec, 500), 500]
		"club1k": return [mini(rec, 1000), 1000]
		"club2k": return [mini(rec, 2000), 2000]
		"local_hero": return [mini(int(event_wins.get("club", 0)), 1), 1]
		"county_champ": return [mini(int(event_wins.get("county", 0)), 1), 1]
		"state_champ": return [mini(int(event_wins.get("state", 0)), 1), 1]
		"national_champ": return [mini(int(event_wins.get("nationals", 0)), 1), 1]
		"world_champion": return [mini(int(event_wins.get("world", 0)), 1), 1]
		"peak": return [max_lvl, STAT_CAP]
		"fully_trained": return [min_lvl, STAT_CAP]
		"ammo_specialist": return [max_m, MASTERY_MAX]
		"master_reloader": return [mastered, AMMO.size()]
		"hits_1k": return [mini(hits, 1000), 1000]
		"hits_10k": return [mini(hits, 10000), 10000]
		"hits_100k": return [mini(hits, 100000), 100000]
		"millionaire": return [mini(int(total_earned), 1000000), 1000000]
		"top_rifle": return [lvl("rifle"), upgrade_max(upgrade_def("rifle"))]
		"eagle_eye": return [mini(lvl("scope"), 4), 4]  # the 50x competition scope
		"full_crew": return [mini(lvl("hand"), 1) + mini(lvl("spotter"), 1) + mini(lvl("coach"), 1), 3]
		"ten_in_row": return [mini(best_bull_streak, 10), 10]
	return [1 if flags.get(id, false) else 0, 1]


## silent = unlock without toasts (used on load so old saves don't spam pop-ups).
func check_achievements(silent := false) -> void:
	for a in ACHIEVEMENTS:
		if achieved.has(a.id):
			continue
		var p := ach_progress(a.id)
		if p[0] >= p[1]:
			achieved[a.id] = true
			if not silent:
				achievement_unlocked.emit(a.id)
			steam_unlock(a.id)


## Platform hook: a Steam build would call Steam.setAchievement("ACH_" + id.to_upper()) here.
func steam_unlock(_id: String) -> void:
	pass


# ---------------------------------------------------------------- cosmetics

func cosmetic_def(id: String) -> Dictionary:
	for c in COSMETICS:
		if c.id == id:
			return c
	return {}


func cosmetic_owned(c: Dictionary) -> bool:
	if c.has("presents"):
		return holiday_owned.has(c.id)
	return c.ach == "" or achieved.has(c.ach)


## Rough cash per second at the current lane (shot rate x hit chance x pay, with a typical streak).
func income_per_sec() -> float:
	return cash_per_hit(distance) * hit_chance(distance) / shot_interval() * 1.3


func treat_def(id: String) -> Dictionary:
	for t in TREATS:
		if t.id == id:
			return t
	return {}


## Buy a holiday treat. Returns the cash a Gift Card paid out (0 for cocoa), or -1 if it failed.
func buy_treat(id: String) -> float:
	var t := treat_def(id)
	if t.is_empty() or not holiday_active() or presents < int(t.presents):
		return -1.0
	if id == "cocoa" and cocoa_left >= COCOA_MAX - 1.0:
		return -1.0
	presents -= int(t.presents)
	var paid := 0.0
	match id:
		"cocoa":
			cocoa_left = minf(cocoa_left + COCOA_TIME, COCOA_MAX)
		"giftcard":
			paid = maxf(25.0, income_per_sec() * 300.0)
			cash += paid
			total_earned += paid
	save_game()
	return paid


## Holiday shop: trade Presents for a festive cosmetic (only while the event is on).
func buy_cosmetic(id: String) -> bool:
	var c := cosmetic_def(id)
	if c.is_empty() or not c.has("presents") or cosmetic_owned(c) or not holiday_active() \
			or presents < int(c.presents):
		return false
	presents -= int(c.presents)
	holiday_owned[id] = true
	equipped[c.slot] = id
	cosmetics_changed.emit()
	save_game()
	return true


func equip(id: String) -> bool:
	var c := cosmetic_def(id)
	if c.is_empty() or not cosmetic_owned(c):
		return false
	equipped[c.slot] = id
	cosmetics_changed.emit()
	save_game()
	return true


## Cosmetic names an achievement unlocks (for reward text).
func ach_rewards(ach_id: String) -> Array:
	var out := []
	for c in COSMETICS:
		if c.ach == ach_id:
			out.append(c.name)
	return out


func add_xp(id: String, amount: float) -> void:
	var s: Dictionary = stats[id]
	if s.lvl >= STAT_CAP:
		s.xp = 0.0
		return
	s.xp += amount
	while s.lvl < STAT_CAP and s.xp >= xp_needed(s.lvl):
		s.xp -= xp_needed(s.lvl)
		s.lvl += 1
		stat_leveled.emit(id, s.lvl)


# ---------------------------------------------------------------- save / load

func save_game() -> void:
	if no_save:
		return
	var data := {
		"cash": cash, "total_earned": total_earned, "rep": rep, "act": act, "visit": visit, "won": won, "presents": presents, "holiday_owned": holiday_owned, "cocoa_left": cocoa_left, "play_time": play_time,
		"shots": shots, "hits": hits, "bullseyes": bullseyes, "best_hit": best_hit, "stats": stats, "levels": levels,
		"lane": lane, "frontier": frontier, "frontier_clears": frontier_clears, "best_streak": best_streak,
		"target_type": target_type, "achieved": achieved, "flags": flags, "best_bull_streak": best_bull_streak,
		"equipped": equipped, "tips_seen": tips_seen,
		"day_t": day_t,
		"event_wins": event_wins, "rival_beats": rival_beats, "ammo_unlocked": ammo_unlocked, "mastery": mastery, "loaded": loaded, "rounds": rounds, "ammo_stock": ammo_stock,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


## The project used to be called "Sniper Game"; Godot keys user:// on the project name,
## so carry an old save across once.
func _migrate_old_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		return
	var old := OS.get_user_data_dir().get_base_dir().path_join("Sniper Game").path_join("save.json")
	if FileAccess.file_exists(old):
		DirAccess.copy_absolute(old, ProjectSettings.globalize_path(SAVE_PATH))


func load_game() -> void:
	_migrate_old_save()
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	cash = data.get("cash", 0.0)
	total_earned = data.get("total_earned", 0.0)
	rep = int(data.get("rep", 0))
	won = data.get("won", false)
	play_time = data.get("play_time", 0.0)
	shots = int(data.get("shots", 0))
	hits = int(data.get("hits", 0))
	bullseyes = int(data.get("bullseyes", 0))
	best_hit = data.get("best_hit", 0.0)
	best_streak = int(data.get("best_streak", 0))
	frontier = clampi(int(data.get("frontier", 0)), 0, LANES.size() - 1)
	frontier_clears = int(data.get("frontier_clears", 0))
	if data.has("act"):
		act = clampi(int(data.act), 1, 4)
		visit = int(data.get("visit", 0))
		if visit == HOLIDAY_VISIT:
			if not holiday_active():
				visit = 0  # the holiday is over: wake up back at your own range
		else:
			visit = clampi(visit, 0, act)
	else:
		# older saves had no acts: put the player in the act that fits their record
		act = 1
		while act < 4 and frontier > ACT_CAP[act]:
			act += 1
	set_lane(int(data.get("lane", 0)))
	for k in data.get("stats", {}):
		if stats.has(k):
			stats[k] = {"lvl": int(data.stats[k].lvl), "xp": float(data.stats[k].xp)}
	for k in data.get("levels", {}):
		if levels.has(k):  # ignores removed upgrades (e.g. old "land")
			levels[k] = int(data.levels[k])
	for k in data.get("event_wins", {}):
		event_wins[k] = int(data.event_wins[k])
	for k in data.get("rival_beats", {}):
		if RIVALS.has(k):
			rival_beats[k] = int(data.rival_beats[k])
	for k in data.get("ammo_unlocked", {}):
		ammo_unlocked[k] = true
	for k in data.get("mastery", {}):
		if mastery.has(k):
			mastery[k] = {"lvl": int(data.mastery[k].lvl), "xp": float(data.mastery[k].xp)}
	target_type = data.get("target_type", "paper")
	for k in data.get("achieved", {}):
		achieved[k] = true
	for k in data.get("flags", {}):
		flags[k] = bool(data.flags[k])
	if lvl("hand") > 0:
		flags["hired_hand"] = true
	best_bull_streak = int(data.get("best_bull_streak", 0))
	for k in data.get("tips_seen", {}):
		tips_seen[k] = true
	for k in data.get("equipped", {}):
		if equipped.has(k) and not cosmetic_def(data.equipped[k]).is_empty():
			equipped[k] = data.equipped[k]
	loaded = data.get("loaded", "")
	rounds = int(data.get("rounds", 0))
	presents = int(data.get("presents", 0))
	cocoa_left = float(data.get("cocoa_left", 0.0))
	if not holiday_active():
		tips_seen.erase("holiday")  # announce the event again next December
	holiday_owned = {}
	for k in data.get("holiday_owned", {}):
		holiday_owned[k] = true
	ammo_stock = {}
	for k in data.get("ammo_stock", {}):
		ammo_stock[k] = int(data.ammo_stock[k])
	day_t = float(data.get("day_t", 0.15))


func has_progress() -> bool:
	return shots > 0 or frontier > 0


func reset_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


## Wipe all progress back to a brand-new game (dev key F9). Deletes the save file.
func reset_all() -> void:
	reset_save()
	reset_state()


## Fresh in-memory state without touching the save file (used by dev runs).
func reset_state() -> void:
	cash = 0.0
	total_earned = 0.0
	rep = 0
	act = 1
	visit = 0
	won = false
	presents = 0
	holiday_owned = {}
	cocoa_left = 0.0
	day_t = 0.15
	play_time = 0.0
	shots = 0
	hits = 0
	bullseyes = 0
	best_hit = 0.0
	best_streak = 0
	streak = 0
	frontier = 0
	frontier_clears = 0
	set_lane(0)
	wind = 0.0
	_wind_target = 0.0
	target_hp = 0
	setup_progress = 0.0
	shot_timer = 0.0
	time_scale = 1.0
	busy = 0
	away = {}
	away_left = 0.0
	target_type = "paper"
	current_type = "paper"
	achieved = {}
	flags = {}
	tips_seen = {}
	bull_streak = 0
	best_bull_streak = 0
	equipped = {"rifle": "rifle_default", "outfit": "outfit_default", "acc": "acc_none"}
	event_wins = {}
	rival_beats = {}
	event_cooldown = {}
	ammo_unlocked = {}
	loaded = ""
	rounds = 0
	ammo_stock = {}
	_init_state()


func _notification(what: int) -> void:
	# close request on desktop; focus-out also covers a browser tab being closed/hidden
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		save_game()


# ---------------------------------------------------------------- formatting

static func fmt(v: float) -> String:
	if v < 10.0:
		return "%.1f" % v
	if v < 1000.0:
		return str(int(v))
	var units := ["K", "M", "B", "T"]
	var i := -1
	while v >= 1000.0 and i < units.size() - 1:
		v /= 1000.0
		i += 1
	return ("%.2f" % v if v < 10.0 else ("%.1f" % v if v < 100.0 else str(int(v)))) + units[i]


static func fmt_time(sec: float) -> String:
	var s := int(sec)
	return "%d:%02d:%02d" % [s / 3600, (s / 60) % 60, s % 60] if s >= 3600 else "%d:%02d" % [s / 60, s % 60]
