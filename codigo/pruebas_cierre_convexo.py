# =====================================================================
# BATERÍA DE PRUEBAS PARA EL CIERRE CONVEXO  (Proyecto Final 5 - GC)
# ---------------------------------------------------------------------
# Uso (en SageMath / Jupyter, después de definir tu función):
#
#     comprobar(cierreDyV)          # o comprobar(cierreIncremental)
#
# Tu función debe recibir una lista de puntos [[x,y], ...] y devolver
# los vértices del cierre convexo:
#   - en sentido ANTIHORARIO,
#   - SIN puntos repetidos,
#   - SIN puntos colineales en mitad de una arista (solo vértices "de verdad").
# (Si en el grupo acordáis otro convenio, se cambia aquí y ya está.)
# =====================================================================

import random


def _area(a, b, c):
    # Doble del área signada: > 0 si c está a la izquierda de a->b
    return (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])


def _referencia(P):
    """Cierre de referencia (cadena monótona de Andrew), en antihorario,
    sin colineales ni repetidos. Solo sirve para comparar."""
    pts = sorted(set((p[0], p[1]) for p in P))
    if len(pts) <= 2:
        return [list(p) for p in pts]
    inf, sup = [], []
    for p in pts:
        while len(inf) >= 2 and _area(inf[-2], inf[-1], p) <= 0:
            inf.pop()
        inf.append(p)
    for p in reversed(pts):
        while len(sup) >= 2 and _area(sup[-2], sup[-1], p) <= 0:
            sup.pop()
        sup.append(p)
    return [list(p) for p in inf[:-1] + sup[:-1]]


def _normaliza(C):
    """Rota la lista para que empiece por el menor punto (x, y)."""
    C = [tuple(p) for p in C]
    if not C:
        return C
    i = C.index(min(C))
    return C[i:] + C[:i]


def _diagnostico(P, C):
    """Devuelve una lista de problemas encontrados en la salida C."""
    errores = []
    tuplas = [tuple(p) for p in C]
    ref = _referencia(P)
    if len(set(tuplas)) != len(tuplas):
        errores.append("hay vértices repetidos en la salida")
    n = len(C)
    if n >= 3:
        for i in range(n):
            a, b, c = C[i], C[(i + 1) % n], C[(i + 2) % n]
            s = _area(a, b, c)
            if s < 0:
                errores.append("giro a la derecha en %s -> %s -> %s (¿orden horario o no convexo?)" % (a, b, c))
                break
            if s == 0:
                errores.append("vértice colineal %s entre %s y %s" % (b, a, c))
                break
        for q in P:
            for i in range(n):
                if _area(C[i], C[(i + 1) % n], q) < 0:
                    errores.append("el punto %s queda FUERA del cierre" % (q,))
                    break
            else:
                continue
            break
    if set(tuplas) != set(tuple(p) for p in ref):
        faltan = set(tuple(p) for p in ref) - set(tuplas)
        sobran = set(tuplas) - set(tuple(p) for p in ref)
        if faltan:
            errores.append("faltan vértices: %s" % sorted(faltan))
        if sobran:
            errores.append("sobran vértices: %s" % sorted(sobran))
    elif _normaliza(C) != _normaliza(ref):
        errores.append("vértices correctos pero en orden incorrecto")
    return errores


# ---------------------------------------------------------------------
# Casos de prueba
# ---------------------------------------------------------------------
def _casos_especiales():
    return {
        "1 punto": [[0, 0]],
        "2 puntos": [[0, 0], [3, 1]],
        "triángulo horario": [[0, 0], [0, 4], [4, 0]],
        "3 colineales": [[0, 0], [1, 1], [2, 2]],
        "todos colineales": [[i, 2 * i] for i in range(10)],
        "colineales verticales": [[1, i] for i in range(6)],
        "repetidos": [[0, 0], [0, 0], [2, 0], [2, 0], [1, 3], [1, 3]],
        "cuadrado + centro": [[0, 0], [4, 0], [4, 4], [0, 4], [2, 2]],
        "colineales en aristas": [[0, 0], [2, 0], [4, 0], [4, 2], [4, 4], [2, 4], [0, 4], [0, 2]],
        "misma x (columnas)": [[x, y] for x in (0, 1, 2) for y in (0, 3, 5)],
        "misma x en el corte": [[0, 0], [1, 5], [1, -5], [1, 0], [2, 1], [3, 0]],
        "todos en el cierre (círculo)": [[round(100 * __import__('math').cos(2 * 3.14159265 * k / 20)),
                                          round(100 * __import__('math').sin(2 * 3.14159265 * k / 20))]
                                         for k in range(20)],
        "dos grupos lejanos": [[0, 0], [1, 1], [0, 2], [100, 0], [101, 1], [100, 2]],
        "uno encima de otro (tangentes)": [[0, 0], [1, 10], [2, 0], [3, 10], [4, 0], [5, 10]],
        "punta muy fina": [[0, 0], [10, 1], [10, -1], [20, 0], [5, 0]],
    }


def comprobar(f, aleatorios=300, verbose=True):
    """Pasa todas las pruebas a la función f y resume los fallos."""
    fallos = 0
    total = 0

    def una(nombre, P):
        nonlocal fallos, total
        total += 1
        try:
            C = f([list(p) for p in P])   # copia: así detectamos si f modifica P
            errores = _diagnostico(P, C)
        except Exception as e:
            C, errores = None, ["EXCEPCIÓN: %r" % (e,)]
        if errores:
            fallos += 1
            if verbose and fallos <= 10:
                print("✗ %s" % nombre)
                print("    entrada :", P)
                print("    salida  :", C)
                print("    esperado:", _referencia(P))
                for e in errores:
                    print("    ->", e)

    for nombre, P in _casos_especiales().items():
        una(nombre, P)

    random.seed(int(2027))   # int(): si no, falla al pegarlo en una celda de Sage
    for k in range(aleatorios):
        n = random.randint(3, 60)
        r = random.choice([5, 20, 1000])        # r pequeño => muchos empates/colineales
        P = [[random.randint(-r, r), random.randint(-r, r)] for _ in range(n)]
        una("aleatorio #%d (n=%d, rango ±%d)" % (k, n, r), P)

    print("-" * 60)
    if fallos == 0:
        print("✓ TODO CORRECTO: %d/%d pruebas superadas" % (total, total))
    else:
        print("✗ %d de %d pruebas fallan (se muestran como mucho 10)" % (fallos, total))
    return fallos == 0


if __name__ == "__main__":
    # Autocomprobación: la referencia debe pasar sus propias pruebas
    comprobar(_referencia)
