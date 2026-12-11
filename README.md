# North by Night: Find Your Way by the Stars

**Name:** Evin Saju Melparambil\
**Student Number:** C21465094\
**Team:** Solo project\
**Repo:** https://github.com/Evin-Saju/north-by-night/blob/main/README.md\
**Engine:** Godot 4.7 (OpenXR), Meta Quest / PC

A mixed reality experience that projects the night sky around you and teaches you to find north using the stars.

## Video

[![North by Night video](https://img.youtube.com/vi/oq59U1t5-7s/0.jpg)](https://youtu.be/oq59U1t5-7s)

Click the image to watch the full play-through on YouTube.

## Screenshots

**The night sky over Dublin: Cassiopeia, Polaris and the Plough**
![The night sky at the start of the lesson](screenshots/pic1.png)

**Step 1: tracing the Plough**
![The Plough traced by the learner](screenshots/pic2.png)

**Step 2: following the pointer stars to Polaris**
![The pointer stars leading to Polaris](screenshots/pic3.png)

**Lights Out: the final score**
![The final score screen](screenshots/pic5.png)
## What It Teaches

By the end of the experience the learner can go outside on a clear night and find north without a compass or phone. They learn to:

- Recognise the **Plough** (part of Ursa Major, the Great Bear)
- Use the **pointer stars** (Merak and Dubhe) to find **Polaris, the North Star**
- Find **Cassiopeia**, the W, as a backup when the Plough is hidden
- **Star-hop** from Orion's belt to **Sirius**, the brightest star in the night sky
- Understand **why the sky turns around Polaris** during the night
- Turn to **face north** using only the sky

The stars are placed using their **real catalogue positions** and the sky is tilted for the latitude of Dublin (53.35° N), so the patterns look the same as they do outside.

## How the Learner Learns

Every step follows the same loop: **Show → Try → Check**.

1. **Show:** the experience demonstrates. Stars pulse in order and the constellation lines draw themselves in.
2. **Try:** the lines fade and the learner does it themselves by selecting the stars in order.
3. **Check:** each correct star gives a chime, a burst of particles, a pop animation and (on Quest) a controller vibration. Wrong stars flash red with a low buzz. After two wrong answers in a row the correct star blinks gold as a hint.

The steps build on each other:

### Intro: Get Comfortable
The learner looks around the sky and selects any star. This teaches the controls before the real lesson starts.

### Step 1: Spot the Plough
The Plough is demonstrated, then the learner traces it themselves: from the end of the handle, round the bowl and back to where the handle joins.

### Step 2: The Pointer Stars
The learner selects Merak, then Dubhe, then follows the line about five times further to find Polaris.

### Step 3: Cassiopeia, the W
On the opposite side of Polaris from the Plough, the learner traces Cassiopeia's W. This is a backup for finding Polaris.

### Step 4: Star-hop from Orion
The learner turns around to face south and selects Orion's three belt stars from right to left, then hops along the same line to Sirius.

### Step 5: The Moving Sky
Six hours pass in a few seconds while the learned constellations circle overhead. Then the learner moves time themselves and answers a question: *which star stayed still?* (Polaris.)

### Step 6: Lights Out (Final Test)
All names and lines disappear and the sky spins to a random time of night. The learner has to:
1. Find Polaris from memory
2. Physically turn to face north, then confirm

They are scored on time and mistakes (out of 1000, rated 1–3 stars). Afterwards they can keep exploring: selecting any star shows its name, and they can move freely through time.

---

## How to Use

### Running it
1. Clone this repo.
2. Open Godot 4.7, click **Import**, and select `project.godot`.
3. Press **F5** (Run Project).

The project checks for a headset when it starts:
- **No headset:** it runs on the desktop with mouse and keyboard.
- **Headset connected (via OpenXR, e.g. Quest Link):** it runs in XR, with passthrough if the headset supports it.

### Desktop controls

| Action | Control |
|--------|---------|
| Look around | Right-drag, or WASD / arrow keys |
| Select a star | Left-click |
| Zoom | Mouse wheel |
| Move time (Step 5 and after the lesson) | Hold **E** (forward) / **Q** (back) |
| Confirm (facing north in the final test) | **Space** |
| Hint | **H** |
| Skip step | **N** |
| Restart | **R** |
| Fullscreen | **F11** |
| Quit | **Esc** |

### Quest controls

| Action | Control |
|--------|---------|
| Select a star | Point the laser and pull the **trigger** |
| Move time | **Thumbstick** left / right |
| Confirm | **A** or **X** |
| Face north | Physically turn your body |

---

## How It Works

### Project structure

```
scenes/
  main.tscn             Main scene: sky, lesson, panel, feedback, desktop camera, XR rig
  star.tscn             Reusable star (one instance per named star)
scripts/
  main.gd               Detects XR vs desktop, builds environment, routes input
  sky_dome.gd           Builds and rotates the sky, draws constellation lines
  star.gd               A selectable star: mesh, collision, label, feedback animations
  star_data.gd          Real star positions and constellation line data
  lesson_manager.gd     The Show / Try / Check lesson loop and all six steps
  instruction_panel.gd  Lesson text (floating 3D panel in XR, on-screen panel on desktop)
  feedback.gd           Generated sound effects, spatial audio, particle bursts
  desktop_player.gd     Mouse / keyboard camera for testing on PC
  xr_player.gd          Headset and controllers, laser pointers, haptics
shaders/
  star.gdshader             Twinkling star with highlight colour for feedback
  background_stars.gdshader Hundreds of faint twinkling stars that fade below the horizon
  line.gdshader             Glowing constellation lines
```

### Placing real stars
Each star has a **right ascension** (RA) and **declination** (Dec), which are like longitude and latitude on the sky. `SkyDome.equatorial_to_local()` converts these into a point on a dome 6 m around the learner.

The dome uses three nodes:
- **Tilt** is rotated so its Y axis points at the north celestial pole, 53.35° above the northern horizon (the latitude of Dublin). In the world, north is −Z.
- **Spin** rotates around that axis. Its angle comes from the **local sidereal time** (`lst_hours`). Tweening this value makes the sky turn exactly like the real sky, with Polaris staying still because it sits almost on the axis.
- Stars **below the horizon** are hidden and can't be selected, and background stars fade out in the shader.

### The lesson system
`LessonManager` stores each step as a dictionary (type, title, texts, star sequence). There are four step types: `intro`, `trace`, `spin` and `final`. To add a new constellation lesson you only need to add a new `trace` entry, with no new code. Steps use `await` with timers for the "show" animations, and a `_run_id` counter cancels any old animation if the learner skips or restarts.

### Selecting stars
Every star is an `Area3D` with a large collision sphere, so stars are easy to hit. `main.gd` casts a ray from the mouse (desktop) or the controller (XR) using `PhysicsRayQueryParameters3D` and sends the star's name to the lesson. The star under the pointer grows slightly as a hover effect.

### Look, sound and feel
- **Shaders:** stars twinkle using two sine waves with a random phase per star, and light up in cyan (correct), red (wrong) or gold (hint). Values above 1.0 trigger the environment **glow**.
- **Tweens:** lines grow from star to star, stars "pop" with an elastic tween, the panel fades or scales in, and the sky rotates smoothly.
- **Particles:** a `GPUParticles3D` burst on every correct answer and every completed step.
- **Sound:** every sound (chime, buzz, click, completion arpeggio and the looping ambient pad) is **generated in code** from sine waves in `feedback.gd`, so all audio is original. Effects play through `AudioStreamPlayer3D` at the star's position, so they are **spatial**.
- **Haptics:** controller vibration on correct, wrong and complete (Quest).
- **Comfort:** there is no artificial movement. The learner only turns their own head and body. The XR text panel lazily follows the learner's gaze and only moves when they turn away.

---

## What I Built Myself

- All GDScript in `scripts/`: the lesson system, sky maths, star selection, feedback and both player rigs
- All three shaders
- All sound effects and the ambient music (generated in code)
- The lesson content and wording

## What I Borrowed / References

- **Star positions:** standard J2000 catalogue values (right ascension, declination and magnitude) for the named stars. The faint background stars are randomly generated and are decorative only.
- **Godot documentation**, including [XR: Setting up XR](https://docs.godotengine.org/en/stable/tutorials/xr/setting_up_xr.html), [Spatial shaders](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html), [Tweens](https://docs.godotengine.org/en/stable/classes/class_tween.html) and [Ray-casting](https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html)
- **Course labs and class examples:** XR setup and input patterns

## Testing

I have tested this with numerous people and the main feedback i got was the star names were overlapping. Using the controls you can see around and make it out if you zoom in real close but them being too close togther only came out after testing.

## Reflection

_## Reflection

**What I learned**
The biggest thing I learned on this project was shading in Godot. Before this, I had only used the default materials. Writing my own spatial shaders showed me how much control you get over how something looks. The star shader uses two sine waves with a random phase per star so every star twinkles differently, and the same shader handles the feedback colours (cyan for correct, red for wrong, gold for a hint). I also learned that making colours brighter than 1.0 is what triggers the environment glow, which is what makes the stars and constellation lines bloom. The background stars taught me that a shader can work out where a point is in the world, which I used to fade stars out as they sink below the horizon.

**The hardest part**
The hardest part was not the code but writing the instructions for the learner. It is easy to forget that a new user doesn't know what I know. Each step had to explain one idea clearly, tell the learner exactly what to do, and not overload them with text. I ended up using the same pattern for every step (show them, let them try, then check), so the learner always knows what is expected. I also added hints that appear after two wrong answers, so nobody gets stuck.

**Testing**
My tester showed me that some star names sit too close together and are hard to read, for example Megrez and Phecda, and Dubhe and Merak. I hadn't noticed this because I already knew which star was which. This taught me how important it is to test with someone who has never seen the project. To fix it, I would offset the labels so they don't overlap, or only show the names of the stars in the current step.

**What I would do with more time**
I would add hand tracking using the Hand Pose Detector, so the learner could point at stars with their finger and use gestures instead of controllers. Pointing at the sky with your own hand is much closer to how you would really find stars outside, so it would make the experience feel more natural. I would also test the project on the Quest in passthrough and record a voice-over for the instructions.
