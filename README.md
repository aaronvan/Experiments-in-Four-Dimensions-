## Running the Program

```bash
swift code.swift
```

Or compile and run:

```bash
swiftc code.swift -o experiments && ./experiments
```

## Project Overview

This is a Swift port of an Applesoft BASIC program from the 1983 book
*Experiments in Four Dimensions* by David L. Heiserman. The original BASIC
source is preserved in `code.txt` and `code.pdf` as reference.

The program is an interactive CLI tool for geometric transformations on up to
32 points in 1–4 dimensions.

## Architecture

Single-file program (`code.swift`) with no external dependencies. All state is
global:

- `c[3][33][5]` — 3D array storing point coordinates. Index 1 = current
  (working) coords, index 2 = original (backup) coords. Points are 1-indexed
  up to `np`, dimensions 1-indexed up to `nd`.
- `nd` — number of dimensions (1–4), set once at startup
- `np` — number of points (1–32), set when entering coordinates
- `t` — display flag: 1 = showing original, 2 = showing transformed (used in
  `packAndPrint` to label points as `P/N` vs `PN`)

The program flow is: `setup()` → `mainMenu()` (loop) → one of 8 operation
functions → back to menu.

**Key design note from the BASIC original:** The `c` array uses 1-based
indexing throughout (indices 0 and slot 0 are unused), matching the original
BASIC `DIM C(2,32,4)` declaration. The restore operation copies `c[2]` back
into `c[1]`; transformations only modify `c[1]`.

## Coordinate System

Axes are referred to as X, Y, Z, W (dimensions 1–4). Rotation operates on
pairs of axes (planes), not around axes — the rotation plane selection maps
differ between 2D, 3D, and 4D cases (see `rotation()` switch block).
