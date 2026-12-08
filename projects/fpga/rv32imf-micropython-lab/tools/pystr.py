#!/usr/bin/env python3
"""Files as C arrays: pystr.py out.h name=file ...
   .py  -> static const char name[] = "...";                         (source text)
   .mpy -> static const unsigned char name[] = {...}; name_len       (MicroPython bytecode from mpy-cross)"""
import sys

out = []
for arg in sys.argv[2:]:
    name, path = arg.split("=")
    if path.endswith(".mpy"):
        data = open(path, "rb").read()
        rows = ",\n".join(", ".join("0x%02x" % b for b in data[i:i + 16]) for i in range(0, len(data), 16))
        out.append("static const unsigned char %s[] = {\n%s\n};\nstatic const unsigned int %s_len = %d;\n"
                   % (name, rows, name, len(data)))
    else:
        src = open(path).read()
        lines = "".join('"%s"\n' % l.encode("unicode_escape").decode().replace('"', '\\"') for l in src.splitlines(True))
        out.append("static const char %s[] =\n%s;\n" % (name, lines))
open(sys.argv[1], "w").write("".join(out))
