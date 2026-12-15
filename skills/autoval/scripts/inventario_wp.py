#!/usr/bin/env python3
"""Inventario mecánico de un plugin de WordPress: superficie expuesta y datos.

Busca en el código (sin ejecutarlo) los puntos de entrada y los almacenes de
datos, y rellena lo que se puede deducir leyendo: permiso, nonce, saneado,
método, si se borra al desinstalar. Lo que exige criterio queda como
«revisar» o «(completar)» para que lo rellene quien analiza. No sustituye la
lectura: es la lista de comprobación de que no se ha olvidado ningún punto.

Uso:
    python inventario_wp.py <carpeta-del-plugin>          # Markdown
    python inventario_wp.py <carpeta-del-plugin> --json   # JSON

Limitaciones conocidas: no sigue `include` dinámicos ni ganchos con nombre
calculado en tiempo de ejecución más allá de constantes simples; sigue las
llamadas a funciones propias solo dos niveles. Lo que no resuelve lo marca.
"""

import argparse
import json
import re
import sys
from pathlib import Path

# Ganchos cuyo manejador se inventaría si lee la petición. Los tres primeros
# son los de la especificación; el resto, los habituales para procesar
# formularios fuera de admin-post.
GANCHOS_PETICION = (
    "template_redirect", "init", "parse_request",
    "admin_init", "wp_loaded", "login_init", "wp",
)
LECTURA_PETICION = re.compile(
    r"\$_(GET|POST|REQUEST|COOKIE|SERVER|FILES)\b|php://input|get_query_var\s*\("
)
PERMISO = re.compile(r"\bcurrent_user_can\s*\(")
SESION = re.compile(r"\b(is_user_logged_in|auth_redirect|wp_get_current_user|get_current_user_id)\s*\(")
NONCE = re.compile(r"\b(check_admin_referer|check_ajax_referer|wp_verify_nonce)\s*\(")
SANEADO = re.compile(
    r"\b(sanitize_\w+|absint|intval|floatval|wp_unslash|esc_url_raw|filter_input|"
    r"filter_var|rest_sanitize_\w+|wp_kses\w*|in_array|preg_match|is_email|"
    r"wp_validate_\w+)\s*\("
)
METODOS_REST = {
    "READABLE": "GET", "CREATABLE": "POST", "EDITABLE": "POST, PUT, PATCH",
    "DELETABLE": "DELETE", "ALLMETHODS": "GET, POST, PUT, PATCH, DELETE",
}
ESCRITURA_ARCHIVO = re.compile(
    r"\b(file_put_contents|fopen|fwrite|mkdir|wp_mkdir_p|copy|rename|"
    r"move_uploaded_file|unlink|tempnam|WP_Filesystem|wp_upload_dir)\s*\("
)
REMOTAS = re.compile(
    r"\b(wp_(?:safe_)?remote_(?:get|post|head|request)|curl_exec|fsockopen|download_url)\s*\("
    r"|\bfile_get_contents\s*\(\s*['\"]https?:"
)
PELIGROSAS = re.compile(r"\b(eval|assert|create_function|unserialize|extract|"
                        r"exec|shell_exec|system|passthru|proc_open|popen)\s*\(")


# --- Lectura del PHP -------------------------------------------------------

def enmascarar(src):
    """Sustituye los comentarios por espacios (conserva saltos de línea y
    cadenas), para buscar en el código sin falsos positivos de comentarios y
    sin perder los números de línea."""
    out, i, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if c in "'\"":
            j = i + 1
            while j < n and src[j] != c:
                j += 2 if src[j] == "\\" else 1
            out.append(src[i:j + 1])
            i = j + 1
        elif src.startswith("<<<", i):
            m = re.match(r"<<<[ \t]*(['\"]?)(\w+)\1\r?\n", src[i:])
            if not m:
                out.append(c)
                i += 1
                continue
            fin = re.compile(r"^[ \t]*" + m.group(2) + r"\b", re.M)
            f = fin.search(src, i + m.end())
            j = f.end() if f else n
            out.append(src[i:j])
            i = j
        elif src.startswith("//", i) or (c == "#" and not src.startswith("#[", i)):
            j = src.find("\n", i)
            j = n if j == -1 else j
            cierre = src.find("?>", i, j)
            j = cierre if cierre != -1 else j
            out.append(" " * (j - i))
            i = j
        elif src.startswith("/*", i):
            j = src.find("*/", i + 2)
            j = n if j == -1 else j + 2
            out.append(re.sub(r"[^\n]", " ", src[i:j]))
            i = j
        else:
            out.append(c)
            i += 1
    return "".join(out)


