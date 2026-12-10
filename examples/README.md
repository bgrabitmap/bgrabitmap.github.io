# Examples of the feature pages

The pages in `docs/features` show code with the picture it renders. The code
comes from the programs of this folder, so that it always compiles and matches
the pictures.

- A program `NAME.lpr` delimits each example with `{ #snippet ID }` and `{ #end }`
  and saves its pictures into the folder given as first parameter.
- A page includes an example with `<!-- snippet:NAME#ID --><!-- /snippet -->`.

After changing an example, run from the root of this repository:

```
python3 examples/build.py --bgrabitmap ../bgrabitmap/bgrabitmap
```

It compiles the programs with FPC without LCL (`--fpc` to choose the compiler),
renders the pictures into `docs/features/images` and updates the code in the pages.
`--snippets-only` only updates the pages, `--check` fails if a page is not up to date.
