#!/usr/bin/env python3
"""Build the examples of the feature pages.

For each examples/<name>.lpr:
  - compile it with FPC against the BGRABitmap sources (without LCL),
  - run it to render its pictures into docs/features/images,
  - copy its snippets into the pages of docs/features.

A snippet is delimited in the program by "{ #snippet NAME }" and "{ #end }".
A page includes it with:
  <!-- snippet:PROGRAM#NAME --> ... <!-- /snippet -->
everything in between being replaced by the highlighted code.

Usage:
  python3 examples/build.py --bgrabitmap ../bgrabitmap/bgrabitmap [--fpc fpc]
  python3 examples/build.py --snippets-only   (update the pages, no compilation)
  python3 examples/build.py --check           (fail if a page is not up to date)
"""

import argparse
import html
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXAMPLES = ROOT / "examples"
PAGES = ROOT / "docs" / "features"
IMAGES = PAGES / "images"

SNIPPET_RE = re.compile(r"\{ #snippet (\w+) \}\n(.*?)\{ #end \}", re.S)
INCLUDE_RE = re.compile(r"(<!-- snippet:(\w+)#(\w+) -->)(.*?)(<!-- /snippet -->)", re.S)

KEYWORDS = {
    "and", "array", "begin", "case", "class", "const", "constructor", "destructor",
    "div", "do", "downto", "else", "end", "except", "finally", "for", "function",
    "if", "in", "inherited", "mod", "nil", "not", "of", "or", "procedure", "program",
    "property", "record", "repeat", "then", "to", "try", "type", "until", "uses",
    "var", "while", "with",
}
TOKEN_RE = re.compile(r"(//[^\n]*|\{[^}]*\}|\(\*.*?\*\))|('(?:[^']|'')*')|(\b\d+(?:\.\d+)?\b)|([A-Za-z_]\w*)", re.S)


def highlight(code):
    out, pos = [], 0
    for m in TOKEN_RE.finditer(code):
        out.append(html.escape(code[pos:m.start()]))
        text = html.escape(m.group(0))
        if m.group(1):
            out.append('<span class="c">%s</span>' % text)
        elif m.group(2):
            out.append('<span class="s">%s</span>' % text)
        elif m.group(3):
            out.append('<span class="n">%s</span>' % text)
        elif m.group(4).lower() in KEYWORDS:
            out.append('<span class="k">%s</span>' % text)
        else:
            out.append(text)
        pos = m.end()
    out.append(html.escape(code[pos:]))
    return "".join(out)


def read_snippets():
    snippets = {}
    for program in sorted(EXAMPLES.glob("*.lpr")):
        source = program.read_text(encoding="utf-8").replace("\r\n", "\n")
        for name, code in SNIPPET_RE.findall(source):
            snippets[(program.stem, name)] = code.rstrip() + "\n"
    return snippets


def update_pages(snippets, check):
    outdated = []
    for page in sorted(PAGES.glob("*.html")):
        text = page.read_text(encoding="utf-8")

        def replace(m):
            key = (m.group(2), m.group(3))
            if key not in snippets:
                sys.exit("%s: unknown snippet %s#%s" % (page.name, *key))
            block = '<pre class="code"><code>%s</code></pre>' % highlight(snippets[key])
            return m.group(1) + block + m.group(5)

        updated = INCLUDE_RE.sub(replace, text)
        if updated != text:
            outdated.append(page.name)
            if not check:
                page.write_text(updated, encoding="utf-8", newline="\n")
    return outdated


def build(fpc, bgrabitmap, build_dir):
    build_dir.mkdir(parents=True, exist_ok=True)
    units = build_dir / "units"
    units.mkdir(exist_ok=True)
    IMAGES.mkdir(parents=True, exist_ok=True)
    for program in sorted(EXAMPLES.glob("*.lpr")):
        cmd = [fpc, "-dBGRABITMAP_DONT_USE_LCL", "-dBGRABITMAP_DONT_USE_LAZFREETYPE",
               "-Fu" + str(bgrabitmap), "-Fi" + str(bgrabitmap),
               "-FU" + str(units), "-FE" + str(build_dir), "-vew", str(program)]
        print(" ".join(cmd))
        subprocess.run(cmd, check=True)
        exe = build_dir / (program.stem + (".exe" if sys.platform == "win32" else ""))
        subprocess.run([str(exe), str(IMAGES)], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--bgrabitmap", type=Path, help="folder of the BGRABitmap units (bgrabitmap/bgrabitmap)")
    parser.add_argument("--fpc", default="fpc", help="Free Pascal compiler")
    parser.add_argument("--build-dir", type=Path, default=EXAMPLES / "build")
    parser.add_argument("--snippets-only", action="store_true")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    if not (args.snippets_only or args.check):
        if not args.bgrabitmap:
            parser.error("--bgrabitmap is required to compile the examples")
        build(args.fpc, args.bgrabitmap.resolve(), args.build_dir.resolve())

    outdated = update_pages(read_snippets(), args.check)
    if args.check and outdated:
        sys.exit("Pages not up to date: " + ", ".join(outdated))
    print(("Outdated: " if args.check else "Updated: ") + (", ".join(outdated) or "none"))


if __name__ == "__main__":
    main()
