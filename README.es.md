# Cierre convexo: incremental y divide y vencerás

[English](README.md) · **Español**

Web interactiva que calcula el cierre convexo de una nube de puntos del plano con dos algoritmos, uno **incremental** y otro de **divide y vencerás**, y enseña cada paso con un reproductor.

**Web:** https://pilarperezhernandez.github.io/convex-hull-sagemath/ (el idioma se cambia arriba a la derecha)

Proyecto final de **Geometría Computacional** (3.º del Grado en Ingeniería Matemática e Inteligencia Artificial, iMAT, Universidad Pontificia Comillas ICAI, curso 2026-2027).

Autoras: **Sofía Sánchez Guillán** (algoritmo incremental), **Jimena Zubizarreta Gómez** (algoritmo de divide y vencerás) y **Pilar Pérez Hernández** (web interactiva).

## Qué hace

- Se elige una nube de puntos: aleatoria, sobre un círculo, en una rejilla o dibujada a mano.
- Al pulsar *Lanzar applet interactiva ahora*, los puntos se envían a [SageMathCell](https://sagecell.sagemath.org), donde se ejecutan los dos algoritmos en SageMath con aritmética exacta.
- La web recibe el cierre y todos los pasos de cada algoritmo y los dibuja: el punto nuevo y sus tangentes en el incremental, los subproblemas y los puentes en divide y vencerás.
- Se pueden comparar los dos algoritmos sobre la misma nube y ver los pasos y el tiempo de cada uno.
- Está en inglés y en español, con modo claro y oscuro.

Los dos algoritmos devuelven los vértices del cierre en sentido antihorario, empezando por el menor punto en orden (x, y), sin puntos repetidos ni puntos alineados en mitad de una arista. Los dos tienen coste O(n log n).

## Archivos

| Archivo | Contenido |
|---|---|
| `index.html` | La web completa, en un único fichero |
| `code/incremental.sage` | Algoritmo incremental |
| `code/divide_and_conquer.sage` | Algoritmo de divide y vencerás |
| `code/convex_hull_one_cell.sage` | Los dos algoritmos y una applet con `@interact`, para pegar en una celda de SageMath o Jupyter |
| `code/convex_hull_web_cell.sage` | La celda que ejecuta la web en SageMathCell |
| `code/convex_hull_tests.py` | Batería de pruebas: 15 casos especiales y 300 nubes aleatorias |

## Pruebas

Pega en una celda de SageMath el código de un algoritmo y debajo `convex_hull_tests.py`, y ejecuta:

```python
comprobar(cierreIncremental)
comprobar(cierreDyV)
```

Los dos algoritmos pasan las 315 pruebas.

## Requisitos

Solo un navegador con conexión a internet: el cálculo se hace en los servidores gratuitos de SageMathCell y no hay que instalar nada.
