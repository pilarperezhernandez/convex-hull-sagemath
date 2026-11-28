# =====================================================================
# CIERRE CONVEXO - ALGORITMOS INCREMENTAL Y DIVIDE Y VENCERÁS
# Proyecto Final 5 - Geometría Computacional (iMAT, curso 2026-2027)
# Autoras: Sofía Sánchez Guillán (incremental),
#          Jimena Zubizarreta Gómez (divide y vencerás),
#          Pilar Pérez Hernández (applet y web)
#
# Funciones que usa la applet:
#   cierreIncremental(P), cierreDyV(P)  -> vértices del cierre en sentido antihorario,
#                                          empezando por el menor punto (x, y)
#   pasosIncremental(P), pasosDyV(P)    -> lista de pasos (formato del documento del grupo)
#   dibujarPaso(P, paso)                -> gráfico de Sage de un paso
# P es una lista de puntos [[x, y], ...]. No necesita load(): todo está aquí.
# =====================================================================


# ---------------------------------------------------------------------
# Funciones auxiliares (prácticas 1 y 2), comunes a los dos algoritmos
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

# =====================================================================
# ALGORITMO INCREMENTAL (Sofía)
#
# Idea: con los puntos ordenados por (x, y), cada punto nuevo q está a la
# derecha de todos los anteriores, así que siempre es vértice del nuevo
# cierre. Solo hay que quitar los vértices que q "tapa", que son los
# vecinos del último punto añadido: se avanza desde ahí (nunca se recorre
# todo el polígono), por eso el coste total es O(n) tras ordenar: O(n log n).
# =====================================================================

# ---------------------------------------------------------------------
# El cierre se guarda como lista doblemente enlazada: sig[v] es el vértice que
# sigue a v en sentido antihorario y ant[v] el que lo precede (v es una tupla).
# Así quitar vértices tapados y enlazar el punto nuevo cuesta O(1) por vértice.
# ---------------------------------------------------------------------
def inicio(P):
    # Construye el triángulo con el que empieza el algoritmo
    # P ordenado, sin repetidos y con al menos 3 puntos
    # Devuelve (T,k); T = triángulo inicial en sentido antihorario, con el último punto añadido (P[k]) al final de la lista
    # Si todos son colineales devuelve (None, None)
    # k es la posición del primer punto que NO está sobre la recta que pasa por P[0] y P[1]
    # Es decir: P[0], P[1], ..., P[k-1] están todos sobre esa recta, y P[k] ya se sale
    k = 2
    while k < len(P) and areaSignada(P[0], P[1], P[k]) == 0:
        k += 1
    if k == len(P):
        return None, None
    a, b, c = P[0], P[k-1], P[k]  # a y b: extremos del tramo alineado
    if areaSignada(a,b,c) > 0:
        return [a,b,c], k
    else:
        return [b,a,c], k # así (b,a,c) es antihorario y c queda el último



def enlazar(T):
    # Convierte el triángulo inicial (una lista) en la estructura de "cadena"
    # Para cada vértice, quién va después y quién va antes
    # Lista de vértices (antihorario) -> diccionarios sig y ant
    sig, ant = {}, {}
    for i in range(len(T)):
        # una lista no puede ser clave de un diccionario. Una tupla sí
        sig[tuple(T[i])] = tuple(T[(i+1)%len(T)])
        ant[tuple(T[i])] = tuple(T[i-1])
    return sig, ant



def recorrerCierre(sig,v):
    # Hace el camino inverso de enlazar: convierte la cadena sig otra vez en una lista de vértices
    # empezando por el que le decimos y dando una vuelta completa en antihorario
    # sig es el diccionario que dice quién va después de cada vértice en antihorario
    # v es el vértice por el que se empieza a recorrer el cierre
    # Vértices del cierre en antihorario, empezando por v
    resultado = [list(v)]
    w = sig[v]
    while w != v:
        resultado.append(list(w))
        w = sig[w]
    return resultado


