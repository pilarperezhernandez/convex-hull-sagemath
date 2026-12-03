# Convex hull: incremental and divide and conquer

**English** | [Español](README.es.md)

Interactive web page that computes the convex hull of a point cloud in the plane with two classic algorithms, an **incremental** one and a **divide-and-conquer** one, runs them in **SageMath** and plays back every step.

**Live demo: [pilarperezhernandez.github.io/convex-hull-sagemath](https://pilarperezhernandez.github.io/convex-hull-sagemath/)**

[![Home page of the project](preview.png)](https://pilarperezhernandez.github.io/convex-hull-sagemath/)

Final project for **Computational Geometry**, 3rd year of the Degree in Mathematical Engineering and Artificial Intelligence (iMAT), Universidad Pontificia Comillas ICAI, 2026-2027.

## The applet

![Both algorithms running step by step on the same point cloud](media/applet.gif)

- Choose a point cloud: random, on a circle, on a grid, or placed by hand (clicking on the canvas or typing the points, fractions included).
- Run one algorithm or **compare both** side by side on the same cloud.
- Step through the run with the player: the new point and its tangents in the incremental algorithm, the subproblems and the bridges in divide and conquer.
- The page checks that both algorithms return exactly the same hull and shows how long each one took.
- English and Spanish, light and dark mode.

## How it works

The page does not compute anything by itself. All the geometry runs in SageMath:

1. The page builds the point cloud and writes it into a SageMath cell that contains the code of both algorithms.
2. The cell runs on [SageMathCell](https://sagecell.sagemath.org), the free public SageMath server.
3. Coordinates are converted to exact rationals (`QQ`), so every orientation test is exact and collinear points are never misclassified because of rounding.
4. SageMath returns the hull, the running time and every step of each algorithm as JSON.
5. The page reads that JSON and draws the steps.

Nothing has to be installed: a browser with an internet connection is enough.

## The algorithms

Both algorithms rely on a single primitive, the **signed area** of a triangle, whose sign tells whether a point lies to the left of, to the right of, or on a line. Both return the hull vertices in counterclockwise order, starting from the smallest point in (x, y) order, with no repeated points and no collinear points in the middle of an edge. With that common format the two results can be compared directly.

**Incremental.** Points are sorted by (x, y) and added one at a time. Each new point lies to the right of all previous ones, so it is always a new vertex. The two tangents from it to the current hull are found by walking from the last point added, and the vertices between them are removed. The hull is stored as a doubly linked list, so every removal costs O(1). Each vertex is removed at most once, so all insertions together cost O(n), and the total is **O(n log n)**, the cost of sorting.

**Divide and conquer** (Preparata and Hong, 1977). Points are sorted once and split into a left and a right half, recursively, down to groups of at most three points. Two hulls are merged by finding the lower and upper bridges between them and discarding the vertices in between. The cost satisfies T(n) = 2T(n/2) + O(n), so it is also **O(n log n)**, which is optimal, since sorting reduces to computing a convex hull.

## Results

Running time in SageMath 10.5 on random clouds with integer coordinates:

| Points | Incremental | Divide and conquer |
|---:|---:|---:|
| 1,000 | 0.004 s | 0.015 s |
| 10,000 | 0.044 s | 0.148 s |
| 100,000 | 0.74 s | 1.36 s |

Same asymptotic cost, but the incremental algorithm is faster at every size: after sorting it makes a single pass, while divide and conquer works at every level of the recursion.

## Tests

`code/convex_hull_tests.py` contains 315 tests: 15 hand-picked special cases (a single point, repeated points, all points collinear, collinear points on the edges, several points with the same x, points on a circle, very thin shapes...) and 300 random clouds. Every output is checked against a reference implementation (Andrew's monotone chain). Both algorithms pass all of them, and they were also compared with each other on more than 3,000 random clouds.

To run the tests, paste the code of one algorithm into a SageMath cell, add `convex_hull_tests.py` below it and run:

```python
comprobar(cierreIncremental)
comprobar(cierreDyV)
```

## Repository

| File | Contents |
|---|---|
| `index.html` | The whole web page, in a single file |
| `code/incremental.sage` | Incremental algorithm |
| `code/divide_and_conquer.sage` | Divide-and-conquer algorithm |
| `code/convex_hull_one_cell.sage` | Both algorithms and an `@interact` applet, to paste into a SageMath or Jupyter cell |
| `code/convex_hull_web_cell.sage` | The cell the web page runs on SageMathCell |
| `code/convex_hull_tests.py` | Test suite |

The code comments are in Spanish.

## Authors

- **Sofía Sánchez Guillán** ([@ssanchezguillan](https://github.com/ssanchezguillan)): incremental algorithm
- **Jimena Zubizarreta Gómez** ([@jimenazubii](https://github.com/jimenazubii)): divide and conquer algorithm
- **Pilar Pérez Hernández** ([@pilarperezhernandez](https://github.com/pilarperezhernandez)): interactive web page and SageMath applet

## References

- F. P. Preparata and S. J. Hong, "Convex hulls of finite sets of points in two and three dimensions", *Communications of the ACM*, 20(2), 87–93, 1977.
- F. P. Preparata and M. I. Shamos, *Computational Geometry: An Introduction*, Springer, 1985.
- J. O'Rourke, *Computational Geometry in C*, 2nd ed., Cambridge University Press, 1998.
