# **Moho Flipbook 1.0 How Do I...?**

*Latest version online: [Moho Flipbook FAQ](https://docs.google.com/document/d/e/2PACX-1vSp9cyMgLfWdkxIpfIvhgKU5Cjd3uHJcu0WScon2h3XyF2SETPApENmB6pPplr8DCt6dmtnxTZyCCe8/pub)*

*Quick answers for Moho Flipbook 1.0 (Moho Pro 14, Windows). Use the outline on the left to jump to a question, or Ctrl+F to search. Drafted with AI; see Authorship at the end.*

# **The big questions**

## **What does Flipbook do?**

Flipbook lets you animate pose to pose in Moho, like a paper flipbook. Pose your character, click the camera, and that pose becomes a **fage** (Flipbook page) on the **Fimeline** (Flipbook timeline), a strip along the bottom of the canvas. You can then retime, reuse and combine your poses without hunting through keyframes.

The Fimeline works with Moho's own timeline, not instead of it: select a fage and its keys are selected in Moho too.

## **If I get rid of Flipbook, will I lose my work?**

**NO\!  Flipbook stores everything in Moho's own formats:**

* Fages are ordinary Moho keyframes.  
* Fage names are Moho timeline markers.  
* Saved poses and riffles are Moho actions (see Moho's Actions window).

# **Getting started**

## **How do I install Moho Flipbook?**

1. Download chz\_moho\_flipbook\_1.0.0.zip from the GitHub page and unzip it.  
2. In Moho, choose **Scripts \> Install Script...**  
3. Click **Select A Script Folder** and pick the unzipped chz\_moho\_flipbook folder.  
4. Restart Moho. Flipbook appears in the Tools panel.

## **How do I start using Flipbook on my character?**

1. Select your character's bone layer (or a layer inside it).  
2. Pick **Moho Flipbook** in the Tools panel. The Fimeline appears along the bottom of the canvas.

No bone layer? See "I picked Flipbook and it says I need a bone layer" under Troubleshooting.

# **Poses**

## **What is a fage?**

A **fage** (Flipbook page) is one snapshot of your character's pose, shown as a tile on the Fimeline with a small picture. A fage is either a **pose** (a key pose) or a **breakdown** (an in-between drawing that shapes the move).

## **Basic Workflow**

![The Fimeline, labelled: New Fage marker, Fage, Riffle, Timing Bar, Timing Controls, P | B and Camera](images/fimeline-labelled.png)

1. Move the playhead. The yellow \+ (the **New Fage marker**) shows where the next fage will go.  
2. Pose your character on the canvas.  
3. Click **P** (pose) or **B** (breakdown), then click the **Camera**. A new **Fage** appears.  
4. Repeat for each pose.  
5. Fix the timing: drag fages, or use the **Timing Bar** and the **Timing Controls** (Interpolation, Pause, Hold, Jump).  
6. Select fages side by side and click the Camera to save them as a **Riffle**: one move you can reuse.

## **How do I make a pose or a breakdown?**

1. Move the playhead to the frame you want.  
2. Pose the character on the canvas.  
3. On the options bar, click **P** for a pose or **B** for a breakdown.  
4. Click the **camera**.

To turn a breakdown into a key pose later, Alt-click it.

## **How do I name a fage?**

1. Go to the fage.  
2. Choose **Pose ▾ \> Rename This Fage...** (or click **T** on the options bar).  
3. Type the name and click OK.

To be asked for a name every time you capture, tick **⋮ \> NAMING \> Ask for a name on each capture**. A named fage is saved as a pose you can reuse.

## **How do I reuse a saved pose?**

1. Move the playhead to where you want it.  
2. Open **Pose ▾** and pick the pose's name.

If you change a named pose and capture it again, Flipbook asks whether to update its other copies.

## **How do I add or delete a fage?**

**Add one in between:**

1. Go to the fage you want to copy.  
2. Choose **Pose ▾ \> Duplicate and Insert...** A copy goes after it, and later fages move along.

**Delete one:**

1. Select the fage.  
2. Click the red **X** on the Fimeline, left of the camera.

# **Timing**

## **How do I change holds and retime fages?**

* **Move a fage:** drag its tile left or right. Alt-drag moves it one frame at a time.  
* **Move a fage and everything after it:** drag its coloured start line in the timing bar (the grey bar under the tiles).  
* **Change a hold:** drag the white tick in the fage's block on the timing bar, or select fages and click **−** or **\+** next to **Hold** on the options bar.  
* **Give new fages a hold:** tick **Hold** on the options bar and set its number.  
* **Add a pause:** set the number next to **Pause**, then click **Pause**. Everything after the current fage moves later.

Select several fages with Ctrl-click, or Shift-click for a range.

## **How do I switch between frames and seconds?**

1. Click **⋮** on the options bar.  
2. Under **DISPLAY UNITS**, pick **Pause in frames** or **Pause in seconds**.

The ruler under the timing bar follows the same setting.

# **Riffles**

## **What is a riffle?**

A **riffle** is a run of fages saved as one reusable chunk of animation: a wave, a nod, a walk step. Each riffle is stored as a Moho action, so you can also open it in Moho's Actions window.

## **How do I make and place a riffle?**

**Make one:**

1. Click the first fage, then Shift-click the last. They must be side by side.  
2. Click the camera (it turns purple), or choose **Riffle ▾ \> Make riffle from selected fages...**  
3. Type a name.

**Place one:**

1. Move the playhead to where it should start.  
2. Open **Riffle ▾** and pick its name.

With **Riffle ▾ \> Place as Reference** ticked, the placed riffle stays linked to the original, so changes to the riffle show up wherever it is placed. Unticked, you get an independent copy.

# **Checking and fixing**

## **How do I check my poses without in-betweens?**

1. Click the interpolation picture button on the options bar (**Interpolation and Pose Test**).  
2. Under **Every fage**, pick **Pose test: all Step (no inbetweens)**.  
3. Play. Your fages pop from pose to pose, like flipping paper.  
4. To go back, choose **Each fage's own interpolation**.

## **How do I fix broken or hand-keyed fages?**

* **Broken fage** (shows a broken picture): some of its keys were deleted. Click the **Repair** picture button on the options bar. To fix just one fage, Alt-click it.  
* **Hand-keyed fage** (yellow hazard tape): you keyed it in Moho's timeline, not with Flipbook. Click the **Claim** picture button, choose P or B, and choose all or only the selected ones.

# **Bells and Whistles**

## **How do I change the look?**

* **Colour scheme:** click the swatch button on the Fimeline's title bar and pick one. Shift-click it to step through them.  
* **Tooltips:** **⋮ \> HELP**, then **Show all**, **Show hard stuff only** or **Off**.  
* **Tutorial Mode** (explains a feature the first time you switch it on): **⋮ \> HELP \> Tutorial Mode**.  
* **Options bar size:** **⋮ \> OPTIONS BAR**, then **Full bar** or **Minimal bar**. Pick another tool, then Flipbook again, to see the change. Use Minimal if the bar is cut off on your screen.

# **Troubleshooting**

## **"I picked Flipbook and it says I need a bone layer."**

1. Click **MAKE BONE LAYER** on the Fimeline.  
2. Drag your artwork layers into the new bone layer.  
3. Add bones and bind as usual.

## **"I keyed something in Moho's timeline and now a fage has yellow hazard tape."**

That's an unclaimed fage: keys Flipbook didn't make. Click the **Claim** picture button on the options bar to turn it into a proper fage.

## **"I opened my file and some fages show a broken picture."**

Some of those fages' keys were deleted. Click the **Repair** picture button on the options bar, or Alt-click one fage to repair just that one.

## **"I moved a fage while Pose Test was on, and now it's Smooth."**

This is a known issue in 1.0.

1. Turn Pose Test off.  
2. Select the fage.  
3. Open **Interpolation and Pose Test** and set its interpolation again under **This fage / selected fages**.

## **“How do I uninstall Flipbook without losing my work?”**

1. Removing Flipbook LEAVES YOUR WORK ALONE\!   
2. Your keys will be set to Step interpolation if Interpolation \> **Every fage: Pose test** is on. Change this to **Interpolation \> Each fage’s own interpolation** to revert to Smooth interpolation. This will save you manually changing the keyframes after.   
3. Flipbook also leaves a few small text files beside your .moho file (names ending in \_chz\_flipbook\_fagepics.txt, \_wireframe.txt and \_posetest.txt). Moho doesn't need them; you can delete them.

## **How to get help and report a bug?**

* Bugs, questions and ideas: open an issue at [github.com/iamthecrave/Moho-Flipbook/issues](https://github.com/iamthecrave/Moho-Flipbook/issues).  
* Email: mohovibecoding@gmail.com

For a bug, say what you clicked, the frame number, and your Flipbook version (bottom of the **⋮** menu). A screenshot helps.

# **Authorship**

Moho Flipbook is by Cheesoid: Doug Craven, who designed, directed and tested it, and Claude (AI), who wrote the code.

This FAQ is human-conceived. Doug Craven decided it should exist in place of a manual, set its format, and chose, ordered and revised every question. Claude (AI), made by Anthropic, drafted the answers from Doug's directions and from the Flipbook code. Doug then revised and edited the answers before publishing.