# ---------------------------------------------------------------------
# Añadir un punto
# ---------------------------------------------------------------------
def anadirPunto(sig, ant, ultimo, q):
    # sig, ant: cierre actual
    # ultimo: último punto añadido (tupla), que es vértice
    # q: tupla del punto nuevo, a la derecha de todos los anteriores (orden (x,y))
    # Modifica sig y ant dejando el nuevo cierre
    # Devuelve [u,w]: los vértices donde tocan las tangentes desde q (u: antes de q en antihorario; w: después de q)
    # Una arista a->b es "visible" desde q si q no queda a su izquierda
    # (area <= 0; con area = 0 también se quita, para que no queden vértices alineados).

    w = ultimo  # hacia delante (hacia arriba) desde el último
    while areaSignada(w, sig[w], q) <= 0:
        w = sig[w]

    u = ultimo # hacia atrás (hacia abajo) desde el último
    while areaSignada(ant[u], u, q) <= 0:
        u = ant[u]
    # los vértices entre u y w (en antihorario) quedan dentro: se saltan
    sig[u] = q
    ant[q] = u
    sig[q] = w
    ant[w] = q
    return [u,w] # los vértices donde tocan las dos tangentes desde q


# ---------------------------------------------------------------------
# Algoritmo y funciones principales
# ---------------------------------------------------------------------
def incremental(P, pasos=None):
    # Calcula el cierre añadiendo los puntos de uno en uno
    # P son los puntos de la nube que llegan ya ordenados por (x,y) y sin repetidos (lo hace cierreIncremental)
    # Así cada punto nuevo queda a la derecha de todos los anteriores y siempre es vértice
    # pasos (opcional) es una lista vacía donde se va apuntando cada paso para dibujarlo
    # Si vale None, solo se calcula el cierre
    # Devuelve los vértices del cierre en antihorario empezando por el último punto añadido

    # CASO 1: con 0, 1 o 2 puntos no hay triángulo: el cierre son los propios puntos
    if len(P) <= 2:
        if pasos is not None:
            pasos.append({
                "cierres": [],
                "nuevo": None,
                "segmentos": [],
                "resultado": [list(p) for p in P],
                "texto": "Solo hay " + str(len(P)) + " punto(s) distinto(s): ese es el cierre"
            })
        return [list(p) for p in P]

    # CASO 2: busca el triángulo inicial (k = posición del tercer vértice en P)
    T, k = inicio(P)

    # CASO 3: todos los puntos alineados
    # El cierre es solo el segmento entre los dos extremos: el menor y el mayor
    if T is None:
        E = [list(P[0]), list(P[-1])]
        if pasos is not None:
            pasos.append({
                "cierres": [],
                "nuevo": None,
                "segmentos": [],
                "resultado": E,
                "texto": "Todos los puntos están alineados: el cierre es el segmento entre los extremos"
            })
        return E

    # CASO GENERAL: prepara el cierre inicial
    # El cierre se guarda como cadena: sig[v] = siguiente vértice, ant[v] = anterior
    sig, ant = enlazar(T)
    ultimo = tuple(T[-1]) # Último punto añadido: siempre es vértice, de aquí se buscan las tangentes
    if pasos is not None:
        pasos.append({
            "cierres": [],
            "nuevo": None,
            "segmentos": [],
            "resultado": recorrerCierre(sig, ultimo),
            "texto": "Empiezo con el triángulo de " + str(P[0]) + ", " + str(P[k-1]) +" y " + str(P[k])
        })

    # Añade el resto de puntos en orden
    # P[0..k] ya están usados (en el triángulo o descartados por estar en mitad de un tramo alineado), así que empiezo en k+1
    for i in range(k+1, len(P)):
        q = tuple(P[i])     # Punto nuevo (es una tupla para poder usarlo como clave de sig y ant)
        if pasos is not None:
            antes = recorrerCierre(sig, ultimo)
        u, w = anadirPunto(sig, ant, ultimo, q) # Busca tangentes, quita vértices tapados y enlaza q
        ultimo = q
        if pasos is not None:
            R = recorrerCierre(sig, ultimo) # Cierre después de añadir q
            pasos.append({
                "cierres": [antes], # Cierre anterior
                "nuevo": list(q), # Punto que se añade
                "segmentos": [[list(u), list(q)], [list(q), list(w)]], # Las dos tangentes
                "resultado": R,
                "texto": "Añado " + str(list(q)) + "; tangentes en " + str(list(u)) + " y " + str(list(w))
                + "; el cierre tiene ahora " + str(len(R)) + " vértices"
            })
    # Al terminar la cadena, sig contiene el cierre final: la recorro para convertirla en una lista de vértices en antihorario
    return recorrerCierre(sig, ultimo)



