# moles

A self-contained [Typst](https://typst.app) theme for homework, reports and
slides. One set of fonts, colours and sizes, three templates:

| Template | For | Layout |
| --- | --- | --- |
| `homework` | assignments | A4, compact title block |
| `project` | reports | A4, title page and table of contents |
| `presentation` | slide decks | 16:9, title slide, `#slide(title: ..)[..]` |

Plus `#problem`, `#solution`, `#note` and `#proof` blocks, and code blocks
highlighted with VS Code's Light/Dark Modern themes.

## Use

Put the theme anywhere in your project, for example as a submodule at `lib/`:

```bash
git submodule add <url-of-this-repo> lib
```

Then, in a document:

```typst
#import "/lib/template.typ": *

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
typst compile --root . course/hw1/hw1.typ
```

`--root .` is what lets `/lib/...` resolve from any depth of your tree. The
theme itself does not care where it lives: a relative import
(`#import "../lib/template.typ": *`) works just as well.

[`starter.typ.in`](starter.typ.in) is a skeleton with `@TITLE@`, `@COURSE@` and
`@AUTHOR@` placeholders, for a scaffolding script to fill in.

## Setting your identity once

`author` and `email` default to nothing. Rather than repeat them in every
document, wrap the templates in a file of your own and import that instead:

```typst
// me.typ
#import "/lib/template.typ": *

#let homework = homework.with(author: "Your Name", email: "you@example.edu")
#let project = project.with(author: "Your Name", email: "you@example.edu")
#let presentation = presentation.with(presenter: "Your Name")
```

## Options

All templates take `title`, `subtitle`, `course`, `font-size` (11pt; everything
else scales from it), `code-theme` (`"light"` or `"dark"`) and `show-solutions`.

- `homework` / `project`: `author`, `email`, `toc`.
- `presentation`: `presenter`, `affiliation`, `email`, `date`, `logos`,
  `logo-height`, `title-slide`.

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

## License

MIT, see [LICENSE](LICENSE).
