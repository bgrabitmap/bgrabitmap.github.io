# Examples of the feature pages

The pages in `docs/features` show code with the picture it renders. The code
comes from the programs of this folder, so that it always compiles and matches
the pictures.

- A program `NAME.lpr` delimits each example with `{ #snippet ID }` and `{ #end }`
  and saves its pictures into the folder given as first parameter.
- A page includes an example with `<!-- snippet:NAME#ID --><!-- /snippet -->`.

After changing an example, run from the root of this repository:

```
python3 examples/build.py --bgrabitmap ../bgrabitmap/bgrabitmap --lazarus /usr/lib/lazarus/3.0
```

It compiles the programs with FPC without LCL (`--fpc` to choose the compiler),
except those containing `{ #requires LCL }`, like `text.lpr` that needs system
fonts: they use the compiled LCL of the Lazarus folder given by `--lazarus`
(`--widgetset` to choose another one than win32, gtk2 or cocoa). On Linux
without display, they run with `xvfb-run`. Pictures of text depend on the
fonts of the system; those of the website were rendered on Windows.

Then it runs the programs to render the pictures into `docs/features/images`
and updates the code in the pages.
`--snippets-only` only updates the pages, `--check` fails if a page is not up to date.