def cierreIncremental(P):
    # Cierre convexo de P por el algoritmo incremental, empezando por el menor punto (x,y)
    P = quitarDuplicados(P)

    if len(P) == 0:
        return [] # Nube vacía: no hay cierre

    P = ordenXY(P)
    E = incremental(P) # Calcula el cierre con P ya ordenado y sin repetidos
    i = masIzquierda(E) # E sale empezando por el último punto añadido

    return E[i:] + E[:i] # Pide empezar por el menor (x,y), así que giro la lista


def pasosIncremental(P):
    # Lista de pasos del algoritmo para dibujarlos en la applet
    # Hace lo mismo que cierreIncremental, pero apuntando cada paso
    P = quitarDuplicados(P)
    if len(P) == 0:
        return []
    P = ordenXY(P)
    pasos = []
    E = incremental(P, pasos) # Incremental va rellenando 'pasos'
    # El último paso debe ser igual que la salida de cierreIncremental, es decir, empezando por el menor punto: giro su resultado igual que allí.
    i = masIzquierda(E)
    pasos[-1]["resultado"] = E[i:] + E[:i]
    return pasos


# =====================================================================
# ALGORITMO DIVIDE Y VENCERÁS (Zubi)
# =====================================================================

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
    # Dibuja un paso: nube en gris, cierre anterior en azul, punto nuevo en naranja,
    # tangentes en rojo y cierre resultante en verde
    G = point2d(P, color="gray", size = 20) # La nube completa

    for E in paso["cierres"]: # Cierre(s) de partida
        G += line(E + [E[0]], color="blue", thickness=1.5)
        G += point2d(E, color="blue", size=35)

    for s in paso["segmentos"]: # Tangentes
        G += line(s, color="red", thickness=2.5)

    R = paso["resultado"] # Resultado del paso
    if len(R) >= 3:
        G += polygon2d(R, color="green", alpha=0.15)
    G += line(R + [R[0]], color="green", thickness=1, linestyle="--")
    G += point2d(R, color="green", size= 35)
    if paso["nuevo"] is not None: # Punto que se añade
        G += point2d([paso["nuevo"]], color="orange", size=80)
    return G

# =====================================================================
# APPLET INTERACTIVA (Pilar)
#
# El idioma es "es" o "en": la web cambia la línea de abajo según el idioma elegido.
# =====================================================================

IDIOMA = "es"

