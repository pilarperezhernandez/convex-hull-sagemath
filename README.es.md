# Cierre convexo: algoritmo incremental y divide y vencerás

[English](README.md) | **Español**

Web interactiva que calcula el cierre convexo de una nube de puntos del plano con dos algoritmos clásicos, uno **incremental** y otro de **divide y vencerás**, los ejecuta en **SageMath** y reproduce cada paso.

**Web: [pilarperezhernandez.github.io/convex-hull-sagemath](https://pilarperezhernandez.github.io/convex-hull-sagemath/)**

[![Portada de la web del proyecto](preview.png)](https://pilarperezhernandez.github.io/convex-hull-sagemath/)

Proyecto final de **Geometría Computacional**, 3.º del Grado en Ingeniería Matemática e Inteligencia Artificial (iMAT), Universidad Pontificia Comillas ICAI, curso 2026-2027.

## La applet

![Los dos algoritmos paso a paso sobre la misma nube](media/applet.gif)

- Se elige la nube de puntos: aleatoria, en círculo, en rejilla o a mano (haciendo clic en el dibujo o escribiendo los puntos, también con fracciones).
- Se ve un algoritmo o se **comparan los dos** a la vez sobre la misma nube.
- El reproductor enseña cada paso: el punto nuevo y sus tangentes en el incremental, los subproblemas y los puentes en divide y vencerás.
- La web comprueba que los dos algoritmos devuelven exactamente el mismo cierre y muestra cuánto ha tardado cada uno.
- En español y en inglés, con modo claro y oscuro.

## Cómo funciona

La web no calcula nada por sí misma. Toda la geometría se hace en SageMath:

1. La web crea la nube y la escribe en una celda de SageMath que contiene el código de los dos algoritmos.
2. La celda se ejecuta en [SageMathCell](https://sagecell.sagemath.org), el servidor público y gratuito de SageMath.
3. Las coordenadas se convierten en racionales exactos (`QQ`), así que todos los tests de orientación son exactos y unos puntos alineados nunca se confunden por el redondeo.
4. SageMath devuelve en JSON el cierre, el tiempo y todos los pasos de cada algoritmo.
5. La web lee ese JSON y dibuja los pasos.

No hay que instalar nada: basta un navegador con conexión a internet.

## Los algoritmos

Los dos se apoyan en una sola operación, el **área signada** de un triángulo, cuyo signo dice si un punto está a la izquierda de una recta, a la derecha o sobre ella. Los dos devuelven los vértices del cierre en sentido antihorario, empezando por el menor punto en orden (x, y), sin puntos repetidos ni puntos alineados en mitad de una arista. Con ese formato común los dos resultados se pueden comparar directamente.

**Incremental.** Los puntos se ordenan por (x, y) y se añaden de uno en uno. Cada punto nuevo queda a la derecha de todos los anteriores, así que siempre es un vértice nuevo. Las dos tangentes desde él al cierre actual se buscan avanzando desde el último punto añadido, y los vértices que quedan entre ellas se eliminan. El cierre se guarda como lista doblemente enlazada, así que cada eliminación cuesta O(1). Cada vértice se elimina como mucho una vez, por lo que todas las inserciones juntas cuestan O(n) y el total es **O(n log n)**, lo que cuesta ordenar.

**Divide y vencerás** (Preparata y Hong, 1977). Los puntos se ordenan una vez y se parten en una mitad izquierda y otra derecha, recursivamente, hasta grupos de tres puntos o menos. Dos cierres se mezclan buscando los puentes inferior y superior entre ellos y descartando los vértices que quedan en medio. El coste cumple T(n) = 2T(n/2) + O(n), así que también es **O(n log n)**, que es lo óptimo, porque ordenar se reduce a calcular un cierre convexo.

## Resultados

Tiempo en SageMath 10.5 con nubes aleatorias de coordenadas enteras:

| Puntos | Incremental | Divide y vencerás |
|---:|---:|---:|
| 1.000 | 0,004 s | 0,015 s |
| 10.000 | 0,044 s | 0,148 s |
| 100.000 | 0,74 s | 1,36 s |

El coste asintótico es el mismo, pero el incremental es más rápido en todos los tamaños: tras ordenar hace una sola pasada, mientras que divide y vencerás trabaja en cada nivel de la recursión.

## Pruebas

`code/convex_hull_tests.py` contiene 315 pruebas: 15 casos especiales elegidos a mano (un solo punto, puntos repetidos, todos alineados, alineados sobre las aristas, varios puntos con la misma x, puntos en un círculo, formas muy finas...) y 300 nubes aleatorias. Cada salida se compara con una implementación de referencia (la cadena monótona de Andrew). Los dos algoritmos pasan todas, y además se compararon entre sí en más de 3.000 nubes aleatorias.

Para ejecutarlas, pega en una celda de SageMath el código de un algoritmo, añade debajo `convex_hull_tests.py` y ejecuta:

```python
comprobar(cierreIncremental)
comprobar(cierreDyV)
```

## Repositorio

| Archivo | Contenido |
|---|---|
| `index.html` | La web completa, en un único fichero |
| `code/incremental.sage` | Algoritmo incremental |
| `code/divide_and_conquer.sage` | Algoritmo de divide y vencerás |
| `code/convex_hull_one_cell.sage` | Los dos algoritmos y una applet con `@interact`, para pegar en una celda de SageMath o Jupyter |
| `code/convex_hull_web_cell.sage` | La celda que ejecuta la web en SageMathCell |
| `code/convex_hull_tests.py` | Batería de pruebas |

## Autoras

- **Sofía Sánchez Guillán** ([@ssanchezguillan](https://github.com/ssanchezguillan)): algoritmo incremental
- **Jimena Zubizarreta Gómez** ([@jimenazubii](https://github.com/jimenazubii)): algoritmo de divide y vencerás
- **Pilar Pérez Hernández** ([@pilarperezhernandez](https://github.com/pilarperezhernandez)): web interactiva y applet de SageMath

## Referencias

- F. P. Preparata y S. J. Hong, «Convex hulls of finite sets of points in two and three dimensions», *Communications of the ACM*, 20(2), 87–93, 1977.
- F. P. Preparata y M. I. Shamos, *Computational Geometry: An Introduction*, Springer, 1985.
- J. O'Rourke, *Computational Geometry in C*, 2.ª ed., Cambridge University Press, 1998.
