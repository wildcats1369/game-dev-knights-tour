# Knight's Journey

A small 3-D chess-board game made with **Godot 4.7.2** and GDScript.

Click any square of the 8×8 board and a knight is placed there. It then computes a
**full-board knight's tour** (a Hamiltonian path that visits every tile exactly once)
and hops across the board, leaving a green trail behind it.

## Running

1. Open `project.godot` in Godot 4.7.2 or later.
2. Press **Play** (F5).
3. Click any tile to start the tour.

No external assets are required — every mesh is a built-in primitive
(`PlaneMesh`, `CylinderMesh`), so the project runs out of the box. The board and
knight are real nodes in the scene files, so they are visible and selectable in
the editor before you press Play.

## Project structure

```
scenes/
  Main.tscn    Main scene: camera, light, board and knight
  Board.tscn   The 8x8 grid
  tile.tscn    Base tile (Area3D + PlaneMesh, class_name Tile)
  red_tile.tscn  Red variant inheriting tile.tscn
  black_tile.tscn Black variant inheriting tile.tscn
  Knight.tscn  The knight piece (placeholder cylinder)
scripts/
  Main.gd      Input, tour solving, animation loop
  Board.gd     Builds the grid, board <-> world conversions
  tile.gd      Base tile logic: colour, hover highlight, green trail
  Knight.gd    Cylinder placeholder and the hopping tween
materials/
  red_tile_material.tres   Reusable red tile material
  black_tile_material.tres Reusable black tile material
```

## How it works

- **Board** — 8×8 grid of `Area3D` tiles, each with a 2×2 `PlaneMesh`, alternating
  red and black in a checkerboard pattern.
- **Input** — moving the mouse highlights the tile under the pointer in yellow; a
  left click casts a ray onto the `y = 0` plane to pick the starting tile.
- **Tour algorithm** — Warnsdorff's rule (always move to the square with the fewest
  onward moves), with backtracking as a fallback so a complete 64-tile tour is always
  found.
- **Animation** — a 0.5 s tween per move using `Tween.TRANS_SINE` and `Ease IN_OUT`,
  plus a small vertical arc so the knight visibly hops.
- **Trail** — each visited tile's material changes to `Color(0.3, 0.8, 0.3)`.

## Ideas for extending

- Swap the cylinder placeholder for a detailed horse model.
- Add a UI overlay with the move count and a reset button.
- Sound effects on each move.
- A difficulty toggle that changes the tween speed.
- A distinct marker for the starting square.