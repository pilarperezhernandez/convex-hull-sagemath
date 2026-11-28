# =====================================================================
# CIERRE CONVEXO - ALGORITMO DIVIDE Y VENCERÁS
# Proyecto Final 5 - Geometría Computacional (iMAT, curso 2026-2027)
# Autora: Jimena Zubizarreta Gómez
#
# Funciones que usa la applet:
#   cierreDyV(P)          -> vértices del cierre en sentido antihorario,
#                            empezando por el menor punto (x, y)
#   pasosDyV(P)           -> lista de pasos (formato del documento del grupo)
#   dibujarPaso(P, paso)  -> gráfico de Sage de un paso
# P es una lista de puntos [[x, y], ...]. No necesita load(): todo está aquí.
# =====================================================================


# ---------------------------------------------------------------------
# Funciones auxiliares (prácticas 1 y 2)
# ---------------------------------------------------------------------

def areaSignada(a, b, c):
    # Área signada del triángulo abc (>0: c a la izquierda de a->b, <0: a la derecha, 0: alineados)
    return ((b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0]))/2

def ordenXY(P):
    # Ordena los puntos por x y, si empatan, por y
    return sorted(P, key= lambda x: [x[0], x[1]])

def quitarDuplicados(P):
    # Devuelve P sin puntos repetidos
    P2 = []
    for p in P:
        P2.append(tuple(p))
    P2 = set(P2)
    resultado = []
    for p2 in P2:
        resultado.append(list(p2))
    return resultado
       
def enSegmento(p, s):
    # Devuelve True si p está sobre el segmento s
    if areaSignada(s[0], s[1], p) == 0:
        x_min = min(s[0][0], s[1][0])
        x_max = max(s[0][0], s[1][0])
        y_min = min(s[0][1], s[1][1])
        y_max = max(s[0][1], s[1][1])
        if x_min <= p[0] <= x_max and y_min <= p[1] <= y_max:
            return True
        else:
            return False
    else:
        return False

def masDerecha(P):
    # Índice del punto con mayor (x, y)
    return max(range(len(P)), key = lambda i: P[i])

def masIzquierda(P):
    # Índice del punto con menor (x, y)
    return min(range(len(P)), key = lambda i: P[i])

# ---------------------------------------------------------------------
# Caso base
# ---------------------------------------------------------------------

def casoBase(P):
    # Cierre de 1, 2 o 3 puntos en sentido antihorario (si son colineales, solo los extremos)
    if len(P) == 1 or len(P) == 2:
        return P
    s = areaSignada(P[0], P[1], P[2])
    if s > 0:
        return P
    elif s == 0:
        # puntos colineales -> devolvemos solo los dos extremos
        ordenado = ordenXY(P)
        return [ordenado[0], ordenado[-1]]
    else:
        return P[::-1]

# ---------------------------------------------------------------------
# Tangentes y mezcla
# ---------------------------------------------------------------------

def menorTangente(Ei, Ed):
    # Índices [a, b] de la tangente inferior entre Ei y Ed
    a = masDerecha(Ei)
    b = masIzquierda(Ed)
    a_ant = None
    b_ant = None
    while a != a_ant or b != b_ant:
        a_ant = a
        b_ant = b
        # a baja por Ei mientras su vecino quede por debajo de la recta,
        # o esté alineado y más afuera (a está entre el vecino y Ed[b])
        while (areaSignada(Ei[a], Ed[b], Ei[a-1]) < 0 or
               enSegmento(Ei[a], [Ei[a-1], Ed[b]])):
            a = (a-1) % len(Ei)
        # b sube por Ed con el mismo criterio
        while (areaSignada(Ei[a], Ed[b], Ed[(b+1) % len(Ed)]) < 0 or
               enSegmento(Ed[b], [Ed[(b+1) % len(Ed)], Ei[a]])):
            b = (b+1) % len(Ed)
    return [a, b]


