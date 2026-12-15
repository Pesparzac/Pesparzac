#!/usr/bin/env python3
"""Diferencias mecánicas entre dos versiones de un plugin (carpetas).

Lista los archivos nuevos, borrados y modificados; de cada modificado, los
fragmentos cambiados con la función PHP que los contiene; y el porcentaje de
líneas cambiadas, por archivo y en total. No interpreta nada: es la entrada
del paso 2 de la revisión incremental (references/ins-perfil-wp.md).

Porcentaje de líneas cambiadas: por cada bloque de cambio se cuenta el mayor
entre líneas quitadas y añadidas, y se divide por las líneas de la versión
más larga. Así, modificar k de N líneas da k/N y añadir k líneas a N da
k/(N+k). El total suma bloques y líneas de todos los archivos de texto
(nuevos y borrados cuentan enteros).


Uso:
    python diferencias_wp.py <carpeta-anterior> <carpeta-nueva> [--contexto N] [--json]
"""

import argparse
import difflib
import json
import re
import sys
from pathlib import Path

FUNCION = re.compile(r"\bfunction\s+&?\s*(\w+)\s*\(")


def archivos(raiz):
    raiz = Path(raiz)
    return {
        p.relative_to(raiz).as_posix(): p
        for p in raiz.rglob("*")
        if p.is_file() and not p.is_symlink()
    }


def lineas(p):
    try:
        return p.read_bytes().decode("utf-8").splitlines()
    except UnicodeDecodeError:
        return None  # binario


def funcion_en(texto, i):
    """Nombre de la última función PHP declarada antes de la línea i."""
    for j in range(min(i, len(texto) - 1), -1, -1):
        m = FUNCION.search(texto[j])
        if m:
            return m.group(1)
    return None


def comparar(a, b, contexto):
    sm = difflib.SequenceMatcher(None, a, b, autojunk=False)
    cambiadas, fragmentos, funciones = 0, [], set()
    for grupo in sm.get_grouped_opcodes(contexto):
        texto = []
        for op, i1, i2, j1, j2 in grupo:
            if op == "equal":
                texto += [f"  {x}" for x in a[i1:i2]]
                continue
            quitadas, anadidas = a[i1:i2], b[j1:j2]
            cambiadas += max(len(quitadas), len(anadidas))
            for f in (funcion_en(a, i1), funcion_en(b, j1)):
                if f:
                    funciones.add(f)
            texto += [f"- {x}" for x in quitadas] + [f"+ {x}" for x in anadidas]
        primero = grupo[0]
        cambio = next(x for x in grupo if x[0] != "equal")
        fragmentos.append({
            "lineas_anterior": f"{primero[1] + 1}",
            "lineas_nueva": f"{primero[3] + 1}",
            "funcion": funcion_en(b, cambio[3]) or funcion_en(a, cambio[1]) or "—",
            "texto": "\n".join(texto),
        })
    return cambiadas, fragmentos, sorted(funciones)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("anterior")
    p.add_argument("nueva")
    p.add_argument("--contexto", type=int, default=3)
    p.add_argument("--json", action="store_true")
    args = p.parse_args()
    for c in (args.anterior, args.nueva):
        if not Path(c).is_dir():
            sys.exit(f"ERROR: {c} no es una carpeta")

    viejos, nuevos = archivos(args.anterior), archivos(args.nueva)
    res = {"nuevos": [], "borrados": [], "modificados": [],
           "lineas_cambiadas": 0, "lineas_total": 0}
    for rel in sorted(set(viejos) | set(nuevos)):
        a = lineas(viejos[rel]) if rel in viejos else []
        b = lineas(nuevos[rel]) if rel in nuevos else []
        if rel not in viejos or rel not in nuevos:
            clave = "nuevos" if rel not in viejos else "borrados"
            texto = b if clave == "nuevos" else a
            res[clave].append({"archivo": rel, "lineas": len(texto) if texto is not None else "binario"})
            if texto is not None:
                res["lineas_cambiadas"] += len(texto)
                res["lineas_total"] += len(texto)
            continue
        if viejos[rel].read_bytes() == nuevos[rel].read_bytes():
            if a is not None:
                res["lineas_total"] += len(a)
            continue
        if a is None or b is None:
            res["modificados"].append({"archivo": rel, "porcentaje": "binario", "fragmentos": []})
            continue
        cambiadas, fragmentos, funciones = comparar(a, b, args.contexto)
        res["lineas_total"] += max(len(a), len(b))
        res["lineas_cambiadas"] += cambiadas
        res["modificados"].append({
            "archivo": rel, "lineas_cambiadas": cambiadas,
            "porcentaje": round(100 * cambiadas / max(len(a), len(b), 1), 1),
            "funciones": funciones, "fragmentos": fragmentos,
        })
    total = res["lineas_total"] or 1
    res["porcentaje_total"] = round(100 * res["lineas_cambiadas"] / total, 1)

    if args.json:
        json.dump(res, sys.stdout, ensure_ascii=False, indent=1)
        return
    print(f"## Resumen\n\nLíneas cambiadas: {res['lineas_cambiadas']} de {res['lineas_total']} "
          f"({res['porcentaje_total']} %)\n")
    for clave, titulo in (("nuevos", "Archivos nuevos"), ("borrados", "Archivos borrados")):
        print(f"**{titulo}:** " + (", ".join(f"`{x['archivo']}` ({x['lineas']})" for x in res[clave]) or "ninguno"))
    print("\n| Archivo modificado | Líneas | % | Funciones tocadas |\n|---|---|---|---|")
    for m in res["modificados"]:
        print(f"| `{m['archivo']}` | {m.get('lineas_cambiadas', '—')} | {m['porcentaje']} | "
              f"{', '.join(m.get('funciones', [])) or '—'} |")
    for m in res["modificados"]:
        for f in m["fragmentos"]:
            print(f"\n### {m['archivo']} — anterior L{f['lineas_anterior']}, nueva "
                  f"L{f['lineas_nueva']} — {f['funcion']}\n\n```diff\n{f['texto']}\n```")


if __name__ == "__main__":
    main()
