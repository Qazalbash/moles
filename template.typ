// Document templates: homework, project and presentation.
//
//   #import "/lib/template.typ": *
//   #show: homework.with(
//     title: "Homework 1",
//     course: "Course Name",
//     author: "Your Name",
//   )
//
// Every template takes `font-size` (11pt by default) and derives the rest of
// its type from it, the way `\documentclass[11pt]` does.
//
// The import path is whatever leads to this file. With the theme checked out
// as `lib/` at the top of a project, compiling with
//
//   typst compile --root . course/hw1/hw1.typ
//
// makes `/lib/template.typ` resolve from any depth in the tree instead of
// needing `../../lib`. Nothing in the theme itself depends on where it lives.

#import "theme.typ": *

// ================================================================= build stamp

// Typst deliberately has no wall-clock function -- `datetime.today()` returns a
// date-only value whose `.hour()` is `none` -- because that would make builds
// non-reproducible. So the real timestamp is injected by the build system with
// `--input build-time=...` (see the README). Compiling by hand or previewing
// in an editor skips that, and we degrade to showing just the date rather than
// failing.

#let _num(s) = if s.match(regex("^\\d+$")) != none { int(s) } else { none }

// Accepts the compact stamp a Makefile can inject ("20260906234512", from
// `date +%Y%m%d%H%M%S`), and also ISO-8601 -- what `date -Is` emits
// ("2026-09-06T23:45:12+05:00") or a plain "2026-09-06 23:45:12" -- so a
// hand-written `--input build-time=...` keeps working. Returns `none` on
// anything it cannot parse, so a malformed value degrades to the date-only
// fallback instead of aborting a build over a cosmetic header.
#let _parse-build-time(s) = {
  // The compact form has no separators to split on, so rewrite it into the
  // dashed form the rest of this function already understands.
  let s = if s.trim().match(regex("^\\d{14}$")) != none {
    let c = s.trim()
    let date = c.slice(0, 4) + "-" + c.slice(4, 6) + "-" + c.slice(6, 8)
    let time = c.slice(8, 10) + ":" + c.slice(10, 12) + ":" + c.slice(12, 14)
    date + " " + time
  } else { s }

  let parts = if "T" in s { s.split("T") } else { s.split(" ") }
  if parts.len() != 2 { return none }

  let d = parts.at(0).split("-")
  // Trim any UTC offset or fractional part: "23:45:12+05:00" -> "23:45:12".
  let t = parts.at(1).split(regex("[+Z.-]")).at(0).split(":")
  if d.len() != 3 or t.len() < 2 { return none }

  let y = _num(d.at(0))
  let mo = _num(d.at(1))
  let dy = _num(d.at(2))
  let hh = _num(t.at(0))
  let mi = _num(t.at(1))
  let ss = if t.len() > 2 { _num(t.at(2)) } else { 0 }
  if (y, mo, dy, hh, mi, ss).any(n => n == none) { return none }

  // `datetime()` hard-errors on out-of-range values, so screen them first.
  if mo < 1 or mo > 12 or dy < 1 or dy > 31 { return none }
  if hh > 23 or mi > 59 or ss > 60 { return none }

  datetime(year: y, month: mo, day: dy, hour: hh, minute: mi, second: ss)
}

// The "Last build" datetime shown in every page footer.
#let build-stamp = {
  let raw = sys.inputs.at("build-time", default: none)
  let dt = if raw != none { _parse-build-time(raw) } else { none }
  if dt != none {
    dt.display(build-time-format)
  } else {
    datetime.today().display(build-date-format)
  }
}

// ================================================== problem / solution / notes
//
// Deliberately plain: a bold or italic run-in label and nothing else, the way
// amsthm sets these in a paper. No rules, no tints, no boxes -- the statement
// itself is what should catch the eye.

#let problem-counter = counter(figure.where(kind: "problem"))

#let _show-solutions = state("moles-show-solutions", true)

// `--input solutions=false` produces a submission copy with solutions hidden.
#let _solutions-from-cli = {
  let v = lower(sys.inputs.at("solutions", default: "true"))
  not (v in ("false", "0", "no", "off"))
}