def mayorTangente(Ei, Ed):
    # Índices [c, d] de la tangente superior entre Ei y Ed
    a = masDerecha(Ei)
    b = masIzquierda(Ed)
    a_ant = None
    b_ant = None
    while a != a_ant or b != b_ant:
        a_ant = a
        b_ant = b
        # a sube por Ei mientras su vecino quede por encima de la recta,
        # o esté alineado y más afuera
        while (areaSignada(Ei[a], Ed[b], Ei[(a+1) % len(Ei)]) > 0 or
               enSegmento(Ei[a], [Ei[(a+1) % len(Ei)], Ed[b]])):
            a = (a+1) % len(Ei)
        # b baja por Ed con el mismo criterio
        while (areaSignada(Ei[a], Ed[b], Ed[b-1]) > 0 or
               enSegmento(Ed[b], [Ed[b-1], Ei[a]])):
            b = (b-1) % len(Ed)
    return [a, b]


def recorrer(E, i , j):
    # Puntos de E desde el índice i hasta el j, avanzando y dando la vuelta si hace falta
    resultado = [E[i]]
    k = i
    while k != j:
        k = (k+1)%len(E)
        resultado.append(E[k])
    return resultado


def mezclar(Ei, Ed, pasos=None):
    # Une Ei y Ed por sus dos tangentes; si se pasa 'pasos', apunta el paso
    [a, b] = menorTangente(Ei, Ed)
    [c, d] = mayorTangente(Ei, Ed)
    poli1 = recorrer(Ed, b, d)
    poli2 = recorrer(Ei, c, a)
    E = poli2 + poli1
    if pasos is not None:
        pasos.append({
            "cierres": [Ei, Ed],
            "nuevo": None,
            "segmentos": [[Ei[a], Ed[b]], [Ei[c], Ed[d]]],
            "resultado": E,
            "texto": "Mezclo " + str(len(Ei)) + " + " + str(len(Ed)) + " vértices: puente inferior "
                     + str(Ei[a]) + "-" + str(Ed[b]) + ", puente superior "
                     + str(Ei[c]) + "-" + str(Ed[d])
        })
    return E

# ---------------------------------------------------------------------
# Algoritmo recursivo y funciones principales
# ---------------------------------------------------------------------

def dyv(P, pasos=None):
    # Divide y vencerás recursivo (P ordenado y sin repetidos); si se pasa 'pasos', los apunta
    if len(P) <= 3:
        E = casoBase(P)
        if pasos is not None:
            pasos.append({
                "cierres": [],
                "nuevo": None,
                "segmentos": [],
                "resultado": E,
                "texto": "Caso base con " + str(len(P)) + " puntos"
            })
        return E
    m = len(P)//2
    P1, P2 = P[:m], P[m:]
    EI = dyv(P1, pasos)
    ED = dyv(P2, pasos)
    return mezclar(EI, ED, pasos)
   
def cierreDyV(P):
    # Cierre convexo de P por divide y vencerás, empezando por el menor punto (x, y)
    P = quitarDuplicados(P)
    if len(P) == 0:
        return []
    P = ordenXY(P)
    E = dyv(P)
    i = masIzquierda(E)
    return E[i:] + E[:i]


def pasosDyV(P):
    # Lista de pasos del algoritmo para dibujarlos en la applet
    P = quitarDuplicados(P)
    if len(P) == 0:
        return []
    P = ordenXY(P)
    pasos = []
    E = dyv(P, pasos)
    # el último paso, colocado como el resultado de cierreDyV (empieza por el menor punto)
    i = masIzquierda(E)
    pasos[-1]["resultado"] = E[i:] + E[:i]
    return pasos

# ---------------------------------------------------------------------
# Dibujo de un paso (para la applet)
# ---------------------------------------------------------------------

def dibujarPaso(P, paso):
    # Dibuja un paso: nube en gris, envolventes a mezclar en azul,
    # puentes en rojo y resultado del paso en verde
    G = point2d(P, color='gray', size=20)                     # la nube completa
    for E in paso["cierres"]:                                  # envolventes a mezclar
        G += line(E + [E[0]], color='blue', thickness=1.5)
        G += point2d(E, color='blue', size=35)
    for s in paso["segmentos"]:                                # puentes
        G += line(s, color='red', thickness=2.5)
    R = paso["resultado"]                                      # resultado del paso
    if len(R) >= 3:
        G += polygon2d(R, color='green', alpha=0.15)
    G += line(R + [R[0]], color='green', thickness=1, linestyle='--')
    G += point2d(R, color='green', size=35)
    return G
