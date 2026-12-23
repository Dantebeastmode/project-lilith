# Pixel movement • build pixel01

- **What changed** — `project.godot` starts `scenes/pixel_touch.tscn` on this branch. The original cube scene remains available. `scripts/pixel_touch.gd` draws a grayscale field, blob and thumbstick. `scripts/systems/BuildInfo.gd` supplies the visible ID.
- **Why** — Check one-thumb movement on the lead's Pixel before choosing a combat trigger. No combat, gathering or final art.
- **How** — Touch anywhere in landscape and drag from that point. The first finger owns the stick. Eight unit vectors keep speed constant. Returning to center, lifting, canceling, resizing or losing focus stops movement. The camera follows outside the central area. A desktop mouse drag is also supported.
- **Tuning knobs** — 270 logical pixels/s, 90 px radius, 19 px start and 13 px stop thresholds. A 0.065 radian turn margin suppresses direction flicker.
- **Known follow-ups** — Physical Pixel validation pending. Record model, Android version, build ID and whether straight-to-diagonal transitions feel smooth. Check for drift on lift, after a second touch and after switching apps.

## Reproduce

From the `project-lilith` folder on `feature/pixel-touch`, use Godot 4.7 with Android debug templates, Android SDK and a local debug signing key. The `Pixel Debug` preset in `export_presets.cfg` targets ARM64 with package ID `org.projectlilith.pixeltest`. Keep keys outside the repository.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script tests/touch_test.gd
godot --headless --export-debug "Pixel Debug" ../Lilith-pixel01.apk
adb install -r ../Lilith-pixel01.apk
```

The simulated touch test measured 135 logical pixels in 0.5 seconds in every direction. On the phone, open **Lilith Movement**, hold right, roll diagonally upward, then lift. Expect E → NE → Stopped with no speed jump or sliding. Sweep all eight headings without lifting.
