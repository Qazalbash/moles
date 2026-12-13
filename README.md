<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="logo/logo-dark.svg">
    <img src="logo/logo.svg" alt="moles" width="360">
  </picture>
</p>

# moles

A self-contained [Typst](https://typst.app) theme for homework and reports. One
set of fonts, colours and sizes, two templates:

| Template | For | Layout |
| --- | --- | --- |
| `homework` | assignments | A4, compact title block |
| `project` | reports | A4, title page and table of contents |

Plus `#problem`, `#solution`, `#note` and `#proof` blocks, and code blocks
highlighted with VS Code's Light/Dark Modern themes.

## Install

This is a local Typst package: link a checkout into Typst's local package
directory, under `moles/<version>`. On Linux:

```bash
make install
```

That symlinks this folder to `~/.local/share/typst/packages/local/moles/0.1.0`
(honouring `XDG_DATA_HOME`), so `git pull` is all an update takes. On macOS the
directory is `~/Library/Application Support/typst/packages/local`, on Windows
`%APPDATA%\typst\packages\local`; pass it as `make install PACKAGES=...`.
`make uninstall` removes the link.

## Use

In any document, anywhere on the machine:

```typst
#import "@local/moles:0.1.0": *

#show: homework.with(
  title: "Homework 1",
  course: "Course Name",
  author: "Your Name",
  email: "you@example.edu",
)

#problem[State the problem.] <p1>

#solution[Work it out; refer back with @p1.]
```

```bash
typst compile hw1.typ
```

[`examples/`](examples/) has a full demo of each template: a
[homework](examples/homework.typ) and a [project report](examples/project.typ).
Build both with `make examples` after installing.

Importing [`template.typ`](template.typ) by path works too, if you would rather
vendor the theme into a project than install it.

[`starter.typ.in`](starter.typ.in) is a skeleton with `@TITLE@`, `@COURSE@`,
`@AUTHOR@` and `@EMAIL@` placeholders, for a scaffolding script to fill in.

## Setting your identity once

`author` and `email` default to nothing. Rather than repeat them in every
document, wrap the templates in a file of your own and import that instead:

```typst
// me.typ
#import "@local/moles:0.1.0": *

#let homework = homework.with(author: "Your Name", email: "you@example.edu")
#let project = project.with(author: "Your Name", email: "you@example.edu")
```

## Options

Both templates take `title`, `subtitle`, `course`, `author`, `email`, `toc`,
`font-size` (11pt; everything else scales from it), `code-theme` (`"light"` or
`"dark"`) and `show-solutions`.

Two things can be set from the command line:

- `--input solutions=false` hides every `#solution`, turning a study copy into
  a submission copy.
- `--input build-time=$(date +%Y%m%d%H%M%S)` puts the time in the "Last build"
  stamp. Without it the stamp shows the date only.

## Customising

Every font, colour, size and spacing lives in [`theme.typ`](theme.typ);
[`template.typ`](template.typ) hardcodes none of them. Change a value there and
all documents follow.

Body text is New Computer Modern, which ships inside Typst. Code is set in
Iosevka Term SS18 if installed, DejaVu Sans Mono otherwise.

The code-block themes in [`themes/`](themes/) were converted from VS Code's
JSON themes by [`themes/vscode-to-tmtheme.py`](themes/vscode-to-tmtheme.py);
its header says how to regenerate them or add another.

The logo is drawn in Typst too, from the same palette: see
[`logo/logo.typ`](logo/logo.typ). `make logo` rebuilds the SVG, PDF and PNG, each in
a light and a dark-background version.

## License

MIT, see [LICENSE](LICENSE).