// A run-in environment: the label sits on the first line of the body rather
// than on a line of its own.
#let _runin(label, body, above: 1.2em, below: 1em) = block(
  width: 100%,
  breakable: true,
  above: above,
  below: below,
  {
    label
    h(0.45em)
    body
  },
)

// An auto-numbered problem statement. Attach a label after the call to make it
// referenceable: `#problem[...] <p1>`, then `@p1` prints "Problem 1".
//
// It is a figure of its own kind rather than a counter step plus a block: a
// label after a function call attaches to whatever the call returns, and a
// two-piece sequence is not something Typst can reference. A figure is, and it
// brings its own counter. How it looks is set by the show rule in
// `_shared-rules`; the optional title rides along in the caption slot.
#let problem(title: none, body) = figure(
  kind: "problem",
  supplement: [Problem],
  numbering: "1",
  outlined: false,
  caption: title,
  body,
)

// Hidden wholesale when solutions are switched off, so one flag turns a study
// copy into a submission copy.
#let solution(title: "Solution", body) = context {
  if _show-solutions.get() {
    _runin(text(style: "italic", weight: "bold", title + "."), body)
  }
}

#let note(title: "Note", body) = _runin(
  text(style: "italic", title + "."),
  body,
)

// A proof with a right-aligned QED square. The square is drawn rather than set
// as U+25A1, which Computer Modern lacks -- using the glyph silently pulls a
// second serif family into the PDF just for that one character.
#let proof(title: "Proof", body) = _runin(
  text(style: "italic", title + "."),
  {
    body
    h(1fr)
    box(width: 0.5em, height: 0.5em, stroke: 0.6pt)
  },
)

// ==================================================================== template

// Everything that makes a document look like part of the set and is *not* a
// property of the page it sits on: faces, link colours, code, math, tables.
// Both `_base` and `presentation` wrap their body in this, so the two can never
// quietly drift apart -- a slide overrides only the handful of things it
// genuinely needs different, and inherits the rest by construction.
// `sizes` is a whole scale -- `doc-sizes(..)` or `slide-sizes(..)` -- rather
// than three loose lengths, so body, code and captions can never be taken from
// different scales by accident.
#let _shared-rules(
  sizes: doc-sizes(base-size),
  leading: par-leading,
  justify: true,
  equation-numbering: equation-scheme,
  code-theme: default-code-theme,
  body,
) = {
  assert(
    code-theme in code-themes,
    message: "code-theme must be one of "
      + code-themes.keys().map(repr).join(", ")
      + ", not "
      + repr(code-theme),
  )
  let code = code-themes.at(code-theme)

  set text(font: body-font, size: sizes.body, lang: "en")
  set par(justify: justify, leading: leading)

  // --- links: external and in-document get different colours ---
  // A `str` destination is a URL; a label or location is in-document.
  show link: it => text(
    fill: if type(it.dest) == str { link-url } else { link-internal },
    it,
  )
  show ref: set text(fill: link-internal)

  // --- code ---
  // Highlighted with a VS Code theme; see "Code blocks" in `theme.typ`.
  set raw(theme: code.theme)
  show raw: set text(font: mono-font)
  // Sized per kind rather than once for all `raw` and then overridden inside
  // the block rule below: a `set text` in a show rule's body is applied
  // outside the element's own show-set styles, so it would lose to them.
  show raw.where(block: false): set text(size: sizes.mono)
  // `fill` is for tokens the theme leaves unstyled -- the whole of a block
  // with no language -- which would otherwise print in the body colour, black
  // on a dark box.
  show raw.where(block: true): set text(size: sizes.mono-block, fill: code.fg)
  // A tinted box, no outline, with line numbers in a gutter. The lines go in
  // a grid rather than being prefixed one by one so that a long line that
  // soft-wraps continues under its own text instead of under the gutter.
  show raw.where(block: true): it => block(
    width: 100%,
    breakable: true,
    fill: code.bg,
    radius: code-radius,
    inset: code-inset,
    grid(
      columns: (auto, 1fr),
      column-gutter: code-gutter-gap,
      row-gutter: leading,
      align: (right, left),
      ..it
        .lines
        .map(line => (text(fill: code.gutter, str(line.number)), line))
        .flatten(),
    ),
  )
  // Inline code is set plainly, the way \texttt does it. A tinted chip reads
  // as a UI element rather than a paper, and its padding opens a visible gap
  // before any punctuation that follows.
  show raw.where(block: false): it => it

  // --- math, in the Computer Modern companion face so it matches the body ---
  show math.equation: set text(font: math-font)
  set math.equation(numbering: equation-numbering)

  // --- tables and figures ---
  set table(stroke: 0.5pt + rule-color)
  show figure.caption: set text(size: sizes.caption, fill: muted)

  // --- problems: a figure underneath (see `problem`), set as a run-in ---
  show figure.where(kind: "problem"): set block(breakable: true)
  // Figures centre their contents; a problem statement is ordinary prose.
  show figure.where(kind: "problem"): set align(start)
  show figure.where(kind: "problem"): it => {
    let label = {
      it.supplement
      [ ]
      it.counter.display(it.numbering)
      if it.caption != none [ (#it.caption.body)]
      [.]
    }
    _runin(text(weight: "bold", label), it.body, above: 1.5em)
  }

  body
}

// Whatever is present of a list of pieces, joined by a centred dot. Used for
// the running header and the slide footer, where any piece may be `none`.
#let _dotted(..items) = {
  let sep = {
    h(0.55em)
    text(fill: rule-color, sym.dot.c)
    h(0.55em)
  }
  items.pos().filter(it => it != none).join(sep)
}

// `set document(author: ..)` takes names, not `none`.
#let _doc-author(author) = if author == none { () } else { author }

// The running-header byline: name, and the email beside it, each only when
// given. The email is a live mailto: link, but painted in the header's muted
// colour rather than the bright link colour -- page furniture should stay quiet.
#let _byline(author, email) = _dotted(
  author,
  if email != none { link("mailto:" + email, text(fill: muted, email)) },
)

