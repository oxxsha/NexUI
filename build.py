#!/usr/bin/env python3
"""Gabungkan src/ (modul per-file) jadi satu file nexui.lua.

    python3 build.py            # tulis nexui.lua di folder ini
    python3 build.py --check    # cuma cek urutan/ekspor modul, tidak menulis

Urutan modul ada di src/modules.txt (satu nama per baris, tanpa .lua).
Setiap modul menerima tabel bersama NX lewat `...`, mengimpor yang ia butuhkan
dari NX di baris atas, dan mengekspor yang dipakai modul lain di baris bawah.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(ROOT, "src")
OUT = os.path.join(ROOT, "nexui.lua")


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


def modules():
    names = []
    for line in read(os.path.join(SRC, "modules.txt")).splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            names.append(line)
    return names


def check(names):
    """Tiap impor NX.x harus diekspor modul yang dimuat LEBIH DULU."""
    exported = {}
    problems = []
    for name in names:
        code = read(os.path.join(SRC, name + ".lua"))
        for imp in re.findall(r"^local [\w, ]+ = ((?:NX\.\w+(?:, )?)+)$", code, re.M):
            for sym in re.findall(r"NX\.(\w+)", imp):
                if sym not in exported:
                    problems.append("%s mengimpor %s yang belum diekspor" % (name, sym))
        for sym in re.findall(r"^NX\.(\w+) = ", code, re.M):
            exported[sym] = name
    return problems


def version():
    m = re.search(r'Library\.Version = "([^"]+)"', read(os.path.join(SRC, "Core", "State.lua")))
    return m.group(1) if m else "?"


def main():
    names = modules()
    problems = check(names)
    if problems:
        print("\n".join(problems))
        sys.exit(1)
    if "--check" in sys.argv:
        print("OK: %d modul, urutan dan ekspor konsisten" % len(names))
        return

    out = []
    out.append("--[[")
    out.append("\tNexUI v%s -- UI library Roblox (Luau), executor dan Studio." % version())
    out.append("\tFILE INI HASIL BUILD. Jangan diedit langsung: ubah file di src/ lalu jalankan `python3 build.py`.")
    out.append("\tDokumentasi: README.md | Riwayat versi: CHANGELOG.md")
    out.append("]]")
    out.append("")
    out.append("local MODULES = {}")
    out.append("")
    for name in names:
        code = read(os.path.join(SRC, name + ".lua")).rstrip("\n")
        out.append("----------------------------------------------------------------------")
        out.append("-- src/%s.lua" % name)
        out.append("----------------------------------------------------------------------")
        out.append('MODULES["%s"] = function(...)' % name)
        out.append(code)
        out.append("end")
        out.append("")
    order = ", ".join('"%s"' % n for n in names)
    out.append("local ORDER = { %s }" % order)
    out.append("local NX = {}")
    out.append("for _, name in ipairs(ORDER) do")
    out.append("\tMODULES[name](NX)")
    out.append("end")
    out.append("")
    out.append("pcall(function()")
    out.append("\tgetgenv().NexUI = NX.Library")
    out.append("end)")
    out.append("")
    out.append("return NX.Library")
    text = "\n".join(out) + "\n"
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print("OK: nexui.lua v%s (%d modul, %d baris, %d KB)" % (version(), len(names), text.count("\n"), len(text.encode()) // 1024))


if __name__ == "__main__":
    main()
