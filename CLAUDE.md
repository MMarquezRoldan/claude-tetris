# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Browser Tetris in vanilla JavaScript + HTML5 Canvas. No dependencies, no `package.json`, no build step, no tests, no linter. The README and UI text are in Spanish; keep user-facing strings in Spanish.

## Running

Open `index.html` directly, or serve the folder statically (preferred):

```bash
python -m http.server 8000   # then open http://localhost:8000
```

There is no automated test suite; verify changes by playing in the browser.

## Architecture

Three files: `index.html` (DOM: board canvas, side panel with SCORE/LINES/LEVEL, next-piece canvas, overlay), `style.css` (dark theme), and `game.js` (all logic).

`game.js` is a single script with module-level mutable state (`board`, `current`, `next`, `score`, `lines`, `level`, `paused`, `gameOver`, `lastTime`, `dropAccum`, `dropInterval`, `animId`) shared by plain functions — no classes or modules.

- **Board**: `ROWS × COLS` matrix; `0` = empty, `1–7` = piece type, which is also the index into `COLORS` and `PIECES`. Piece shape matrices store their type number in filled cells, so merging copies the color index directly.
- **Piece lifecycle**: `spawn()` promotes `next` → `current` and creates a new `next`; if the new `current` collides immediately, `endGame()` fires. `lockPiece()` = `merge()` → `clearLines()` → `spawn()`. Both gravity (in `loop`) and soft/hard drop route through `lockPiece()`.
- **Rotation**: `rotateCW` (transpose + reverse) with simple horizontal kicks `[0, -1, 1, -2, 2]` in `tryRotate` — not SRS.
- **Loop**: `requestAnimationFrame`-driven; accumulates `dt` into `dropAccum` and drops one row when it exceeds `dropInterval`. Pause/game over work by cancelling `animId`.
- **Scoring/level**: `LINE_SCORES[cleared] * level`; hard drop +2/cell, soft drop +1/row. `level = floor(lines/10)+1`; `dropInterval = max(100, 1000 - (level-1)*90)`.
- **Rendering**: `draw()` redraws everything each frame (grid, board, ghost at alpha 0.2, current piece). `drawNext()` is only called on spawn. `updateHUD()` must be called explicitly after score/lines/level changes.

## Gotchas

- `COLS`, `ROWS`, `BLOCK` in `game.js` must match the `<canvas id="board">` `width`/`height` in `index.html` (`COLS*BLOCK` × `ROWS*BLOCK`).
- Known bugs in current code:
  - When gravity in `loop()` triggers game over, `endGame()` cancels the frame but `loop()` then schedules another, so the loop keeps running behind the overlay.
  - Resuming from pause (`togglePause`) doesn't re-hide the overlay.
- The in-page controls list omits `X` (alternate rotate key) that the README documents.
