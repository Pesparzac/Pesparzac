#!/usr/bin/env python3
"""Barrido automático del perfil WordPress: php -l y PHP_CodeSniffer, con resumen.

Uso: python scripts/barrido_wp.py <carpeta-del-plugin> [--crudo barrido.json] [--json]

Antes, una vez por conversación: bash scripts/preparar_wp.sh (debe decir LISTO).

Ejecuta phpcs con assets/phpcs.xml y salida JSON, y resume por regla y archivo
para que al contexto llegue lo justo: cada resultado queda cubierto por una
ubicación (archivo:línea), con un mensaje de ejemplo por regla. --crudo guarda el
JSON completo de phpcs por si hace falta un mensaje concreto. Solo lee archivos.

Salida 0: barrido hecho, haya o no resultados. 2: uso incorrecto.
3: phpcs no ha podido ejecutarse o su salida no es válida.
"""
import argparse
import json
import os
import subprocess
import sys
from collections import OrderedDict, defaultdict

SKILL = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(SKILL, "assets", "phpcs")


def carpeta_herramientas():
    """Carpeta donde preparar_wp.sh descomprimió y verificó las herramientas."""
    try:
        with open(os.path.join(ASSETS, "SHA256SUMS"), encoding="utf-8") as fh:
            h = fh.read(12)
    except OSError:
        return None
    base = os.environ.get("AUTOVAL_TMP") or os.environ.get("TMPDIR") or "/tmp"
    return os.path.join(base, "autoval-phpcs-" + h)


HERR = carpeta_herramientas() or ""
RULESET = os.path.join(SKILL, "assets", "phpcs.xml")

# Reglas que se clasifican una a una (confirmado / falso positivo), según el perfil.
A_CLASIFICAR = ("WordPress.Security.", "WordPress.DB.", "Squiz.PHP.Eval",
                "WordPress.PHP.", "PHPCompatibility")
INFORMATIVAS = ("WordPress.WP.AlternativeFunctions",)


def rutas_estandares():
    base = os.path.join(HERR, "standards")
    return ",".join(sorted(os.path.join(base, d) for d in os.listdir(base)
                           if os.path.isdir(os.path.join(base, d))))


def sintaxis(carpeta):
    errores, total = [], 0
    for raiz, dirs, archivos in os.walk(carpeta):
        dirs.sort()
        for a in sorted(archivos):
            if not a.endswith(".php"):
                continue
            total += 1
            ruta = os.path.join(raiz, a)
            r = subprocess.run(["php", "-l", ruta], capture_output=True, text=True)
            if r.returncode != 0:
                msg = (r.stdout + r.stderr).strip().splitlines()
                errores.append((os.path.relpath(ruta, carpeta), msg[0] if msg else "error"))
    return total, errores


def phpcs(carpeta):
    cmd = ["php", os.path.join(HERR, "phpcs.phar"),
           "--runtime-set", "installed_paths", rutas_estandares(),
           "--standard=" + RULESET, "--report=json", "-q", carpeta]
    r = subprocess.run(cmd, capture_output=True, text=True)
    try:
        return json.loads(r.stdout), r
    except json.JSONDecodeError:
        return None, r


def categoria(fuente):
    if fuente.startswith("Internal."):
        return "interna"
    if fuente.startswith(INFORMATIVAS):
        return "informativa"
    if fuente.startswith(A_CLASIFICAR):
        return "clasificar"
    return "otra"


