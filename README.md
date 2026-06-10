# caelestia-alchemist

A tiny, fully hand-pixelled **Edward Elric** who lives on your desktop.
Click him: he **claps**, a **transmutation circle** flashes, sparks fly —
and your wallpaper transmutes. On [Caelestia](https://github.com/caelestia-dots/caelestia),
the whole desktop re-themes with it (Material You dynamic colors).

Equivalent exchange: one click, one new desktop.

<p align="center">
  <img src="assets/screenshot.png" width="260" alt="GBA-style pixel Edward Elric on the desktop">
</p>

## What makes it fun

- **No sprite sheet.** Ed is drawn from character grids in QML — every pixel
  is a character in a string, rendered by a ~40-line `PixelSprite.qml`.
  Edit the strings, reshape the boy.
- **Real skeletal animation.** His arms are separate sprites pivoting at the
  shoulder: wind-up → clap → spark burst → transmutation circle (double ring +
  inscribed triangles, drawn on a Canvas) → wallpaper change fires mid-flash.
- **Alive while idle.** Gentle bobbing, antenna twitches, perks up on hover.
- **Desktop-pet layering.** He sits *above* the wallpaper but *below* your
  windows, GBA-overworld sized.

## Requirements

- [Hyprland](https://hypr.land) (any wlroots layer-shell compositor should work)
- [Quickshell](https://quickshell.org) (`quickshell-git` on the AUR)
- [Caelestia](https://github.com/caelestia-dots/caelestia) for the default
  click action (`caelestia wallpaper -r`) — **optional**, see Customizing

## Install

```bash
git clone https://github.com/kichuu/caelestia-alchemist.git
cd caelestia-alchemist
./install.sh
```

Then visit an empty workspace, find Ed at the bottom-right, and click him.
He picks wallpapers from `~/Pictures/Wallpapers` — the more you feed it,
the better his alchemy.

Uninstall: `./install.sh --uninstall`

## Customizing

Everything lives in `~/.config/quickshell/alchemist/shell.qml`:

| What | Where |
|------|-------|
| Click action | the `Process { command: [...] }` block — point it at `swww`, a script, anything |
| Size | `px: 5` on the sprites (pixels per pixel) |
| Colors | the `pal` palette map (coat, hair, gloves, sparks) |
| Shape | the `rows:` string grids — `o` outline, `h` hair, `r` coat, edit away |
| Always on top | `WlrLayer.Bottom` → `WlrLayer.Top` |
| Corner | the `anchors`/`margins` block on the `PanelWindow` |

Reload after editing: `pkill -f 'qs -c alchemist' && qs -c alchemist -d`

## How it works

- `PixelSprite.qml` — renders `rows` of palette-keyed characters as crisp
  rectangles on a `Canvas`. That's the whole sprite engine.
- `shell.qml` — a Quickshell `PanelWindow` on the wlr layer-shell `bottom`
  layer. Body, antenna and both arms are separate `PixelSprite`s; a
  `SequentialAnimation` choreographs the clap; a `Canvas` draws the glowing
  transmutation array; 14 `Rectangle` particles burst from the clap point;
  a `Process` runs the transmutation command.

---

*Made on Arch + Hyprland + Caelestia. Winry would charge you for the repairs.*
