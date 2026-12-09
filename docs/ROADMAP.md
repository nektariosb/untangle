# Roadmap & status

_Last updated: 2026-12-05_

## Goal

Free on Google Play, **no ads, no paywalls, no data collected**.

## Current state

Tried on a phone by the owner and liked: generation, multi-touch drag, crossing detection,
levels 1–11, solved card, olive light/dark themes, persistence (theme, level, unlocked,
mute), solve animation, sound with mute, icon and splash.

- **Persistence** (`lib/game/store.dart`): level 1 starts open; beating the highest
  unlocked level unlocks the next. Locked levels show a lock in the picker.
- **Solve animation**: green wave from the last-moved dot, then a soft spark burst; the
  solved card appears at ~1.3 s.
- **Sound** (`lib/game/sfx.dart`): click on grab, chime on solve. Synthesized by
  `tool/gen_sounds.dart` into `assets/sounds/`. Mixes with music, respects iOS silent switch.
- **Store prep**: icon by `tool/gen_icon_test.dart` (`flutter test tool/gen_icon_test.dart`),
  applied with `dart run flutter_launcher_icons`; splash with
  `dart run flutter_native_splash:create`. App id `com.basdekis.untangle`. Store texts in
  [store_listing.md](store_listing.md).

Added 2026-11-03 from the owner's play notes, **not yet tried on a phone**:

- New puzzle asks before discarding progress once a dot was moved (it got hit by
  accident).
- **Pinch zoom** (two fingers on empty board; dots keep their size; one finger pans when
  zoomed; fit button) and **full screen** (HUD button; Back exits).
- The puzzle in progress is saved and restored if the OS kills the app; the timer pauses
  in the background.
- A grabbed dot keeps its offset from the finger instead of jumping under it.
- **Group move**: hold empty board 0.5 s, circle dots, drag any of them to move all. The
  next touch that isn't on a selected dot clears the selection.
- On solve the view eases out to the whole board.

Added 2026-11-24 because level 11 got too easy, **not yet tried on a phone**:

- **Levels 12–20, mesh puzzles** (25 → 81 dots): random triangulated dots instead of
  lines, so no regular pattern. They start **scattered** over the board, not on a circle.
  An existing player must beat level 11 once more to unlock 12.
- **Optional time limit** (switch at the top of the level sheet and in ⚙, off by
  default): your average of the last 5 solves on that level minus 10%; a size estimate
  the first time. Counts down in the HUD, then shows "+0:12" in terracotta. You can
  still finish; the solved card says "You beat the time limit" or "Time limit was …".
  The clock starts at the first dot grab, so looking and zooming are free.
- Tried on the phone the same day, then changed from the owner's notes:
  - **No bottom bar**, more board. One HUD row: level | 🎲 New puzzle | full screen |
    ⚙ menu (Dark theme, Sound, Time limit, Hide info in full screen).
  - **Reshuffle removed**: to the player it felt the same as New puzzle.
  - Crossings chip floats on the board's top-right corner.
  - The instructions box closes on tap, without starting the clock.
  - **Hide info in full screen** (⚙): only the exit button stays.
  - Debug builds install as "Untangle Dev" (`com.basdekis.untangle.dev`), next to the
    Play version.
- Tuning knobs if it's too hard or too easy: dot counts and the edge-drop ratio
  (1/5) in `levels.dart` / `Puzzle.generateMesh`, the 10% in `Levels.limit`.
- Store texts (store_listing.md, fastlane) updated; **the Play Console listing still
  has the old text**, so update it with the next release.

## Next tasks

1. **Publish on Google Play**: see "Current state" and "Next steps" in
   [PLAY_STORE.md](PLAY_STORE.md). Closed test (12 testers × 14 days) done.
   Production access granted 2026-11-24; **release 3 (1.1.0) live since 2026-11-29**.
   **Release 4 (1.2.0: levels 21–30, turning, coloured level list) live since
   2026-12-03**, together with the new store description (sent 2026-11-30, straight to
   production; owner chose it over open testing: too few players yet to get beta testers).
   **Release 5 (1.3.0: star dots, thick crossing lines) + description live by 2026-12-09.**
2. **Publish on F-Droid**: MIT license, fastlane metadata and build recipe added
   2026-11-10. Merge request !56687 closed the same day: F-Droid wants 3+ months of
   maintenance. **Resubmit after 2027-02-03**, see [FDROID.md](FDROID.md).
3. Install on a second phone (adb over USB, or send the release APK).
4. **Colour-blind-friendly crossing lines**: built 2026-12-05. ⚙ → "Thick crossing
   lines" (`store.thickLines`, **off by default**: owner likes the slim lines and wants
   it only for those who need it). On: crossing lines 5 px wide instead of 2.5; the
   instructions box swatch follows the setting. Owner tried the always-on version and
   found it good. Play has no colour-blind tag, so add a line about it to the store
   description with the next release.