def saltar_cadena(t, i):
    c = t[i]
    j = i + 1
    while j < len(t) and t[j] != c:
        j += 2 if t[j] == "\\" else 1
    return j + 1


def cierre(t, i):
    """Índice del cierre que empareja con t[i] ( ( [ o { ), saltando cadenas."""
    pares = {"(": ")", "[": "]", "{": "}"}
    pila, j = [], i
    while j < len(t):
        c = t[j]
        if c in "'\"":
            j = saltar_cadena(t, j)
            continue
        if c in pares:
            pila.append(pares[c])
        elif pila and c == pila[-1]:
            pila.pop()
            if not pila:
                return j
        j += 1
    return len(t) - 1


def partir_args(s):
    """Parte una lista de argumentos por las comas de primer nivel."""
    args, nivel, actual, j = [], 0, [], 0
    while j < len(s):
        c = s[j]
        if c in "'\"":
            k = saltar_cadena(s, j)
            actual.append(s[j:k])
            j = k
            continue
        if c in "([{":
            nivel += 1
        elif c in ")]}":
            nivel -= 1
            if nivel < 0:
                break  # cierre del contenedor: fin de la lista
        if c == "," and nivel == 0:
            args.append("".join(actual).strip())
            actual = []
        else:
            actual.append(c)
        j += 1
    if "".join(actual).strip():
        args.append("".join(actual).strip())
    return args


