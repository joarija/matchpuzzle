# Perfectly Aligned — Product and Visual Plan

## Purpose

Perfectly Aligned is a calm, tactile puzzle game about rotating designed pieces until their connections line up. The first release should feel like a finished small game: clear at a glance, satisfying to play, and visually coherent on a phone.

**Product promise:** Find the perfect fit. A little puzzle. A moment of calm.

## Product decisions

- Platform: Android phones, portrait first; desktop editor builds support development and review.
- Engine and language: Godot 4.x and typed GDScript where useful.
- First puzzle family: `EDGE_MATCH`.
- Later puzzle family: `CURVED_PATH`, with its own data and validator behind shared board and rotation contracts.
- First playable content: one handcrafted 2×2 puzzle with a verified solution.
- First release scope: a small, complete experience. No accounts, ads, billing, online features, or large level catalogue.
- Visual direction from the written handoff: warm retro modernism. Treat it as a refined print and object design language, not a children's toy style.

## Design goals

1. **Understand the puzzle in seconds.** A player can identify each tile's four edge colours and see which neighbouring pair is being checked.
2. **Make every action legible.** A tap rotates one tile exactly 90° clockwise. Feedback explains what changed.
3. **Keep the screen calm.** One primary action, one board, concise instructions, and restrained motion.
4. **Make the pieces feel intentional.** Consistent geometry, a small colour system, careful spacing, and crisp line work.
5. **Keep rules out of rendering code.** Game state and validators remain testable without UI nodes.

## Visual system

### Art direction

Use the attached `Perfectly-Aligned.svg` as the visual source of truth: warm paper, dark serif title, restrained sans-serif labels, cream square tiles, terracotta/teal/mustard/sage edge shapes, and a quiet center mark. Keep the source's clear modernist geometry and its spacing. Avoid neon effects, toy bevels, random decorations, and playful cartoon styling.

### Palette

| Role | Colour | Hex |
|---|---|---|
| Main canvas | Warm cream | `#F5EBDD` |
| Main ink | Dark brown | `#40352E` |
| Connection A | Terracotta | `#C76B4A` |
| Connection B | Muted teal | `#548B83` |
| Connection C | Mustard | `#D9AD55` |
| Connection D | Sage | `#9BAA83` |

Use the palette consistently. Do not use colour alone for selected, matched, or invalid state: pair colour with position, line weight, or a small label/icon.

### Surface and typography

- Cream background with a very subtle paper grain, low contrast and never behind the tile edges in a way that harms clarity.
- Tiles have a light warm face, a thin dark outline, consistent corner radius, and a soft offset shadow. Keep shadows short and quiet.
- Use one expressive display face for the title and one highly legible sans-serif for controls, labels, and instructions. Bundle fonts with suitable licences.
- Maintain a spacing scale based on 8 dp; reserve generous margins around the board.
- Use short fades and eased rotations; no bounce, confetti, or glow-heavy effects.

### EDGE_MATCH tile language

Each tile is the complete square piece shown in the SVG: a cream card, a small center dot, and four filled trapezoid edge shapes. The four edge shapes are attached to that tile. They are the visible orientation-bearing design.

- A tap rotates the complete tile face clockwise by 90 degrees. All four trapezoid shapes and the center mark turn together inside the fixed board cell; adjacent tiles and the board do not move.
- Colours are properties of the shapes. They travel with their shapes during rotation and are never cross-faded or reassigned independently.
- Keep the cream corner channels and center dot so the four edge pieces read as one deliberate tile design, matching the attached reference.
- A shared connection is assessed at the fixed board seam: right-to-left or bottom-to-top edge shapes must have the same colour.
- Show seam progress with a concise match count and restrained seam cue. Preserve the original edge colours during feedback.
- A selected tile may receive a thin outline and slight elevation; do not recolour it.
- Animate a quarter-turn over 160–200 ms. Queue rapid taps so every input produces one complete rotation.

### Layout

- Portrait canvas, responsive to narrow and tall phones.
- Header: small chapter/level label, title, and a compact progress indicator.
- Board: centered in the main visual area, large enough for reliable touch, with consistent 8–12 dp gaps.
- Hint/instruction: one sentence below or above the board, changing to concise match feedback during play.
- Footer: Reset as a secondary control; Continue appears only after completion.
- Keep hit areas at least 48 dp, including controls and tiles.
- Support system safe areas, display cutouts, and text scaling without clipping.

## First session and screens

### 1. Start screen

- Title and concise tagline.
- One primary button: **Play** or **Continue** depending on saved progress.
- Small **How to play** entry that opens a short, skippable overlay.
- Do not include level grids, settings pages, shop controls, or decorative navigation in the first prototype.

### 2. Puzzle screen

- Level label such as `FIRST CONNECTIONS · 01`.
- Short instruction: `Rotate each square until the colours meet.`
- 2×2 board with clear edge zones and visible seams.
- A clear match count plus a visible state cue on every internal seam. Do not rely on the count alone.
- A **Hint** button with the current hint-credit count.
- Move count can be shown as optional feedback, but there is no timer or pressure.
- Reset button with immediate reset; no confirmation dialog for this reversible action.