TEXTOS = {
    "es": {
        "nube": "Nube de puntos",
        "tipos": ["Aleatoria", "En círculo", "En rejilla", "A mano"],
        "n": "Número de puntos",
        "semilla": "Semilla (cambia la nube)",
        "puntos": "Puntos a mano",
        "algoritmo": "Algoritmo",
        "algoritmos": ["Incremental", "Divide y vencerás", "Comparar los dos"],
        "ver": "Qué ver",
        "modos": ["Resultado final", "Paso a paso"],
        "paso": "Paso",
        "error": "No entiendo los puntos. Escríbelos así: [[0, 0], [4, 1], [2, 5]]",
        "vacia": "La nube está vacía: no hay cierre que calcular.",
        "muchos": "Demasiados puntos a mano (máximo 200).",
        "resumen": "%d puntos distintos, %d vértices en el cierre",
        "vertices": "Vértices (antihorario, desde el menor): ",
        "pasoDe": "Paso %d de %d",
        "tiempo": "%s: %d pasos, %.4f s",
        "iguales": "Los dos algoritmos dan el mismo cierre.",
        "distintos": "¡Los dos algoritmos NO dan el mismo cierre!",
        "leyenda": [("gray", "nube"), ("blue", "cierre de partida"), ("orange", "punto nuevo"),
                    ("red", "tangentes"), ("green", "cierre resultante")],
    },
    "en": {
        "nube": "Point cloud",
        "tipos": ["Random", "On a circle", "On a grid", "By hand"],
        "n": "Number of points",
        "semilla": "Seed (changes the cloud)",
        "puntos": "Points by hand",
        "algoritmo": "Algorithm",
        "algoritmos": ["Incremental", "Divide and conquer", "Compare both"],
        "ver": "What to show",
        "modos": ["Final result", "Step by step"],
        "paso": "Step",
        "error": "I cannot read the points. Write them like this: [[0, 0], [4, 1], [2, 5]]",
        "vacia": "The cloud is empty: there is no hull to compute.",
        "muchos": "Too many points by hand (200 at most).",
        "resumen": "%d distinct points, %d vertices on the hull",
        "vertices": "Vertices (counterclockwise, from the smallest): ",
        "pasoDe": "Step %d of %d",
        "tiempo": "%s: %d steps, %.4f s",
        "iguales": "Both algorithms give the same hull.",
        "distintos": "The two algorithms do NOT give the same hull!",
        "leyenda": [("gray", "cloud"), ("blue", "starting hull"), ("orange", "new point"),
                    ("red", "tangents"), ("green", "resulting hull")],
    },
}
T = TEXTOS[IDIOMA]


def generarNube(tipo, n, semilla):
    # Nube de n puntos con coordenadas enteras; con la misma semilla sale siempre la misma
    set_random_seed(semilla)
    if tipo == 0:      # aleatoria
        return [[randint(-20, 20), randint(-20, 20)] for i in range(n)]
    elif tipo == 1:    # sobre una circunferencia: casi todos los puntos son vértices
        return [[round(20*cos(2*pi*i/n + semilla)), round(20*sin(2*pi*i/n + semilla))] for i in range(n)]
    else:              # rejilla pequeña: salen muchos alineados y repetidos
        return [[randint(0, 5), randint(0, 5)] for i in range(n)]


def leerPuntos(texto):
    # Convierte lo escrito a mano en una lista [[x, y], ...] con coordenadas racionales exactas
    if isinstance(texto, str):
        texto = sage_eval(texto)
    return [[QQ(p[0]), QQ(p[1])] for p in texto]


def textoPaso(paso, alg):
    # Frase que explica un paso. En español es la que escriben los algoritmos;
    # en inglés se construye con los datos del paso
    if IDIOMA == "es":
        return paso["texto"]
    R = paso["resultado"]
    s = paso["segmentos"]
    if paso["nuevo"] is not None:
        return ("Add " + str(paso["nuevo"]) + "; tangents at " + str(s[0][0]) + " and " + str(s[1][1])
                + "; the hull now has " + str(len(R)) + " vertices")
    if len(paso["cierres"]) == 2:
        return ("Merge " + str(len(paso["cierres"][0])) + " + " + str(len(paso["cierres"][1]))
                + " vertices: lower bridge " + str(s[0][0]) + "-" + str(s[0][1])
                + ", upper bridge " + str(s[1][0]) + "-" + str(s[1][1]))
    if alg == 1:
        return "Base case: hull of a group of at most 3 points"
    if len(R) == 3:
        return "Start with the triangle " + str(R[0]) + ", " + str(R[1]) + ", " + str(R[2])
    return "No triangle to start with: the hull is " + str(R)