class Plugin:
    def __init__(self, raiz):
        self.raiz = Path(raiz)
        self.php = {}
        for p in sorted(self.raiz.rglob("*.php")):
            if p.is_file() and not p.is_symlink():
                rel = p.relative_to(self.raiz).as_posix()
                src = p.read_text(encoding="utf-8", errors="replace")
                self.php[rel] = (src, enmascarar(src))
        self.constantes, self.carpeta_propia = self._constantes()
        self.funciones = self._funciones()

    def _constantes(self):
        valores, propias = {}, set()
        for _, (_, t) in self.php.items():
            for m in re.finditer(r"define\s*\(\s*['\"](\w+)['\"]\s*,\s*([^;]+?)\)\s*;", t):
                nombre, expr = m.groups()
                lit = re.fullmatch(r"\s*['\"]([^'\"]*)['\"]\s*", expr)
                if lit:
                    valores.setdefault(nombre, lit.group(1))
                if re.search(r"__DIR__|__FILE__|plugin_dir_path|dirname\s*\(", expr):
                    propias.add(nombre)
            for m in re.finditer(r"\bconst\s+(\w+)\s*=\s*['\"]([^'\"]*)['\"]", t):
                valores.setdefault(m.group(1), m.group(2))
        return valores, propias

    def _funciones(self):
        """nombre → [(archivo, línea, cuerpo)] de funciones y métodos."""
        f = {}
        for rel, (_, t) in self.php.items():
            for m in re.finditer(r"\bfunction\s+&?\s*(\w+)\s*\(", t):
                a = cierre(t, m.end() - 1)
                llave = t.find("{", a)
                punto_coma = t.find(";", a)
                if llave == -1 or (punto_coma != -1 and punto_coma < llave):
                    continue  # método abstracto o de interfaz
                fin = cierre(t, llave)
                f.setdefault(m.group(1), []).append(
                    (rel, t.count("\n", 0, m.start()) + 1, t[llave:fin + 1])
                )
        return f

    def valor(self, expr):
        """Evalúa nombres simples: literales, constantes y concatenaciones."""
        partes = []
        for trozo in re.split(r"\s*\.\s*(?=(?:[^'\"]*['\"][^'\"]*['\"])*[^'\"]*$)", expr.strip()):
            lit = re.fullmatch(r"['\"]([^'\"]*)['\"]", trozo)
            const = re.fullmatch(r"(?:(?:self|static|\w+)::)?(\w+)", trozo)
            if lit:
                partes.append(lit.group(1))
            elif re.fullmatch(r"\$wpdb->(base_)?prefix", trozo):
                partes.append("{prefijo}")
            elif const and const.group(1) in self.constantes:
                partes.append(self.constantes[const.group(1)])
            else:
                return expr.strip()
        texto = "".join(partes)
        return texto.replace("{$wpdb->prefix}", "{prefijo}")

    def llamadas(self, nombre_funcion):
        """[(archivo, línea, args)] de cada llamada a nombre_funcion."""
        res = []
        patron = re.compile(r"(?<![\w>:$])" + nombre_funcion + r"\s*\(")
        for rel, (_, t) in self.php.items():
            for m in patron.finditer(t):
                fin = cierre(t, m.end() - 1)
                res.append((rel, t.count("\n", 0, m.start()) + 1,
                            partir_args(t[m.end():fin]), m.start()))
        return res

    def expandir(self, expr, rel, posicion):
        """Si expr concatena la variable de un foreach sobre una lista literal
        (p. ej. 'admin_post_x_' . $accion), devuelve un valor por elemento."""
        m = re.search(r"\.\s*\$(\w+)|\$(\w+)\s*\.", expr)
        if not m:
            return [expr]
        var = m.group(1) or m.group(2)
        t = self.php[rel][1]
        bucles = list(re.finditer(r"foreach\s*\(\s*(array\s*\(|\[)", t[:posicion]))
        for b in reversed(bucles):
            fin = cierre(t, b.end() - 1)
            resto = re.match(r"\s*as\s+(?:\$\w+\s*=>\s*)?\$(\w+)", t[fin + 1:])
            if resto and resto.group(1) == var:
                valores = re.findall(r"['\"]([^'\"]*)['\"]", t[b.end():fin])
                return [expr.replace(f"${var}", f"'{v}'") for v in valores]
        return [expr]

    def cuerpo_de(self, callback, archivo):
        """Cuerpo del callback: cierre en línea, función o método por nombre."""
        cb = callback.strip()
        if re.match(r"(static\s+)?(function|fn)\b", cb):
            return cb, f"anónima ({archivo})"
        nombres = re.findall(r"['\"](\w+)['\"]\s*[\])]?\s*$", cb) or \
            re.findall(r"::(\w+)['\"]?\s*$", cb) or re.findall(r"^['\"](\w+)['\"]$", cb)
        if not nombres:
            return "", f"sin resolver: {cb}"
        defs = self.funciones.get(nombres[-1], [])
        defs = sorted(defs, key=lambda d: d[0] != archivo)
        if not defs:
            return "", f"{nombres[-1]} (no definida en el plugin)"
        rel, linea, cuerpo = defs[0]
        return cuerpo, f"{nombres[-1]} ({rel}:{linea})"

    def analizar(self, cuerpo, profundidad=2, vistos=None):
        """Permiso, sesión, nonce, saneado y lectura en el cuerpo y en las
        funciones propias a las que llama (hasta `profundidad` niveles)."""
        vistos = vistos or set()
        r = {
            "permiso": [self.valor(cuerpo[m.end():cierre(cuerpo, m.end() - 1)])
                        for m in PERMISO.finditer(cuerpo)],
            "sesion": sorted(set(SESION.findall(cuerpo))),
            "nonce": sorted(set(NONCE.findall(cuerpo))),
            "saneado": sorted(set(SANEADO.findall(cuerpo))),
            "lee": sorted(set(m.group(0).rstrip("( ") for m in LECTURA_PETICION.finditer(cuerpo))),
        }
        if profundidad:
            for llamada in set(re.findall(r"(?:->|::|\b)(\w+)\s*\(", cuerpo)):
                if llamada in vistos or llamada not in self.funciones:
                    continue
                vistos.add(llamada)
                sub = self.analizar(self.funciones[llamada][0][2], profundidad - 1, vistos)
                for k in r:
                    r[k] += [f"{x} (vía {llamada})" for x in sub[k] if x not in r[k]]
        return r