5. **Open testing (public beta)** on Play, after 1.1.0 is live: owner likes it so players
   can find problems and send ideas (2026-11-27). Put the next version (e.g. harder mesh
   tiers) there first, then production.

Features can be built while Play reviews production access, but don't upload a new
build until approval arrives; ship them in the first production release or right after.

## Turn a selection (built 2026-11-30, owner tried on phone and liked it)

Owner asked for it. Hold a circled group with one finger, put a second finger
anywhere, twist: the group turns (and moves) with the two fingers like a photo, no
resize. If it would stick out of the board it's shifted back in as a whole. Lifting
either finger leaves the other one moving the group. The instructions box has a line
for it.

## Star dots, levels 31–35 (built 2026-12-05; owner played 31 and 35 and liked them)

**100 dots is the most for the owner's phone screen** (2026-12-06): later levels must
not go above it. Star dots are drawn as a five-pointed star (`Puzzle.stars`, saved in
the game JSON; older saves have none). Star shape added 2026-12-06; owner likes it.
Committed 2026-12-06, **not released yet**. Next release: these levels plus the
thick-lines setting (and its store-description line).

All-lines mesh (64 → 100 dots, same as 15–28 so no extra zoom) plus 2, 3, 3, 4, 4
**star dots**: each sits in a small empty area with a ring of 11–16 dots and has a
line to every one of them (normal levels: at most ~8 lines per dot). Star areas never
overlap. Tier colour: brick. Code: `Puzzle._starPoints` (spokes are added before the
greedy triangulation), `Levels.stars`. Try new levels with
`flutter run --dart-define=UNLOCK_ALL=true` (opens every level; Dev builds only).

**Harder must come from the connections, not the start or more dots** (owner,
2026-12-05). They liked the all-lines step ("more connections to a dot"). They don't
want more dots (needs zoom on a phone).

## Ideas for harder puzzles (owner, 2026-11-30 / 2026-12-05)

Owner tried 21–30: "took me some time, I enjoyed it, the difficulty I expected", but
can still pass all levels in one day (and likes replaying).

- **Uneven dots**: clusters and empty areas, long thin triangles. Owner didn't get the
  idea (2026-12-05); star dots cover its useful part.
- Tried and dropped (see "Rejected"): tricky start, more dots, mixed puzzles.

## Harder levels 21–30 (built 2026-11-29, owner tried and liked 2026-11-30)

Owner's idea (2026-11-25): solved mesh 12–14 easily. First built as a Normal / Hard /
Very hard choice for 12–20, but the owner **rejected the 3 branches**: players want
one ladder, a sequence. So it's more levels, unlocked in order:

| Levels | Group (name in the level sheet) | Dots |
|---|---|---|
| 1–11 | Circle (line puzzles, circle start) | 6 → 91 |
| 12–20 | Net (mesh, ~1/5 of lines removed) | 25 → 81 |
| 21–25 | More lines (mesh, every triangle line kept) | 49 → 81 |
| 26–30 | More dots (all lines) | 90 → 110 |
| 31–35 | Star dots (all lines, 2–4 dots with 11–16 lines) | 64 → 100 |

Group names were changed 2026-12-06: the owner understood only "Star dots" (the old
"Lines / Mesh / Mesh · all lines / Mesh · more dots" were code words). Each name says
what's new compared with the group before.

All-lines starts at 49 dots so 21 is still a step up from 20. Level sheet: each group
has its own colour, warmer as it gets harder (sage → olive → ochre → terracotta), and a
1–4 bar meter; the sheet opens scrolled to the current level. Tuning: `_meshDots` and
`estimate` (6 s/dot for 21–30) in `levels.dart`. Check 26–30 aren't too crowded on a
phone. Put it on open testing first (see Next tasks 5).

## Parked: what does "improving a level" mean?

Owner said to leave this for now. Earlier proposals: neatness stars (1–3) for how tidy the
solved layout is, and/or a solved count per level. Not by time or moves.

## Rejected by the owner (don't propose again)

- Best time / fewest moves per level, time-based scoring. (The opt-in time limit,
  added 2026-11-24 at the owner's request, is the one exception.)
- Daily puzzle and streaks.
- Undo. Hints.
- Extra game modes (time attack, zen).
- Difficulty setting / parallel branches (Normal / Hard / Very hard). Harder puzzles
  are just later levels on one ladder (2026-11-29).
- **Tricky start** (2026-12-05): start from the solution with patches flipped or big
  parts folded over. Built twice, too easy both times: the owner first moves all dots
  to one side to make room, so the start layout hardly matters.
- **More dots** (120–150) for harder levels: needs zoom, hard to play on a phone.
- **Mixed puzzles** (a line puzzle joined to a mesh): owner plays every style the same
  way, so mixing adds nothing.
- Keep the screen awake while playing (2026-12-05): players keep touching while they
  play, so a screen that goes dark means they left the phone. Normal sleep is right.
- Orange/blue/bright-red palette during play (replaced by the olive palette in CLAUDE.md).