// Title, and the course above it if there is one. The author is deliberately
// not here: it belongs in the running header, where it stays visible on every
// page instead of only the first.
#let _title-block(title, subtitle, course, sizes: doc-sizes(base-size)) = {
  set align(center)
  if course != none {
    text(size: sizes.course, fill: muted, tracking: 0.09em, upper(course))
    linebreak()
    v(0.4em, weak: true)
  }
  if title != none {
    text(size: sizes.title, weight: "bold", title)
  }
  if subtitle != none {
    linebreak()
    v(0.35em, weak: true)
    text(size: sizes.subtitle, style: "italic", fill: muted, subtitle)
  }
}

#let _base(
  title: none,
  subtitle: none,
  course: none,
  author: default-author,
  email: default-email,
  font-size: base-size,
  show-solutions: auto,
  toc: false,
  title-page: false,
  code-theme: default-code-theme,
  body,
) = {
  set document(
    title: if title != none { title } else { "Untitled" },
    author: _doc-author(author),
  )

  // Header, footer, title and captions are all multiples of `font-size`, so the
  // whole document rescales from the one option. See "Page and type" in
  // `theme.typ` for the multiples.
  let sizes = doc-sizes(font-size)

  // --- page ---
  // Running header: author on the left, build stamp on the right. No rule under
  // it -- a full-width hairline that close to the name reads as an underline on
  // the name rather than as a separator. Footer carries the page number alone.
  set page(
    paper: paper-size,
    margin: page-margin,
    header: {
      set text(size: sizes.header, fill: muted)
      grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        _byline(author, email), build-prefix + build-stamp,
      )
    },
    footer: context {
      set text(size: sizes.footer, fill: muted)
      align(
        center,
      )[#counter(page).display("1") / #counter(page).final().first()]
    },
  )

  show: _shared-rules.with(sizes: sizes, code-theme: code-theme)

  // Not cosmetic: `@label` references to a heading error out with "cannot
  // reference heading without numbering" unless a scheme is set.
  set heading(numbering: heading-scheme)
  // Typst's default heading spacing is tight enough that a section runs into
  // the paragraph above it; give it room to breathe on both sides.
  show heading: set block(above: heading-above, below: heading-below)

  _show-solutions.update(if show-solutions == auto {
    _solutions-from-cli
  } else {
    show-solutions
  })

  if title-page {
    v(1fr)
    _title-block(title, subtitle, course, sizes: sizes)
    v(2fr)
    pagebreak(weak: true)
  } else {
    _title-block(title, subtitle, course, sizes: sizes)
    v(1.6em)
  }

  if toc {
    outline(indent: auto, depth: 3)
    v(0.8em)
  }

  body
}

