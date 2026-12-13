# Moho Flipbook 1.0 manual (AI draft)

Dec 13, 2026 · Drafted by Claude (AI) for review

This manual covers **Moho Flipbook 1.0.0** (Moho Pro 14, Windows).

**AI-written draft** by Claude (AI), reviewed by Doug Craven; send questions to mohovibecoding@gmail.com or on Discord to dougisyourdm.

On-screen names are written as they appear: **Bold** for buttons and menu items, CAPITALS for Fimeline labels and Settings headings.

A massive update is coming: **Moho Flipbook 1.5 ("Bullwinkle")**. If you see a feature below coloured RED and marked with a moose icon 🫎, it will be improved in the new version, so don't spend a lot of time learning it.

## Terms sheet

| Term | Meaning |
| --- | --- |
| **Fage** | Flipbook page: one captured pose, shown as a tile with a small picture. Stored as ordinary Moho keys. |
| **Key pose (P)** | A main storytelling fage. Orange keys in Moho's timeline. |
| **Breakdown (B)** | An in-between fage that shapes the move. Blue keys in Moho's timeline. |
| **Fimeline** | The Flipbook panel along the bottom of the canvas: title bar, heading, tiles, timing bar, ruler and controls. |
| **Timing bar** | The grey bar under the tiles. Each fage owns a block: its hold, then its travel to the next fage. |
| **Grip** | The coloured start line of a fage's block. Dragging it ripples. |
| **Hold tick** | The white tick inside a block. Dragging it sets the hold. |
| **Hold** | Frames a fage stays perfectly still. Lengthening it shortens the travel; later fages stay put. |
| **Pause** | Frames inserted after a fage. Later fages move later; the shot gets longer. |
| **Jump** | How far the playhead moves on after a capture. |
| **Ripple** | Moving a fage and every fage after it together. |
| **New Fage marker (+)** | The yellow + between fages: where the camera will put the next fage. |
| **Playhead pin** | The map-pin marker on the timing bar. Drag its head to scrub. |
| **Saved pose** | A named fage stored as a Moho action called `pose: NAME`. Listed in **Pose ▾**. |
| **Riffle** | A run of adjacent fages saved as one reusable move, stored as a Moho action called `riffle: NAME`. |
| **Copy (riffle)** | A placed riffle laid in as real fages, wrapped in a purple capsule. Independent of the original. |
| **Reference (riffle)** | A placed riffle linked to the original action (Moho's Insert Reference). Changes to the riffle show wherever it's placed. |
| **Pose Test** | All fages switched to Step so they pop pose to pose. Original interpolation is restored afterwards. |
| **Broken fage** | A fage whose keys were partly deleted. Fixed with **Repair**. |
| **Unclaimed fage** | Hand-keyed keys Flipbook didn't make (yellow hazard tape). Turned into fages with **Claim**. |
| **Heading** | The text along the top of the Fimeline: frame, fage name, status, notes, marks. |
| **Marks** | Small symbols in the heading showing what else a fage changes (points, style, layer order and so on). |
| **Frame 0** | The rig's rest (art) frame. Flipbook never captures there. |

## Key workflows

Flipbook animates pose to pose: capture key poses, add breakdowns, time them, check them, then reuse what works.

**1. Set up**

1. Install: **Scripts > Install Script...**, choose the unzipped `chz_moho_flipbook` folder, restart Moho.
2. Select the character's bone layer (or any layer inside it) and pick **Moho Flipbook** in the Tools panel. The Fimeline appears.
3. No bone layer? Click **MAKE BONE LAYER** on the Fimeline, move the artwork into it, add bones and bind as usual.

**2. Block the key poses**

1. Move the playhead to frame 1 or later. The **+** shows where the fage will go.
2. Pose the character with Moho's tools.
3. Choose **P**, then click the **camera**. The playhead jumps on by the Jump length.
4. Repeat for each key pose.

**3. Add breakdowns**

1. Move the playhead between two key poses.
2. Pose the in-between, choose **B**, click the **camera**.

**4. Time it**

- Drag a tile to move one fage; drag its grip to ripple; drag its hold tick to change the hold.
- Use **PAUSE** to add time after a fage, **HOLD** to make new fages hold still.

**5. Check it**

1. Turn on **Pose Test** in the Interpolation window and play: fages pop like paper drawings.
2. Switch back to **Each fage's own interpolation**, and set interpolation per fage.

**6. Reuse it**

- **Name** a fage (the **T** button) to save its pose; place it again from **Pose ▾**.
- Select two or more adjacent fages and click the purple **camera** to save a **riffle**; place it from **Riffle ▾** as a copy or a reference.

**7. Keep it clean**

- Keys made by hand in Moho's timeline show as unclaimed fages: **Claim** them.
- Fages with deleted keys show as broken: **Repair** them.

## Features: the Fimeline

The Fimeline shows every fage in Moho's play range (the green..red range, or the whole scene if none is set) and holds all the everyday controls.

### Title bar

| Control | What it does |
| --- | --- |
| **Refresh** (recycle icon) | Retakes the fage pictures. |
| **T** | Renames the fage under the playhead (or the one selected fage). |
| **Repair** (fage ringed with red dots) | Repairs broken fages. Shown only when there are some. |
| **Claim** (fage with hazard tape) | Claims unclaimed (hand-keyed) fages. Shown only when there are some. |
| **Colour scheme** swatch | Opens a panel of 14 schemes; click one. Shift-click steps to the next. Remembered. |
| **Minimize** | Hides the fages and camera, leaving the controls and timing bar. Click again to restore. |
| **Maximize / Restore Down** | Switches between Large and Compact tiles. |

### Heading

- **FRAME n - NAME**: the current frame and the fage's name.
- Status in the middle: **IN *RIFFLE***, **POSE TEST**, warnings, and a green note after each action (for example FAGE 'WAVE' UPDATED).
- **0.17 S (4 FRAMES)**: the hold, shown while the playhead is on a fage's hold.
- **n SELECTED** when several fages are selected.
- While dragging, a live count: FRAME 70 (+4) or HOLD 6 = 0.25 S.
- **Marks**: what else the current fage changes. Rest on a mark to list the layers; click it to go to that layer (click again for the next one).

| Mark group | Covers |
| --- | --- |
| BONE PROPERTIES | Flip, parent, target, IK, dynamics |
| POINTS | Vector points moved |
| LAYER ORDER | Animated layer order |
| SHAPE ORDER | Animated shape order |
| STYLE | Fill, line colour, line width, curve exposure |
| SHOWN / HIDDEN | Layer visibility |

### Tiles

- Each tile shows the fage number, its picture, its name and its frame.
- Key poses and breakdowns use the scheme's pose and breakdown colours.
- A ring = selected. A gold bar under the tile = the fage you're on.
- A purple capsule wraps the fages of a placed riffle copy; a reference shows as one tile.

### Timing bar and ruler 🫎

The **timing bar** is the grey bar directly under the tiles: a map of the play range in time, where each fage's block shows how long it holds and how long it travels to the next fage. The **ruler** is the strip of tick marks under the timing bar, counting frames and seconds. Tiles show *which* poses; the timing bar shows *when* and *for how long*.

- One block per fage: its grip (coloured start line), its hold (up to the white tick), then its travel.
- Resting on a grip or tick enlarges it and says what dragging does: DRAG = RIPPLE or DRAG = HOLD n.
- The playhead pin sits on the bar; the ruler beneath has a numbered tick each second.
- Click or drag on empty bar to scrub.

### Capture and timing buttons

| Control | What it does |
| --- | --- |
| **P \| B** | Capture mode: key pose or breakdown. |
| **Camera** | Captures the pose. Turns purple to make a riffle when 2+ adjacent fages are selected. |
| **<** / **>** | Previous / next fage. Shift-click = first / last. |
| **X** | Deletes the selected fages (or the one you're on). |
| **0** button (under X) | Goes to frame 0; click again to go back. |
| **PAUSE n** | Inserts a pause after the fage. |
| **HOLD n** with **-** / **+** | Hold switch and length for new fages; - / + shorten or lengthen selected holds. |
| **JUMP n** | Jump after capture, on or off, and its length. |
| **Interpolation** (key dot with a line) | Opens the Interpolation window. |

A click on an empty part of the Fimeline clears the selection and never reaches Moho's bone tool.

## Features: capturing fages

The camera turns whatever is on screen at the playhead into a fage, keyed and coloured in Moho's timeline.

### Capture

1. Go to frame 1 or later (frame 0 is the rest pose; Flipbook refuses it).
2. Choose **P** (key pose) or **B** (breakdown).
3. Click the **camera**, on the Fimeline or the options bar.

- **Ask for a name** (on by default) opens a name box; blank = no name. Breakdowns aren't asked unless you untick **Don't name breakdowns**.
- **Auto-number** suggests the next name (Wave1, then Wave2; between them, Wave1.1).
- With **HOLD** on, the new fage holds still for the Hold length.
- With **JUMP** on, the playhead moves on by the Jump length. Shift-click the camera to stay put.

### Capturing over an existing fage

- A plain fage asks **Update the fage... to the pose you see now?** Its hold is kept. Ctrl+Z undoes.
- A named fage with copies opens a window instead: **Ripple forward** (this and later copies), **Just this one**, or **Ripple All Back and Forth** (every copy). A rename box there renames just this fage and leaves the copies alone.

### What a fage records

Everything inside the bone layer at that frame:

- Bones: angle, position, scale, plus flip, parent, target, IK and dynamics.
- Drawing: points, layer visibility, switch layers, layer order, shape order, and style (fill, line colour, line width, curve exposure).

**Settings > ADVANCED > Key Capture Method** decides how much is keyed:

- **Bones and artwork (recommended)**: bones plus every drawing part that moves.
- **Bones only (you key the artwork yourself)**.

### Add, duplicate, delete

- **Pose ▾ > Duplicate and Insert (copy this fage, push later ones)...** copies the fage you're on into a new slot after it and moves later fages along.
- **X** deletes the selected fages (or the one you're on). Ctrl+Z undoes.
- **P | B** only sets the mode for the next capture. To change an existing fage, Alt-click its tile (see Checking and fixing).

### Key colours in Moho's timeline

| Colour | Means |
| --- | --- |
| Orange | Key pose |
| Blue | Breakdown |
| Green / turquoise | The same, while the fage is selected |
| White | Everything else: hold ends, in-betweens, hand keys |

## Features: selecting, moving and timing

Selection on the Fimeline and in Moho's timeline is the same thing: selecting fages selects their keys, and moving the playhead selects the fage it lands on.

### Selecting and navigating

| Action | Result |
| --- | --- |
| Click a tile | Selects it and moves the playhead there. |
| Ctrl-click | Adds or removes a fage. |
| Shift-click | Selects a range from the last plain click. |
| Click empty Fimeline | Clears the selection (Ctrl-click leaves it). |
| Move Moho's playhead | Selects the fage it lands on; between fages, a single selection drops and the **+** shows. |
| **<** / **>** | Previous / next fage; Shift-click = first / last. |

Selected keys work with Moho's own key commands.

### Retiming by drag

| Drag | Result |
| --- | --- |
| A tile | Moves that fage (and any other selected fages). Stops at the neighbouring fages; nothing else moves. |
| A grip | Ripples: that fage and every fage after it slide together. Can't pass the previous fage's hold. |
| A hold tick | Sets the hold, from 0 up to one frame before the next fage. |
| A riffle capsule | Slides the whole placed copy. A click goes to its start. |

Pressing a grip or tick also selects that fage (Ctrl adds) and moves the playhead to it.

### Hold, Pause and Jump

Hold and Pause both make a fage rest longer; they differ in what happens after it.

| Control | Effect | Shot length |
| --- | --- | --- |
| **Hold** | The fage stays still longer; the next fage stays put, so the move to it is quicker. | Unchanged |
| **Pause** | Later fages move later; the move keeps its speed. Added to this fage's hold. | Longer |
| **Jump** | After a capture the playhead moves on, ready for the next pose. | Unchanged |

Example: fage at 10, next at 20. **Hold** 4: still 10-14, next still at 20. **Pause** 4: still 10-14, next moves to 24.

- **HOLD** switch: new fages get the Hold length (default 4 frames). Clicking the number also turns Hold on.
- **-** / **+**: shorten or lengthen the hold of the selected fages (or the one you're on) by one Hold length, capped by the room before the next fage.
- **PAUSE**: inserts the Pause length (default 6 frames) after the fage you're on.
- **JUMP** (off by default): moves the playhead on after each capture (default 1 frame).

### Setting the numbers

On the Fimeline pills: click to step to the next preset, Shift-click to step back, double-click to type a value.

| Pill | Presets |
| --- | --- |
| JUMP | 1, 2, 4, 6, 8, 12, 16, 24 frames |
| HOLD | 2, 4, 6, 8, 12, 16 frames |
| PAUSE (frames) | 2, 4, 6, 8, 12, 16, 24 |
| PAUSE (seconds) | 0.1, 0.25, 0.5, 0.75, 1, 1.5, 2 (worked out from the frame rate) |

### How holds are stored

**Settings > ADVANCED > Hold**:

- **Built-in (fewer keys)** (default): Moho's own hold setting on the fage's keys. Not drawn in Moho's timeline; shown in the timing bar.
- **Extra key at hold end**: a plain copy of the pose at the end of the hold. Re-posing the fage keeps it in step.

## Features: poses

Naming a fage saves its pose in the file as a Moho action (`pose: NAME`), so you can place it again anywhere.

### Naming

- At capture, in the name box (when **Ask for a name on each capture** is on).
- Later: **T** (Fimeline or options bar), or **Pose ▾ > Rename This Fage...**.
- Using a name that's already saved asks whether to replace the saved pose.

### The Pose ▾ menu 🫎

| Item | What it does |
| --- | --- |
| *Saved pose names* | Places that pose at the playhead as a new fage, carrying its name. |
| *NAME (fage n, not saved)* | A named fage whose pose isn't saved yet. |
| **Update every 'NAME' to match this fage (n)** | Copies the fage you're on to every fage of that name. Asks first. |
| **Duplicate and Insert (copy this fage, push later ones)...** | See Capturing fages. |
| **Rename This Fage...** | Renames the fage you're on. |
| **Forget: NAME** | Removes that saved pose. Asks first. Placed fages keep their keys. |
| **Delete All Poses...** | Takes every saved pose off the menu. The actions stay in Moho's Actions window; placed fages don't change. Saving a pose with that name again brings it back. |

### Placing a saved pose 🫎

1. Move the playhead to the frame.
2. Pick the pose from **Pose ▾**.

Drawing parts the pose didn't record go back to their frame-0 shape in the new fage.

## Features: riffles

A riffle saves a run of adjacent fages as one reusable move (a wave, a nod, a walk step), stored as a Moho action called `riffle: NAME`.

### Making a riffle

1. Click the first fage, Shift-click the last. They must be side by side (two or more).
2. Click the camera (it turns purple), or choose **Riffle ▾ > Make riffle from selected fages...**.
3. Type a name.

- The riffle keeps every key from the first fage to the end of the last fage's hold: spacing, holds and interpolation.
- It also keeps the drawing inside the bone layer (points, visibility, switches, layer and shape order), in a same-named action on each inner layer.
- A name already in use asks **Replace** or **Keep old**.
- Making a riffle from fages that are a placed copy of a riffle asks: **Update 'NAME'** (re-save the original), **New name...**, or **Cancel**.
- The new riffle's own fages are wrapped in its capsule at once.

### Placing a riffle 🫎

1. Move the playhead to where it should start.
2. Set **Riffle ▾ > Place as Reference (stays linked)** on or off.
3. Pick the riffle from **Riffle ▾**.

If it would land on existing fages, Flipbook lists their frames and asks **Replace** or **Cancel**.

|  | Copy (Place as Reference off) | Reference (Place as Reference on) |
| --- | --- | --- |
| What's placed | The riffle's keys, laid in as real fages | A Moho reference to the riffle's action (same as Actions window > Insert Reference) |
| On the Fimeline | Fages inside a purple capsule | One tile for the whole riffle |
| Editing | Edit each fage as usual; independent of the original | Edit the riffle itself; every reference follows |
| Moving | Drag the capsule | Drag its tile; ripple and delete work too |
| Watch for | Parts the riffle didn't record go back to frame 0 inside the copy | Any key inside its span cuts it short; the heading warns: ! KEY AT n CUTS 'NAME' SHORT |

### Managing riffles 🫎

- Rename, edit or delete riffles in Moho's Actions window.
- **Riffle ▾ > Delete All Riffles...** takes every riffle off the menu. The actions stay; placed riffles don't change.
- The **Pose Library** (Beta Feature) can trash, restore and delete riffles for good.

## Features: interpolation and Pose Test

Each fage has one interpolation for all its keys: bones and drawing change together.

### The Interpolation window

Open it with the **Interpolation** button (an empty key dot with a line through it) on the Fimeline or the options bar. Pick in up to three drop-downs, then **OK**.

| Drop-down | Choices | Applies to |
| --- | --- | --- |
| **Every fage** | Each fage's own interpolation / Pose test: all Step (no inbetweens) | Every fage at once |
| **This fage / selected fages** | Leave as it is, Step, Linear, Smooth, Ease in/out, Ease in, Ease out | The selected fages, or the one you're on |
| **New fages get** | Moho's default, or any of the above | Fages captured from now on |

### Pose Test

1. Choose **Pose test: all Step (no inbetweens)** and play: fages pop from pose to pose like flipped paper. The heading shows POSE TEST.
2. Choose **Each fage's own interpolation** to go back.

- Flipbook remembers each key's own interpolation in a small file beside the .moho, so switching off works even after reopening the file.
- Known issue (1.0.0): a fage moved while Pose Test is on comes back as Smooth. Fix it by turning Pose Test off and setting that fage's interpolation again.

## Features: fage pictures and stick figures

Each tile shows a small flat-colour drawing of the character's own artwork, so the Fimeline reads like a real flipbook.

### When pictures are taken

- When you click the camera (before anything is keyed or moved).
- When the playhead rests on a fage that has no picture yet.
- On **Refresh** (title bar, options bar, or **Settings > FAGE PICTURES > Refresh Preview Images**): every picture is retaken.

A picture matches both the pose and the drawing, so fages that differ only in points, mouth shapes or colours get their own pictures. Copies of the same pose share one picture. Pictures are stored in a small file beside the .moho; delete it and they are simply retaken.

### What pictures show

- Visible vector layers inside the bone layer, at that frame, in their stacking order.
- Layer masks are respected (approximately: a mask is treated as its outer outline).
- Drawn in flat colour: no textures, gradients or brushes.

### Picture settings (Settings > FAGE PICTURES)

| Setting | Effect |
| --- | --- |
| **Show pictures in the fages** | Off = tiles show numbers only. |
| **Artwork (stick figure until a picture is taken)** | Default. |
| **Stick figures only** | Always draws stick figures. |
| **Show control bones** | Stick figures only: include control bones. |
| **Stick figure setup...** | Stick figures only: opens the editor below. |

### Stick figures

Bones are drawn where Moho really puts them (IK, targets, smart bones, flips), with the left side red and the right side green, and a head shape on head bones. Control bones (zero strength, smart bones, targets, root) are left out unless shown.

**Stick figure setup** lets you, per file:

- Select bones, then hide or show them.
- Give a bone an icon (head, rectangle, circle, triangle, star) and size it.
- Turn selected bones 15°, or the whole figure 90°; flip the figure.
- Drag joints to adjust the drawing.
- Reset the stick figures for the file.

Setup is saved in a small file beside the .moho. None of it changes the rig.

## Features: checking and fixing

Flipbook flags keys it didn't make and fages that lost keys, and fixes both on request. It never changes them on its own.

| Problem | How it looks | Fix all | Fix one |
| --- | --- | --- | --- |
| **Broken fage**: some of its keys were deleted | Broken picture; Repair button appears | **Repair** (title bar or options bar). Explains first. | Alt-click the tile |
| **Unclaimed fage**: keys made by hand in Moho's timeline | Yellow hazard tape; Claim button appears | **Claim**: choose P or B, then all or only the selected ones | Alt-click the tile (claims it as a key pose) |

### Alt-click a tile

| Tile | Becomes |
| --- | --- |
| Key pose | Breakdown |
| Breakdown | Key pose (asks for a name if naming is on) |
| Unclaimed fage | Key pose |
| Broken fage | Repaired |

### No bone layer

Flipbook works on the bone layer that holds the selected layer. If the selected layer isn't in one, it uses the bone layer used last, or the first in the layer list. If the file has no bone layer with a bone, the Fimeline shows **MAKE BONE LAYER**: click it to make a bone layer with one bone, move your artwork into it, then add bones and bind as usual. Flipbook never creates, moves or selects anything else for you.

## Features: options bar and Settings

The options bar repeats the Fimeline's controls for those who prefer Moho's bar; everything set once lives in **⋮** (Settings).

### Options bar

| Group | Controls |
| --- | --- |
| Settings and fixes | **⋮**, Refresh, **T** (Rename This Fage), Repair, Claim |
| Library | **Pose ▾**, **Riffle ▾** |
| Timing (Full bar only) | **Pause** \[n\] · **Hold** switch, **-** \[n\] **+** · **Jump** switch \[n\] |
| Capture | Interpolation button, **P** / **B**, camera |

**Minimal bar** drops the timing group (it's on the Fimeline) for small or high-scaling screens. After switching, pick another tool and then Flipbook again to see the change. Every bar control has a tooltip.

### Settings (⋮) reference

| Heading | Setting | Default |
| --- | --- | --- |
| NAMING | Ask for a name on each capture | On |
|  | Don't name breakdowns | On |
|  | Auto-number (Wave1, Wave2...) | On |
| FAGE PICTURES | Show pictures in the fages | On |
|  | Artwork / Stick figures only | Artwork |
|  | Show control bones (stick figures only) | Off |
|  | Refresh Preview Images | Command |
|  | Stick figure setup... (stick figures only) | Command |
| DISPLAY UNITS | Pause in frames / Pause in seconds (worked out from the frame rate) | Frames |
|  | Ruler: marks every half second (frames only) | Off |
| OPTIONS BAR | Full bar / Minimal bar | Full |
| ADVANCED | Hold: Built-in (fewer keys) / Extra key at hold end | Built-in |
|  | Key Capture Method: Bones and artwork (recommended) / Bones only | Bones and artwork |
|  | Show playhead on Fimeline | On |
| HELP | Tooltips: Show all / Show hard stuff only / Off | Show all |
|  | Tutorial Mode | On |

The greyed line at the bottom shows the version (**Moho Flipbook 1.0.0**). Settings, the colour scheme and tile size are remembered between sessions.

### Help: tooltips and Tutorial Mode

- **Show hard stuff only** hides the obvious Fimeline tooltips (camera, < >, X, frame 0, P / B, size, playhead); the options bar keeps all of its.
- **Tutorial Mode** makes these explain themselves before they run: Hold switch, Jump switch, Repair, Claim, Place as Reference, Duplicate and Insert, Make Bone Layer. Untick **Show this each time** in a box to skip it; switching Tutorial Mode on brings every box back.

## Features: Pose Library (Beta Feature) 🫎

**Flipbook Pose Library (AI)** (version 0.4) is a Beta Feature: a separate Tools-panel tool, installed with Flipbook, that shows every saved pose and riffle in the bone layer as a picture tile.

- **Tabs:** ALL, POSES, RIFFLES, TRASH.
- **Select:** click a tile; Ctrl-click adds or removes; Shift-click selects a range. **ALL** / **NONE** select every tile on the tab or none.
- **Tile menu** (right-click, Alt-click or double-click):
  - Poses: **ADD TO TIMELINE (FRAME n)**, **MOVE TO TRASH**.
  - Riffles: **ADD TO TIMELINE AS A COPY**, **ADD TO TIMELINE AS A REFERENCE**, **MOVE TO TRASH**.
- **Trash:** trashing renames the actions (`trash pose: NAME` / `trash riffle: NAME`) so Flipbook stops listing them. In the TRASH tab: **RESTORE**, **DELETE FOREVER**, **EMPTY TRASH**.
- **CLEAN UP n LEFTOVERS** appears when inner layers hold pose or riffle actions whose bone-layer action is gone (after deleting one in Moho's Actions window).
- **REFRESH** rereads the library. **X** closes the panel to a small tab; click the tab to reopen it.

Pictures come from Flipbook's picture file, so a pose shows a picture once the file is saved and the pose has been a fage; otherwise it shows a stick figure. Fages already on the timeline are never touched: each holds its own keys. Adding to the timeline uses Flipbook's own routines, so Flipbook must be installed.

## Files, data and uninstalling

Everything Flipbook makes is stored in Moho's own formats, so your animation stays intact if Flipbook is removed.

| Flipbook thing | Stored as |
| --- | --- |
| Fage | Ordinary Moho keyframes (coloured) |
| Fage name | A Moho timeline marker |
| Saved pose / riffle | A Moho action (`pose: NAME` / `riffle: NAME`), on the bone layer and the layers inside it |
| Names hidden by Delete All | A tag on the bone layer |

Files beside the .moho, display only, safe to delete:

| File ends in | Holds |
| --- | --- |
| `_chz_flipbook_fagepics.txt` | Fage pictures |
| `_chz_flipbook_wireframe.txt` | Stick figure setup |
| `_chz_flipbook_posetest.txt` | Original interpolation while Pose Test is on |

### Uninstalling

1. If Pose Test is on, switch to **Each fage's own interpolation** first; otherwise keys stay on Step.
2. Remove the tool from Moho's scripts. Your keys, markers and actions stay.
3. Delete the side files if you like.

### Known issues in 1.0.0

- A fage moved while Pose Test is on comes back as Smooth.
- The Fimeline's playhead marker isn't drawn on frame 0 or outside the play range.
- Tested only in Moho Pro 14 on Windows.

### Help and bug reports

- Issues: [github.com/iamthecrave/Moho-Flipbook/issues](https://github.com/iamthecrave/Moho-Flipbook/issues)
- Email: mohovibecoding@gmail.com
- Include what you clicked, the frame number and the version (bottom of **⋮**). A screenshot helps.
