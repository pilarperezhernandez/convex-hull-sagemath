# Convex hull: incremental and divide and conquer

**English** · [Español](README.es.md)

Interactive web page that computes the convex hull of a point cloud in the plane with two algorithms, an **incremental** one and a **divide-and-conquer** one, and shows every step with a player.

**Live demo:** https://pilarperezhernandez.github.io/convex-hull-sagemath/

Final project for **Computational Geometry** (3rd year of the Degree in Mathematical Engineering and Artificial Intelligence, iMAT, Universidad Pontificia Comillas ICAI, 2026-2027).

Authors: **Sofía Sánchez Guillán** (incremental algorithm), **Jimena Zubizarreta Gómez** (divide and conquer algorithm) and **Pilar Pérez Hernández** (interactive web).
## Features

- Choose a point cloud: random, on a circle, on a grid, or drawn by hand.
- Press *Launch interactive applet now* and the points are sent to [SageMathCell](https://sagecell.sagemath.org), where both algorithms run in SageMath with exact arithmetic.
- The page receives the hull and every step of each algorithm and draws them: the new point and its tangents in the incremental algorithm, the subproblems and bridges in divide and conquer.
- Compare both algorithms on the same cloud and see the steps and running time of each.
- Available in English and Spanish, with light and dark mode.

Both algorithms return the hull vertices in counterclockwise order, starting from the smallest point in (x, y) order, with no repeated points and no collinear points in the middle of an edge. Both run in O(n log n) time.

## Files

| File | Contents |
|---|---|
| `index.html` | The whole web page, in a single file |
| `code/incremental.sage` | Incremental algorithm |
| `code/divide_and_conquer.sage` | Divide-and-conquer algorithm |
| `code/convex_hull_one_cell.sage` | Both algorithms and an `@interact` applet, to paste into a SageMath or Jupyter cell |
| `code/convex_hull_web_cell.sage` | The cell the web page runs on SageMathCell |
| `code/convex_hull_tests.py` | Test suite: 15 special cases and 300 random clouds |

The code comments are in Spanish.

## Tests

Paste the code of one algorithm into a SageMath cell, add `convex_hull_tests.py` below it and run:

```python
comprobar(cierreIncremental)
comprobar(cierreDyV)
```

Both algorithms pass all 315 tests.

## Requirements

Only a web browser with an internet connection: the computation runs on the free SageMathCell servers, so nothing has to be installed.