# --- Superficie expuesta ---------------------------------------------------

def fila(tipo, ident, metodo, sin_sesion, analisis, lugar, nota=""):
    permiso = "; ".join(analisis["permiso"]) or "—"
    nonce = "; ".join(analisis["nonce"]) or "—"
    saneado = "; ".join(dict.fromkeys(re.sub(r" \(vía .*", "", x) for x in analisis["saneado"])) or "—"
    return {
        "tipo": tipo, "identificador": ident, "metodo": metodo,
        "sin_sesion": sin_sesion, "permiso": permiso, "nonce": nonce,
        "saneado": saneado, "lugar": lugar, "nota": nota,
    }


def vacio():
    return {"permiso": [], "sesion": [], "nonce": [], "saneado": [], "lee": []}


def registrar_gancho(pl, filas, rel, linea, gancho, callback):
    cuerpo, donde = pl.cuerpo_de(callback, rel)
    an = pl.analizar(cuerpo)
    if re.match(r"(admin_post|wp_ajax)_", gancho):
        nopriv = "_nopriv_" in gancho
        tipo = "admin-post" if gancho.startswith("admin_post") else "AJAX"
        metodo = "POST" if tipo == "AJAX" else "GET/POST"
        sin = "SÍ — nopriv" if nopriv else "no (núcleo exige sesión)"
        filas.append(fila(tipo, gancho, metodo, sin, an, f"{rel}:{linea}", donde))
    elif gancho in GANCHOS_PETICION and an["lee"]:
        sin = "no" if an["sesion"] or an["permiso"] else "revisar"
        nota = f"{donde}; lee {', '.join(an['lee'])}"
        filas.append(fila(f"gancho {gancho}", donde.split(" ")[0], "petición",
                          sin, an, f"{rel}:{linea}", nota))