// A homework: compact heading block, no title page, no contents by default.
#let homework(
  title: none,
  subtitle: none,
  course: none,
  author: default-author,
  email: default-email,
  font-size: base-size,
  show-solutions: auto,
  toc: false,
  code-theme: default-code-theme,
  body,
) = _base(
  title: title,
  subtitle: subtitle,
  course: course,
  author: author,
  email: email,
  font-size: font-size,
  show-solutions: show-solutions,
  toc: toc,
  title-page: false,
  code-theme: code-theme,
  body,
)

// A project: longer, so it gets a title page and a table of contents.
#let project(
  title: none,
  subtitle: none,
  course: none,
  author: default-author,
  email: default-email,
  font-size: base-size,
  show-solutions: auto,
  toc: true,
  code-theme: default-code-theme,
  body,
) = _base(
  title: title,
  subtitle: subtitle,
  course: course,
  author: author,
  email: email,
  font-size: font-size,
  show-solutions: show-solutions,
  toc: toc,
  title-page: true,
  code-theme: code-theme,
  body,
)

// ================================================================ presentation
//
// Same faces, same palette as a homework, on 16:9 landscape paper and set
// several steps larger. `font-size` is the same base a document takes -- 11pt
// by default -- magnified for the room; the multiples live in `theme.typ` under
// "Slides".
//
//   #show: presentation.with(
//     title: "Talk Title",
//     course: "Course Name",
//     presenter: "Your Name",
//     affiliation: "Department, Institution",
//     logos: (image("logo-a.svg"), image("logo-b.svg")),
//     font-size: 12pt, // optional; 11pt -> a 20.4pt body
//   )
//
//   #slide(title: "Motivation")[ ... ]

// A row of logos for the title slide, centred and aligned with one another.
// Accepts one piece of content or an array of them. Each is boxed to a uniform
// height so that logos drawn at different native sizes still line up; pass
// `logo-height: none` to opt out and size them individually instead.
#let _logo-row(logos, height: slide-logo-height) = {
  if logos == none { return none }
  let items = if type(logos) == array { logos } else { (logos,) }
  if items.len() == 0 { return none }
  if height != none {
    items = items.map(it => box(height: height, it))
  }
  align(
    center,
    grid(
      columns: items.len(),
      column-gutter: slide-logo-gap,
      align: horizon,
      ..items,
    ),
  )
}

// The opening slide. Unlike every other one it carries no footer: nothing on it
// wants a page number, and the build stamp lands here instead of on all N
// slides, since the version of a deck is a thing you check once.
#let _title-slide(
  title: none,
  subtitle: none,
  course: none,
  presenter: none,
  affiliation: none,
  email: none,
  date: none,
  logos: (),
  logo-height: slide-logo-height,
  sizes: slide-sizes(base-size),
) = page(
  header: none,
  footer: none,
  {
    set align(center)
    set par(justify: false, leading: 0.6em)

    v(1fr)

    let row = _logo-row(logos, height: logo-height)
    if row != none {
      row
      v(1.6em)
    }

    // Spacing is set on the blocks rather than with `v(.., weak: true)`
    // between them: weak spacing collapses against a block's own margins
    // instead of adding to them, which silently swallows the gap.
    if course != none {
      block(
        above: 0em,
        below: 1.3em,
        text(size: sizes.course, fill: accent, tracking: 0.12em, upper(course)),
      )
    }

    if title != none {
      block(
        above: 0em,
        below: 1.1em,
        text(size: sizes.title, weight: "bold", title),
      )
    }

    if subtitle != none {
      block(
        above: 0em,
        below: 0em,
        text(size: sizes.subtitle, style: "italic", fill: muted, subtitle),
      )
    }

    block(above: 1.6em, below: 1.6em, line(
      length: 25%,
      stroke: 1pt + rule-color,
    ))

    if presenter != none {
      block(above: 0em, below: 0.5em, text(size: sizes.body, presenter))
    }
    if affiliation != none {
      block(above: 0em, below: 0.4em, text(
        size: sizes.affiliation,
        fill: muted,
        affiliation,
      ))
    }
    if email != none {
      block(
        above: 0em,
        below: 0em,
        text(size: sizes.email, link("mailto:" + email, text(
          fill: muted,
          email,
        ))),
      )
    }
    if date != none {
      block(above: 1.5em, below: 0em, text(size: sizes.date, fill: muted, date))
    }

    // Slightly more below than above: an optically centred block sits a touch
    // above true centre, the same reason a book's type block does.
    v(1.15fr)

    text(size: sizes.stamp, fill: muted, build-prefix + build-stamp)
  },
)

