# CURVED_PATH extension design

`CURVED_PATH` is an architectural extension point only. No curved-path board,
rendering, controls, or gameplay validation is included in the first milestone.

## Data model

- A level declares `puzzle_type: "CURVED_PATH"`, dimensions, deterministic
  seed, and a list of tiles, using the same `LevelDefinition` envelope as the
  EDGE_MATCH levels.
- Each tile stores one or more path segments. Each segment has a stable
  `path_id`, a colour ID, and two local boundary ports from `N`, `E`, `S`, `W`.
  A later extension may allow internal nodes or junctions as explicit segment
  shapes, but must not infer those from edge colours.
- A tile's initial quarter-turn is stored or generated from the level seed;
  its authored solved orientation is also retained as the known solution.
- Ports rotate through the shared `RotatableTile` quarter-turn API. Segment
  identity and colour remain attached to that segment while its ports rotate.

## Proposed validation rules

1. Validate dimensions, tile count, port names, and segment shape constraints.
2. For every pair of neighboring boundary ports, require matching path colour
   and reciprocal connectivity (east to west, south to north).
3. Every designated entry must connect through a continuous same-colour path
   to its designated exit. A traversal must reject dangling ends, unintended
   branches, loops when a level disallows loops, and crossings unless the
   level explicitly marks the tile shape as crossing-capable.
4. Enforce the level's endpoint policy: all designated endpoints are used,
   and no path terminates at an undesignated outer boundary.
5. Return the same result envelope as `EdgeMatchValidator` (`valid`, counts,
   and player-facing message) so UI feedback and save flow stay puzzle-type
   agnostic.

When gameplay is introduced, add a `CurvedPathValidator` beside
`EdgeMatchValidator`, add segment drawing to a curved tile view, and dispatch
by `puzzle_type` in the level runner. Existing EDGE_MATCH tile data and rules
remain unchanged.