### 3. Completion state

- Preserve the solved board as the visual focus.
- Show a brief success label and move count.
- Save completion locally.
- Offer **Play again** for the milestone and leave a clean extension point for **Next puzzle**.

### 4. Pause/resume

- Let the OS suspend/resume normally; persist the current orientation and move count so a returning player can continue.
- Avoid a blocking pause modal on mobile unless an explicit pause control is later added.

## Tap and connection feedback

Every tap should confirm both the input and the puzzle result:

1. On press, the chosen tile depresses by a small amount (about 2 dp) and returns to its normal elevation.
2. The complete square tile turns exactly 90 degrees clockwise in 160–200 ms. Its four coloured edge shapes remain attached and rotate with it.
3. Each shared seam shows its own result. A match gets a short, soft teal bridge or dot that stays visible while the match remains. A mismatch keeps a visible gap and gets one restrained terracotta pulse. Do not recolour or independently animate the tile's edge shapes.
4. The status line reports the count, such as `2 of 4 connections match`, but edge-level cues remain visible so the player can tell which connections are right.
5. Completing the board gives one calm, brief confirmation across the four seams, then shows the completion state.

Feedback must not obscure the four tile edges or depend only on red/green. Keep the board still while a tile turns.

## Hint credits and hint behavior

Hints are earned through play, with no purchase, advertisement, timer, or performance pressure.

- Give the player **2 welcome hint credits** when the first puzzle begins, so the first level is never a dead end.
- Award **1 credit the first time each level is completed**. Replaying a level does not farm more credits.
- Save the balance locally with progress. Show it beside the Hint button before use and confirm the credit is spent after use.
- One credit reveals one actionable clue: highlight a tile and show a small clockwise cue for its next useful turn. Do not immediately reveal the whole board.
- Choose a clue that improves the current board or moves one tile toward the known solution. If the player acts on it, clear the cue and allow the next hint to be requested.
- If there is no useful single turn, point out a mismatched seam and explain which two edge colours need to meet.
- Keep reset free and independent from hint credits. Never punish a player for experimenting.

For the single-level prototype, the two welcome credits cover the first puzzle. The completion reward becomes meaningful when more authored levels are added.

## Gameplay and rules

### EDGE_MATCH

- A tile stores four edge values in canonical order: top, right, bottom, left, plus a quarter-turn rotation state.
- Clockwise rotation turns the whole square tile. Its visual and model mapping is new top ← old left, new right ← old top, new bottom ← old right, and new left ← old bottom.
- Validate only internal seams: right-to-left and bottom-to-top.
- A board is solved when every internal seam matches.
- The level definition stores both the known solved arrangement and the playable starting rotations. The starting state must not already be solved.
- Reset restores the exact starting state and resets the move counter.
- Deterministic generation is seeded and reproducible; authored levels remain the source of truth for the first content.

### CURVED_PATH extension (not gameplay in this milestone)

Represent a curved tile as a list of path segments. Each segment contains a colour and two designated boundary endpoints. Endpoints use a canonical side plus a normalized position along that side; segment geometry is presentation data derived from these endpoints and a curve style. Rotation transforms endpoint sides and positions through the same shared quarter-turn contract.

Proposed validation:

1. Validate that endpoint references are on valid tile boundaries and that every segment has exactly two endpoints.
2. Apply each tile's rotation to its endpoint coordinates.
3. For every shared board seam, compare endpoints that meet within a defined positional tolerance and require matching path colour and compatible connectivity.
4. Ensure required entry points connect to their designated exits through uninterrupted same-colour paths.
5. Reject dangling required endpoints, unintended colour changes, and invalid data; allow decorative outer endpoints only when the level definition marks them as permitted.
6. Keep this validator separate from `EDGE_MATCH` and unit test it before any curved gameplay UI is introduced.

## Modes and progression

Use **both** explicit mode choice and guided progression, with clear boundaries:

- The first playable build contains `EDGE_MATCH` only and labels the chapter `A / EDGE TILES`.
- Do not show a dead or misleading mode switch while curved gameplay is unavailable. The first screen stays focused on the playable mode.
- When `CURVED_PATH` is implemented and unlocked, add a simple mode selector for unlocked modes. Players can switch freely and replay levels in either mode.
- Introduce the second mode through a clearly labelled chapter transition and a short rules tutorial. Do not silently change the tile rules in the middle of a puzzle.
- Later mixed chapters can combine concepts only after the player has completed introductory levels in both modes. Every level keeps an explicit puzzle type and clear instruction.

This gives players control while still letting the campaign teach new shapes in a deliberate sequence.

## Technical shape

Suggested responsibilities, adapted to the existing project rather than copied mechanically:

- **Tile rotation contract:** shared pure logic for quarter-turns and direction transforms.
- **Puzzle model:** typed data for board size, tile definitions, rotations, level identity, and solution.
- **EDGE_MATCH validator:** pure function that reports each seam's expected/actual match and whole-board solved state.
- **CURVED_PATH validator:** future pure validator consuming curved path data.
- **Level repository:** loads versioned data-driven level definitions and checks their known solution.
- **Game/session controller:** coordinates moves, reset, move count, and completion events.
- **Views:** draw state, animate rotation, and forward taps; never decide puzzle correctness.
- **Save service:** independent local persistence for unlocked/completed levels, hint credits, unlocked modes, and an in-progress session.
- **App lifecycle:** save on suspension and restore safely on resume/reopen.

Keep the first version small; add a module only when it gives a clear responsibility boundary. Avoid external runtime dependencies.

## First playable milestone acceptance checklist

- [ ] Godot 4.x project opens from the project folder and starts in portrait configuration.
- [ ] Start screen launches the puzzle.
- [ ] The board always shows four square tiles on supported portrait sizes.
- [ ] Every tile tap rotates clockwise exactly once; four taps return to the original orientation.
- [ ] Edge colours stay attached to their correct tile sides during animation.
- [ ] Every tile press gives visible feedback and the whole tile completes one 90-degree turn.
- [ ] Each internal seam visibly communicates match or mismatch; the match count alone is insufficient.
- [ ] The first puzzle starts with two hint credits and a hint reveals one useful next action.
- [ ] First-time level completion awards one locally saved hint credit.
- [ ] The authored scramble differs from the solved board and the documented solution solves it.
- [ ] Completion triggers only when all four internal seams match.
- [ ] Reset restores the authored starting state and move count.
- [ ] Current game state survives an app pause/resume and a normal reopen.
- [ ] Automated tests cover rotation, horizontal and vertical seam checks, solved state, invalid data, reset, save/load, and level solution validity.
- [ ] Headless project startup and relevant tests are executed and their real results recorded.
- [ ] A Windows/editor screenshot and at least one Android portrait screenshot are reviewed before calling the visual pass complete.

## Delivery phases

### Phase 0 — Reference and baseline

1. Confirm the actual project folder and preserve its current files.
2. Collect the ChatGPT-generated concept images in the project or attach them to the active session.
3. Capture a screenshot of the current app and record the specific mismatch against the concept.
4. Verify Godot 4.x, export templates, Android SDK, and existing tests.

**Exit:** a reproducible project, accessible visual references, and a baseline screenshot.

### Phase 1 — Visual direction lock

1. Agree on the warm retro modernist palette and typography.
2. Draw one tile at final in-game size, including correct, incorrect, selected, and outer-edge states.
3. Review a full 2×2 board mockup at phone scale.
4. Tune line width, gaps, type hierarchy, shadows, and contrast before polishing all screens.

**Exit:** approved tile and board appearance that communicates the rule without explanation.

### Phase 2 — Foundation and engine

1. Audit the existing project and keep valid code/assets.
2. Isolate shared rotation, edge data, level data, and the edge validator.
3. Add deterministic level loading and solution verification.
4. Write and run core unit tests.

**Exit:** tested engine with one validated authored level, independent of scene rendering.

### Phase 3 — Playable 2×2 loop

1. Wire menu, board, tile views, touch input, whole-piece rotation animation, per-seam feedback, completion, and reset.
2. Add two welcome hint credits, one-step hints, and one-credit first-completion rewards.
3. Add pause/resume lifecycle handling and local save/restore for puzzle state and hint balance.
4. Test mouse/touch behavior and rapid taps.

**Exit:** complete playable loop on Windows/editor and a debug Android build when prerequisites permit.

### Phase 4 — Visual polish and accessibility

1. Apply the approved visual system across menu, puzzle, and completion states.
2. Review at multiple phone aspect ratios and text scales.
3. Add reduced-motion behavior and a non-colour-only cue for seam feedback.
4. Tune sound/haptics only after the visual and core interaction are stable.

**Exit:** reviewed screen captures and no legibility or layout defects on target sizes.

### Phase 5 — Small content expansion

Add a handful of authored EDGE_MATCH levels, each with a known solution, verified scramble, and deliberate increase in one difficulty dimension at a time. Expand toward 12 only after observing that the first puzzle is understood and enjoyable.

### Phase 6 — CURVED_PATH design and implementation

First document a concrete sample level and endpoint model. Add data structures and tests, then the separate validator. Only after validation and a visual prototype are approved should curved gameplay enter the UI.

After its introductory chapter is playable, expose it in the mode selector. Keep level-by-level campaign progression available for players who prefer a guided route.

## Verification and reporting

For every implementation phase, report:

- Files changed and why.
- Exact commands run and actual test/build results.
- How to open and play the current project.
- Known defects and blocked prerequisites.
- A screenshot or build artifact when one was actually produced.

Do not call the app commercially ready, Android tested, or visually approved until those checks have been performed.

## Current implementation note

The Godot project has been copied into this workspace and the attached SVG is now the visual reference. The playable `EDGE_MATCH` view is being updated to use the complete rotating trapezoid tile design. The `CURVED_PATH` half of the SVG remains a reference for a later gameplay phase and is not part of this milestone.