// One slide. The title is a real level-1 heading, so `#outline()` on a slide of
// its own gives an agenda for free.
#let slide(title: none, body) = {
  pagebreak(weak: true)
  if title != none {
    heading(level: 1, title)
  }
  body
}

#let presentation(
  title: none,
  subtitle: none,
  course: none,
  presenter: default-author,
  affiliation: none,
  email: default-email,
  date: none,
  logos: (),
  logo-height: slide-logo-height,
  font-size: base-size,
  show-solutions: auto,
  title-slide: true,
  code-theme: default-code-theme,
  body,
) = {
  set document(
    title: if title != none { title } else { "Untitled" },
    author: _doc-author(presenter),
  )

  // The same 11pt a document takes, magnified for the room: `slide-sizes` puts
  // the body at 20.4pt and derives the slide titles, code, captions and footer
  // from it, so one option moves the whole deck. See "Slides" in `theme.typ`.
  let sizes = slide-sizes(font-size)

  // --- page: 16:9 landscape, the shape of the screen it is projected on ---
  // Footer only. A slide's own title already sits at the top of every page, so
  // a running header there would be a second thing competing for the same band.
  set page(
    paper: slide-paper,
    margin: slide-margin,
    footer: context {
      set text(size: sizes.footer, fill: muted)
      grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        _dotted(presenter, course),
        [#counter(page).display("1") / #counter(page).final().first()],
      )
    },
  )

  // Ragged right, not justified: at 20pt across a landscape page, justification
  // opens rivers wide enough to see from the back of the room.
  show: _shared-rules.with(
    sizes: sizes,
    leading: slide-leading,
    justify: false,
    // "(1)" hanging off a slide implies a numbering the audience can refer
    // back to, which a deck does not have. Number by hand where it matters.
    equation-numbering: none,
    code-theme: code-theme,
  )

  // Slide titles are unnumbered: "3.1" on a slide means nothing to a room.
  set heading(numbering: none)
  show heading.where(level: 1): it => block(
    width: 100%,
    above: 0em,
    below: 1em,
    {
      text(size: sizes.heading, weight: "bold", it.body)
      v(0.3em, weak: true)
      line(length: 100%, stroke: 0.9pt + rule-color)
    },
  )
  show heading.where(level: 2): set text(size: sizes.subheading)

  // Typst's default cell inset is an absolute 5pt, which is right at 11pt body
  // and visibly cramped at 20pt. Setting it in em keeps the padding in
  // proportion to whatever size the cell's text ends up at.
  set table(inset: (x: 0.6em, y: 0.45em))

  _show-solutions.update(if show-solutions == auto {
    _solutions-from-cli
  } else {
    show-solutions
  })

  if title-slide {
    _title-slide(
      title: title,
      subtitle: subtitle,
      course: course,
      presenter: presenter,
      affiliation: affiliation,
      email: email,
      date: date,
      logos: logos,
      logo-height: logo-height,
      sizes: sizes,
    )
    // Restart at 1 on the first content slide, so "3 / 12" counts slides the
    // audience has actually been shown rather than including the title.
    counter(page).update(1)
  }

  body
}
