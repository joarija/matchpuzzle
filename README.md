# Perfectly Aligned

Perfectly Aligned is a Godot 4.8 GDScript puzzle prototype. The first playable level is a deterministic 2×2 `EDGE_MATCH` board. Tap any square to rotate the entire tile clockwise; its four coloured trapezoid shapes travel with the tile. Reset restores the seeded starting layout.

The visual reference is [Perfectly-Aligned.svg](assets/Perfectly-Aligned.svg): cream cards, a dark serif title, and terracotta, teal, mustard, and sage edge shapes. Curved connections remain a documented future puzzle type and are not playable yet.

## Run

Open `project.godot` in Godot 4.8. From a terminal where Godot is on `PATH`:

```powershell
godot --path .
```

## Tests

```powershell
godot --headless --editor --path . --quit
godot --headless --path . --script res://tests/run_tests.gd
```

## Architecture

- `RotatableTile` defines shared clockwise and counter-clockwise quarter turns.
- `EdgeMatchTile` and `EdgeMatchValidator` hold the playable tile data and rules.
- JSON level data contains each authored solution and seed; the initial board is generated deterministically from that seed.
- `PuzzleValidator` is the validator contract. `docs/curved_path_design.md` records the future `CURVED_PATH` model and validation rules. Curved gameplay is not part of this milestone.
- `SaveStore` persists the current rotations and completed level IDs locally.

Android export templates and the Android SDK must be configured in Godot's editor before creating an Android build. Android export has not been run from this workspace copy.