def superficie(pl):
    filas = []

    for rel, linea, args, _ in pl.llamadas("register_rest_route"):
        if len(args) < 2:
            continue
        ruta = f"/{pl.valor(args[0]).strip('/')}/{pl.valor(args[1]).lstrip('/')}"
        opciones = args[2] if len(args) > 2 else ""
        interior = opciones.strip()
        interior = re.sub(r"^(array\s*\(|\[)", "", interior)[:-1] if interior else ""
        elementos = partir_args(interior)
        endpoints = elementos if elementos and re.match(r"(array\s*\(|\[)", elementos[0]) else [opciones]
        for ep in endpoints:
            m = re.search(r"['\"]methods['\"]\s*=>\s*([^,\]\)]+)", ep)
            metodo = m.group(1).strip() if m else "GET (por defecto)"
            for k, v in METODOS_REST.items():
                metodo = metodo.replace(f"WP_REST_Server::{k}", v)
            metodo = metodo.strip("'\"")
            pc = re.search(r"['\"]permission_callback['\"]\s*=>\s*", ep)
            an, sin = vacio(), "revisar"
            if not pc:
                sin = "SÍ — sin permission_callback"
            else:
                expr = partir_args(ep[pc.end():])[0]
                if "__return_true" in expr:
                    sin = "SÍ — __return_true"
                else:
                    cuerpo, _ = pl.cuerpo_de(expr, rel)
                    an = pl.analizar(cuerpo or expr)
                    if an["permiso"] or an["sesion"]:
                        sin = "no"
            cb = re.search(r"['\"]callback['\"]\s*=>\s*", ep)
            if cb:
                cuerpo, _ = pl.cuerpo_de(partir_args(ep[cb.end():])[0], rel)
                an["saneado"] += pl.analizar(cuerpo)["saneado"]
            if re.search(r"sanitize_callback|validate_callback", ep):
                an["saneado"].insert(0, "args (sanitize/validate_callback)")
            an["nonce"] = an["nonce"] or ["X-WP-Nonce (núcleo, con cookie)"]
            filas.append(fila("REST", ruta, metodo, sin, an, f"{rel}:{linea}"))

    for funcion in ("add_action", "add_filter"):
        for rel, linea, args, pos in pl.llamadas(funcion):
            if len(args) < 2:
                continue
            ganchos = pl.expandir(args[0], rel, pos)
            callbacks = pl.expandir(args[1], rel, pos)
            if len(callbacks) != len(ganchos):
                callbacks = [args[1]] * len(ganchos)
            for gancho, callback in zip(ganchos, callbacks):
                registrar_gancho(pl, filas, rel, linea, pl.valor(gancho),
                                 re.sub(r"'\s*\.\s*'", "", callback))

    for rel, linea, args, _ in pl.llamadas("WP_CLI::add_command"):
        clase = pl.valor(args[1]) if len(args) > 1 else ""
        t = next((x[1] for x in pl.php.values()
                  if re.search(r"class\s+" + re.escape(clase) + r"\b", x[1])), "")
        for sub in re.findall(r"public\s+function\s+(?!__)(\w+)", t) or [""]:
            filas.append(fila("WP-CLI", f"wp {pl.valor(args[0])} {sub}".strip(), "shell",
                              "n/a (exige shell)", vacio(), f"{rel}:{linea}", clase))

    for rel, linea, args, _ in pl.llamadas("add_shortcode"):
        cuerpo, donde = pl.cuerpo_de(args[1] if len(args) > 1 else "", rel)
        filas.append(fila("shortcode", pl.valor(args[0]), "—", "revisar",
                          pl.analizar(cuerpo), f"{rel}:{linea}", donde))

    posicion_permiso = {"add_menu_page": 2, "add_submenu_page": 3, "add_options_page": 2,
                        "add_management_page": 2, "add_users_page": 2, "add_dashboard_page": 2}
    for funcion, pos in posicion_permiso.items():
        for rel, linea, args, _ in pl.llamadas(funcion):
            if len(args) <= pos + 1:
                continue
            cb = args[pos + 2] if len(args) > pos + 2 else ""
            cuerpo, donde = pl.cuerpo_de(cb, rel) if cb else ("", "—")
            an = pl.analizar(cuerpo)
            an["permiso"].insert(0, f"{pl.valor(args[pos])} (menú)")
            filas.append(fila("página admin", pl.valor(args[pos + 1]), "GET", "no",
                              an, f"{rel}:{linea}", donde))

    for rel, linea, args, _ in pl.llamadas("add_rewrite_rule"):
        ident = f"{pl.valor(args[0])} → {pl.valor(args[1]) if len(args) > 1 else '?'}"
        filas.append(fila("rewrite", ident, "GET", "revisar", vacio(), f"{rel}:{linea}",
                          "lo decide el manejador que atiende la regla"))

    for rel, (_, t) in pl.php.items():
        cabeza = "\n".join(t.splitlines()[:40])
        if re.search(r"defined\s*\(\s*['\"]ABSPATH['\"]\s*\)", cabeza):
            continue
        if re.search(r"defined\s*\(\s*['\"]WP_UNINSTALL_PLUGIN['\"]\s*\)", cabeza):
            nota = "corta con WP_UNINSTALL_PLUGIN, no con ABSPATH"
        else:
            nota = "sin corte en las 40 primeras líneas"
        filas.append(fila("PHP sin ABSPATH", rel, "GET/POST (URL directa)", "SÍ",
                          vacio(), f"{rel}:1", nota))

    for p in sorted(pl.raiz.rglob(".htaccess")):
        rel = p.relative_to(pl.raiz).as_posix()
        reglas = [x.strip() for x in p.read_text(errors="replace").splitlines()
                  if x.strip() and not x.strip().startswith("#")]
        filas.append(fila(".htaccess", rel, "—", "—", vacio(), f"{rel}:1", " / ".join(reglas)))
    return filas


