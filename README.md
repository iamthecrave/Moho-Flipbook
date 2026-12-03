# Moho-Flipbook

> ⚠️ **AI-written code.** Back up your files before using it on real work. Please read [AI-NOTICE.md](AI-NOTICE.md) for details. [size=60]This program was created by CHEESOID, a working partnership between a human animator and programmer, Doug Craven, and an unthinking soulless machine...me, Claude Opus 5.5. Ideas were conceived and evaluated by Doug. **Every line of Flipbook's code was written by Claude (AI)**, then directed and tested by hand by Doug Craven. 
A Flipbook add-on for Moho Pro 14 (tested on Moho Pro 14.5.1, Windows). Capture almost ANY CHANGE (bones, point, shapes, layer order) into self-contained poses with one click, reuse them anywhere. Build reusable chunks of action called "Riffles." [/size]

**Download:** [chz_moho_flipbook_1.0.0.zip](https://github.com/iamthecrave/Moho-Flipbook/releases/download/v1.0.0/chz_moho_flipbook_1.0.0.zip) · [how to install](#installing) · [FAQ](FAQ.md)

<img src="images/overview-v2.png" alt="Moho with Flipbook: the Fimeline of Fages across the bottom of the canvas, Moho timeline below">

**Watch it in action:**

https://github.com/user-attachments/assets/7d44c127-8715-4acf-a524-b9474eb4259d


## In a Nutshell


###  Basic Workflow
1. POSE the character.

   <img src="images/pose-your-character-v2.png" alt="Pose your character" width="220">

2. CLICK THE CAMERA to record a Pose or Breakdown.

   <img src="images/camera-pose.png" alt="The camera button" width="58">

3. REUSE or MODIFY the Pose at any time!

   <img src="images/pose-menu-v2.png" alt="The Pose dropdown: saved poses to drop in, and Forget to remove one" width="229">

4. Combine Poses into a RIFFLE, a reusable chunk of animation. It's easy! Select more than one Fage and CLICK THE CAMERA.

   <img src="images/riffle-fimeline.png" alt="Two copies of the DANCE Riffle on the Fimeline, each wrapping four Fages in a purple outline" width="760">

5. REUSE or MODIFY the Riffle at any time!

   <img src="images/drop-riffle.png" alt="The Riffle dropdown: make a Riffle from selected Fages, or drop in a saved one" width="270">



## The Fage
**Fage** stands for Flipbook Page: each "page" of the Flipbook, a snapshot of a pose. Fages can be **poses** (saved for later) or **breakdowns** (just for this run). You can select multiple fages, move them in the timeline, add a pause, insert a fage between two keyframes. Ripple Editing happens magically! The fage windows has tons of info! 

<img src="images/fage-v2.png" alt="A Fage: an orange pose page named NEUTRAL, with its picture, number and frame" width="96">



## The Fimeline
This is the main work area of the Flipbook. You guessed it: **Fimeline** stands for Flipbook Timeline. The Fimeline interacts with the Moho timeline. Select a fage, for example, and you select its keys.

<img src="images/fimeline-labelled-v2.png" alt="The Fimeline, labelled: info bar, Riffle, Fages, tools, delete, camera, master Fimeline, and the Moho timeline below">

The fimeline allows you to:
1. create and delete fages and riffles, adjust timing by sliding fages, add pauses, and much more!
2. use the Timing Bar to make quick adjustments to timing.

   <img src="images/timing-bar.png" alt="The Timing Bar: Riffles and Fages along the whole scene, with grips and the playhead">

3. See important information about the selected fage(s).

   <img src="images/info-bar-v2.png" alt="The info bar: FRAME 91, the Fage name EHHHHH?!, 2 SELECTED, and a note that the Riffle WHAT?! was saved">





## The Riffle (Holy crud, I saved the best for last!)
Riffling is flipping quickly through pages to see an animation. A riffle in Flipbook is a set of flipbook pages saved as one reusable action. This leverages the power of Moho Actions and makes it easy to reuse short sequences. 

<img src="images/riffle-fimeline.png" alt="A Riffle: three Fages wrapped in a purple outline, with the Riffle's name EXCITED GREETING on its tab" width="260">


## Many More Cool Things
Working with Claude to create Moho Flipbook, I had it focus on one directive: Flipbook should feel intuitive, easy to understand and fun. However, it's got a lot under the hood, and detail-oriented animators will find a lot of settings that can change the feeling! A few highlights:
- **Interpolation per Fage:** set one Fage, or a whole selection, to Smooth, Linear, Step and more.
- **Holds and pauses,** measured in frames and seconds.
- **Broken-Fage repair:** if keys get deleted by hand, Flipbook flags the Fage and can put them back.
- **Fages carry more than bones:** bone flips, fill and line colours, line width and layer visibility.

## Requirements
- Moho Pro 14 (tested on 14.5) on Windows. Mac is untested.
- A character rigged with a bone layer.

## Installing
### The Boring Way
Download [chz_moho_flipbook_1.0.0.zip](https://github.com/iamthecrave/Moho-Flipbook/releases/download/v1.0.0/chz_moho_flipbook_1.0.0.zip), unzip it, then either:
- In Moho, choose **Scripts > Install Script...**, click **Select A Script Folder** and pick the unzipped `chz_moho_flipbook` folder, or
- Copy its `tool` and `ScriptResources` folders into the `scripts` folder of your Custom Content Folder (**File > Open Custom Content Folder**).
Restart Moho. Flipbook appears in the Tools panel.

### The EXCITING WAY: Moho Power Launcher!
> Juggling lots of scripts? [Moho Power Launcher](https://github.com/iamthecrave/Moho-Power-Launcher), also by Cheesoid, lets you tick the scripts you want before Moho starts, save sets of them, and arrange your Tools-panel groups with Sort toolbar, without editing Moho's files by hand. Free for noncommercial use.

## Meet Cheesoid
<p align="center"><img src="images/cheesoid.png" alt="Cheesoid: a grey robot pouring cheese onto a plate, shouting CHEESE" width="320"></p>

Moho Flipbook is made by **Cheesoid**, a team of two:
- **Doug Craven**, who designed it, directed it and tested every feature by hand in Moho.
- **Claude**, an AI model made by Anthropic, who wrote all of the code.

Doug brought the animator's eye and the human brain and the high standards.  Claude brought the Lua.

## Other Releases 
1. [Moho Launcher](https://github.com/iamthecrave/Moho-Power-Launcher)
2. Layer Sequencer
3. Face Rigger, which will blend Make Eyes, Make Mouth and Make Head