def dibujarCierre(P, E):
    # Resultado final: nube en gris y cierre en verde
    G = point2d(P, color="gray", size=20)
    if len(E) >= 3:
        G += polygon2d(E, color="green", alpha=0.15)
    G += line(E + [E[0]], color="green", thickness=2)
    G += point2d(E, color="green", size=40)
    return G


def marco(G, P, titulo):
    # Mismas opciones para todos los dibujos: sin ejes (tapan los puntos), con marco y sin deformar.
    # Las opciones se pasan repitiendo un punto de la nube, así valen también para graphics_array
    return G + point2d(P[:1], color="gray", size=20, axes=False, frame=True, aspect_ratio=1, title=titulo)


def leyenda():
    trozos = []
    for color, nombre in T["leyenda"]:
        trozos.append('<span style="color:%s">&#9632;</span> %s' % (color, nombre))
    return "&nbsp;&nbsp; ".join(trozos)


@interact
def applet(tipo=selector(T["tipos"], label=T["nube"], default=T["tipos"][0], buttons=True),
           n=slider(3, 60, 1, default=15, label=T["n"]),
           semilla=slider(1, 50, 1, default=1, label=T["semilla"]),
           puntos=input_box("[[0, 0], [6, 1], [3, 2], [8, 5], [2, 7], [5, 4], [1, 3]]", label=T["puntos"], type=str, width=60),
           algoritmo=selector(T["algoritmos"], label=T["algoritmo"], default=T["algoritmos"][0], buttons=True),
           ver=selector(T["modos"], label=T["ver"], default=T["modos"][0], buttons=True),
           paso=slider(1, 60, 1, default=1, label=T["paso"])):
    tipo = T["tipos"].index(tipo)
    alg = T["algoritmos"].index(algoritmo)
    pasoAPaso = (T["modos"].index(ver) == 1)

    # 1. La nube
    if tipo == 3:
        try:
            P = leerPuntos(puntos)
        except Exception:
            print(T["error"])
            return
        if len(P) > 200:
            print(T["muchos"])
            return
    else:
        P = generarNube(tipo, n, semilla)
    if len(P) == 0:
        print(T["vacia"])
        return
    D = quitarDuplicados(P)

    # 2. Los algoritmos que hacen falta: (nombre, función del cierre, función de los pasos)
    todos = [(T["algoritmos"][0], cierreIncremental, pasosIncremental, 0),
             (T["algoritmos"][1], cierreDyV, pasosDyV, 1)]
    if alg == 2:
        elegidos = todos
    else:
        elegidos = [todos[alg]]

    dibujos = []
    lineas = []
    cierres = []
    for nombre, cierre, pasos, a in elegidos:
        t = walltime()
        E = cierre(P)
        t = walltime(t)
        S = pasos(P)
        cierres.append(E)
        if pasoAPaso:
            k = min(paso, len(S))
            dibujos.append(marco(dibujarPaso(D, S[k-1]), D, nombre))
            lineas.append("<b>" + nombre + ". " + T["pasoDe"] % (k, len(S)) + ":</b> " + textoPaso(S[k-1], a))
        else:
            dibujos.append(marco(dibujarCierre(D, E), D, nombre))
            lineas.append(T["tiempo"] % (nombre, len(S), t))

    # 3. Lo que se enseña
    if len(dibujos) == 1:
        dibujos[0].show(figsize=5.5)
    else:
        graphics_array(dibujos).show(figsize=[9, 4.6])
    for l in lineas:
        pretty_print(html(l))
    if pasoAPaso:
        pretty_print(html(leyenda()))
    pretty_print(html(T["resumen"] % (len(D), len(cierres[0]))))
    if not pasoAPaso:
        pretty_print(html(T["vertices"] + str(cierres[0])))
    if alg == 2:
        if cierres[0] == cierres[1]:
            pretty_print(html(T["iguales"]))
        else:
            pretty_print(html("<b>" + T["distintos"] + "</b>"))