# --- Datos -----------------------------------------------------------------

def datos(pl):
    filas, vistos = [], set()
    desinstalar = pl.php.get("uninstall.php", ("", ""))[1]

    def borra(nombre):
        if not desinstalar:
            return "no hay uninstall.php"
        literal = nombre.replace("{prefijo}", "")
        presente = literal and re.search(r"(?<!\w)" + re.escape(literal) + r"(?!\w)", desinstalar)
        return "sí" if presente else "no (revisar)"

    def anadir(almacen, nombre, lugar, nota=""):
        clave = (almacen, nombre)
        if clave in vistos:
            return
        vistos.add(clave)
        filas.append({"almacen": almacen, "nombre": nombre, "contenido": "(completar)",
                      "datos_personales": "(completar)", "quien_lo_ve": "(completar)",
                      "retencion": "(completar)", "borra_al_desinstalar": borra(nombre),
                      "lugar": lugar, "nota": nota})

    for rel, (_, t) in pl.php.items():
        for m in re.finditer(r"\$wpdb->(?:base_)?prefix\s*\.\s*([^;,)]+)|\{\$wpdb->prefix\}(\w+)", t):
            expr = m.group(1) or f"'{m.group(2)}'"
            nombre = pl.valor(expr)
            if re.fullmatch(r"[\w{}]+", nombre):
                anadir("tabla", "{prefijo}" + nombre, f"{rel}:{t.count(chr(10), 0, m.start()) + 1}")

    almacenes = {
        "opción": (r"(?:get|update|add|delete)_(?:site_)?option", 0),
        "metadato de usuario": (r"(?:get|update|add|delete)_user_meta", 1),
        "metadato de entrada": (r"(?:get|update|add|delete)_post_meta", 1),
        "transient": (r"(?:get|set|delete)_(?:site_)?transient", 0),
    }
    for almacen, (patron, pos) in almacenes.items():
        for rel, (_, t) in pl.php.items():
            for m in re.finditer(r"(?<![\w>:$])(" + patron + r")\s*\(", t):
                args = partir_args(t[m.end():cierre(t, m.end() - 1)])
                if len(args) > pos:
                    nota = ""
                    if m.group(1).startswith(("add_option", "update_option")) and len(args) > 2:
                        nota = f"autoload: {args[2]}"
                    anadir(almacen, pl.valor(args[pos]),
                           f"{rel}:{t.count(chr(10), 0, m.start()) + 1}", nota)

    for rel, (_, t) in pl.php.items():
        for m in ESCRITURA_ARCHIVO.finditer(t):
            args = t[m.end():cierre(t, m.end() - 1)]
            if m.group(1) == "fopen" and not re.search(r",\s*['\"][waxc]", args):
                continue
            propia = re.search(r"__DIR__|__FILE__|plugin_dir_path|plugins_url|" +
                               "|".join(map(re.escape, pl.carpeta_propia or {"\0"})), args)
            nota = "ESCRIBE EN LA CARPETA DEL PLUGIN (bloqueante, eje 3)" if propia else ""
            anadir("archivo", f"{m.group(1)}({args.strip()[:60]})",
                   f"{rel}:{t.count(chr(10), 0, m.start()) + 1}", nota)
    return filas


# --- Avisos ----------------------------------------------------------------

def sin_cadenas(t):
    """Vacía el contenido de las cadenas (conserva comillas y saltos de línea)."""
    out, j = [], 0
    while j < len(t):
        if t[j] in "'\"":
            k = saltar_cadena(t, j)
            out.append(t[j] + re.sub(r"[^\n]", " ", t[j + 1:k - 1]) + t[k - 1:k])
            j = k
        else:
            out.append(t[j])
            j += 1
    return "".join(out)


