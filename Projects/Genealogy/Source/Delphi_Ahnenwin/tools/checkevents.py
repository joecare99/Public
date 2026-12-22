#!/usr/bin/env python3
"""
checkevents.py - checks the event bindings of the resources against the
published methods of the units.

The compiler checks the event bindings of a form resource against the
published methods of the class while it compiles the unit.  Because the
declarations that IDR could not resolve have lost their parameters, the
compilation fails with "too many parameters" - but only when the unit is
recompiled; a cached DCU hides the error.

This script reports the same mismatches for every form of the project.
"""

import glob
import os
import re
import sys


def expected(ev):
    """The number of parameters of the event, as far as it is known."""
    k = ev.lower()
    if k == "onrowmoved":
        return 3
    if k == "onkeypress":
        return 2
    if k in ("onkeydown", "onkeyup"):
        return 3
    if "mousedown" in k or "mouseup" in k:
        return 5
    if "mousemove" in k:
        return 4
    if k in ("onexit", "onenter", "onchange", "onclick", "onshow", "onactivate",
             "onpopup", "ondblclick", "oncreate", "ondestroy", "onresized",
             "onmouseenter", "onmouseleave", "onmovedown", "onmousewheel"):
        return 1
    return None


def published(path):
    """The published methods of the unit with their number of parameters."""
    out = {}
    with open(path, encoding="latin-1") as f:
        txt = f.read()
    m = re.search(r"\bpublished\b(.*?)\n\s*end;", txt, re.S)
    body = m.group(1) if m else txt
    for mm in re.finditer(r"^\s*procedure\s+(\w+)\s*(\(([^)]*)\))?\s*;", body, re.M):
        p = (mm.group(3) or "").strip()
        n = 0
        for part in p.split(";"):
            if part.strip():
                n += len([q for q in part.split(",") if q.strip()])
        out[mm.group(1)] = n
    return out


def unit_of_form(root, form):
    """The unit that declares the class of the form.

    The DFM file name is not a reliable source of the class name: since the
    B2.2 rename, KindEinfuegen.dfm still declares TForm4. Read the class from
    the DFM root object instead ("object Form4: TForm4").
    """
    with open(form, encoding="latin-1") as f:
        dfm = f.read()
    m = re.search(r"^\s*object\s+\w+\s*:\s*(T\w+)", dfm, re.M)
    if not m:
        return None
    cls = m.group(1)
    for folder in ("Views", "Daten"):
        for path in glob.glob(os.path.join(root, folder, "*.pas")):
            with open(path, encoding="latin-1") as f:
                txt = f.read()
            if re.search(r"^\s*" + cls + r"\s*=\s*class", txt, re.M):
                return path
    return None


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    binds = {}
    for dfm in sorted(glob.glob(os.path.join(root, "Forms", "*.dfm"))):
        with open(dfm, encoding="latin-1") as f:
            txt = f.read()
        pairs = re.findall(r"^\s*(On\w+)\s*=\s*(\w+)\s*\r?$", txt, re.M)
        if not pairs:
            continue
        path = unit_of_form(root, dfm)
        if path is None:
            continue
        for ev, h in pairs:
            binds.setdefault(path, {})[h] = ev
    bad = 0
    if not binds:
        print("Keine Ereignisbindungen gefunden; Projektpfad pruefen.")
        return 1
    for path, hs in sorted(binds.items()):
        unit = os.path.basename(path)[:-4]
        d = published(path)
        for h, ev in sorted(hs.items()):
            n = expected(ev)
            if n is None:
                continue
            if h not in d:
                print("  %-8s %-30s FEHLT      (%s)" % (unit, h, ev))
                bad += 1
            elif d[h] != n:
                print("  %-8s %-30s hat %d, erwartet %d  (%s)" % (unit, h, d[h], n, ev))
                bad += 1
    print("auffaellige Bindungen: %d" % bad)
    return int(bad != 0)


if __name__ == "__main__":
    sys.exit(main())
