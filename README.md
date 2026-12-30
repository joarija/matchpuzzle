# Perfectly Aligned

Perfectly Aligned is a Godot 4.8 GDScript puzzle prototype. The first playable level is a deterministic 2×2 `EDGE_MATCH` board. Tap any square to rotate the entire tile clockwise; its four coloured trapezoid shapes travel with the tile. Reset restores the seeded starting layout.

The visual reference is the attached Perfectly-Aligned.svg: cream cards, a dark serif title, and terracotta, teal, mustard, and sage edge shapes. Curved connections remain a documented future puzzle type and are not playable yet.

## Run

Open `project.godot` in Godot 4.8. From a terminal where Godot is on PATH: `godot --path .`

## Tests

`godot --headless --editor --path . --quit`
`godot --headless --path . --script res://tests/run_tests.gd`

## Architecture

`RotatableTile` defines shared quarter turns; `EdgeMatchTile` and `EdgeMatchValidator` hold current rules. JSON levels contain the authored solution and seed; the starting board is generated deterministically. `PuzzleValidator` is the validator contract. `docs/curved_path_design.md` records the future CURVED_PATH model and validation rules. `SaveStore` persists rotations and completed level IDs locally.

Android export templates and the Android SDK must be configured in Godot before creating an Android build; Android export has not been run from this workspace copy.