def avisos(pl):
    res, vistos = [], set()
    reglas = [
        ("tarea cron", re.compile(r"\bwp_schedule_(?:single_)?event\s*\(")),
        ("llamada remota", REMOTAS),
        ("correo", re.compile(r"\b(wp_mail|mail)\s*\(")),
        ("función peligrosa", PELIGROSAS),
        ("include con variable", re.compile(r"\b(?:include|require)(?:_once)?\b[^;]*\$(?!wpdb)\w+")),
        ("SQL sin prepare (revisar)", re.compile(
            r"\$wpdb->(?:query|get_results|get_row|get_var|get_col)\s*\((?!\s*\$wpdb->prepare)[^;]*\$")),
    ]
    ganchos_correo = re.compile(
        r"add_(?:filter|action)\s*\(\s*['\"]((?:pre_)?wp_mail\w*|phpmailer_init)['\"]")
    for rel, (_, t) in pl.php.items():
        limpio, lineas = sin_cadenas(t), t.splitlines()
        busquedas = [(n, p, limpio) for n, p in reglas] + [("gancho de correo", ganchos_correo, t)]
        for nombre, patron, texto in busquedas:
            for m in patron.finditer(texto):
                linea = t.count("\n", 0, m.start()) + 1
                if (nombre, rel, linea) in vistos:
                    continue
                vistos.add((nombre, rel, linea))
                res.append({"tipo": nombre, "lugar": f"{rel}:{linea}",
                            "codigo": lineas[linea - 1].strip()[:100]})
    for p in sorted(pl.raiz.rglob("*")):
        if p.suffix.lower() in {".js", ".css", ".html", ".htm"} and p.is_file():
            rel = p.relative_to(pl.raiz).as_posix()
            for n, linea in enumerate(p.read_text(errors="replace").splitlines(), 1):
                for url in re.findall(r"https?://[^\s'\"<>)]+", linea):
                    res.append({"tipo": "URL externa en recurso", "lugar": f"{rel}:{n}", "codigo": url[:100]})
    return res


# --- Salida ----------------------------------------------------------------

def tabla(cabeceras, filas, claves):
    lineas = ["| " + " | ".join(cabeceras) + " |", "|" + "---|" * len(cabeceras)]
    for f in filas:
        celdas = [str(f[k]).replace("|", "\\|").replace("\n", " ") for k in claves]
        lineas.append("| " + " | ".join(celdas) + " |")
    return "\n".join(lineas)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("carpeta")
    p.add_argument("--json", action="store_true")
    args = p.parse_args()
    raiz = Path(args.carpeta)
    if not raiz.is_dir():
        sys.exit(f"ERROR: {raiz} no es una carpeta")
    pl = Plugin(raiz)
    res = {"superficie": superficie(pl), "datos": datos(pl), "avisos": avisos(pl)}
    if args.json:
        json.dump(res, sys.stdout, ensure_ascii=False, indent=1)
        return
    print("## Superficie expuesta\n")
    print(tabla(["Tipo", "Identificador", "Método", "Sin sesión", "Permiso exigido", "Nonce",
                 "Saneado de entrada", "Archivo:línea", "Nota del script"], res["superficie"],
                ["tipo", "identificador", "metodo", "sin_sesion", "permiso", "nonce", "saneado",
                 "lugar", "nota"]))
    print("\n## Datos\n")
    print(tabla(["Almacén", "Nombre", "Contenido", "Datos personales", "Quién lo ve", "Retención",
                 "Se borra al desinstalar", "Archivo:línea", "Nota del script"], res["datos"],
                ["almacen", "nombre", "contenido", "datos_personales", "quien_lo_ve", "retencion",
                 "borra_al_desinstalar", "lugar", "nota"]))
    print("\n## Avisos para los ejes (no van al dossier tal cual)\n")
    print(tabla(["Tipo", "Archivo:línea", "Código"], res["avisos"], ["tipo", "lugar", "codigo"]))


if __name__ == "__main__":
    main()