def resumir(datos, carpeta):
    por_regla = OrderedDict()
    por_archivo = defaultdict(int)
    for ruta, info in sorted(datos["files"].items()):
        rel = os.path.relpath(ruta, carpeta)
        for m in info["messages"]:
            fuente = m.get("source") or "Internal.Desconocido"
            g = por_regla.setdefault(fuente, {"tipo": m["type"], "ejemplo": m["message"],
                                              "categoria": categoria(fuente),
                                              "ubicaciones": defaultdict(list)})
            g["ubicaciones"][rel].append(m["line"])
            por_archivo[rel] += 1
    reglas = []
    for fuente, g in sorted(por_regla.items(), key=lambda kv: (kv[1]["categoria"], kv[0])):
        ubic = {f: [l if ls.count(l) == 1 else f"{l}×{ls.count(l)}" for l in sorted(set(ls))]
                for f, ls in sorted(g["ubicaciones"].items())}
        reglas.append({"regla": fuente, "categoria": g["categoria"], "tipo": g["tipo"],
                       "n": sum(len(v) for v in g["ubicaciones"].values()),
                       "ejemplo": g["ejemplo"], "ubicaciones": ubic})
    cuenta = defaultdict(int)
    for r in reglas:
        cuenta[r["categoria"]] += r["n"]
    return {"totales": datos.get("totals", {}), "por_categoria": dict(cuenta),
            "por_archivo": dict(sorted(por_archivo.items(), key=lambda kv: -kv[1])),
            "reglas": reglas}


def imprimir(res, n_php, err_sintaxis):
    print(f"php -l: {n_php} archivos PHP, "
          + ("sin errores" if not err_sintaxis else f"{len(err_sintaxis)} con errores"))
    for f, m in err_sintaxis:
        print(f"  {f}: {m}")
    t, c = res["totales"], res["por_categoria"]
    total = sum(c.values())
    print(f"phpcs: {total} resultados ({t.get('errors', 0)} errores, {t.get('warnings', 0)} avisos) — "
          f"a clasificar {c.get('clasificar', 0)}, informativos {c.get('informativa', 0)}, "
          f"otros {c.get('otra', 0)}, internos {c.get('interna', 0)}")
    if c.get("interna"):
        print("  ATENCIÓN: hay errores internos de phpcs; la cobertura no es completa.")
    print("Por archivo: " + ", ".join(f"{f} {n}" for f, n in res["por_archivo"].items()))
    titulos = {"clasificar": "A CLASIFICAR (confirmado o falso positivo, uno a uno o por grupo)",
               "informativa": "INFORMATIVOS (se cuentan, no puntúan salvo que revelen otra cosa)",
               "otra": "OTROS", "interna": "INTERNOS DE PHPCS"}
    actual = None
    for r in res["reglas"]:
        if r["categoria"] != actual:
            actual = r["categoria"]
            print(f"\n## {titulos[actual]}")
        print(f"\n{r['regla']} — {r['n']} ({r['tipo'].lower()})")
        print(f"  Ej.: {r['ejemplo'][:160]}")
        for f, ls in r["ubicaciones"].items():
            print(f"  {f}: {', '.join(map(str, ls))}")


def main():
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("carpeta")
    p.add_argument("--crudo", help="guardar aquí el JSON completo de phpcs")
    p.add_argument("--json", action="store_true", help="resumen en JSON")
    a = p.parse_args()
    carpeta = os.path.abspath(a.carpeta)
    if not os.path.isdir(carpeta):
        print(f"No es una carpeta: {a.carpeta}", file=sys.stderr)
        return 2
    if not (HERR and os.path.isfile(os.path.join(HERR, ".verificado"))):
        print("Herramientas sin preparar o sin verificar. Ejecuta antes "
              "scripts/preparar_wp.sh (debe decir LISTO).", file=sys.stderr)
        return 3
    n_php, err_sintaxis = sintaxis(carpeta)
    datos, r = phpcs(carpeta)
    if datos is None:
        print("phpcs no ha devuelto JSON válido (código %d):\n%s"
              % (r.returncode, (r.stderr or r.stdout)[:2000]), file=sys.stderr)
        return 3
    if a.crudo:
        with open(a.crudo, "w", encoding="utf-8") as fh:
            json.dump(datos, fh, ensure_ascii=False, indent=1)
    res = resumir(datos, carpeta)
    if a.json:
        res["sintaxis"] = {"archivos": n_php, "errores": err_sintaxis}
        print(json.dumps(res, ensure_ascii=False, indent=1))
    else:
        imprimir(res, n_php, err_sintaxis)
    return 0


if __name__ == "__main__":
    sys.exit(main())
