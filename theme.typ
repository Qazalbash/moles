// Design tokens shared by every document built on this theme.
//
// This is the single place to retune the look: change a value here and every
// homework, project and deck picks it up on the next build.
// `template.typ` reads from this file and hardcodes nothing itself.

// -- Identity ---------------------------------------------------------------

// Nobody by default: a document names its own author and email, or a project
// sets them once for all its documents (see "Setting your identity once" in the
// README). Both are optional; whatever is `none` is simply left out.

#let default-author = none
#let default-email = none

// -- Fonts ------------------------------------------------------------------
//
// Families only, never file paths. Typst resolves these through fontconfig,
// which keeps the theme portable across machines where the font files live in
// different places. The second entry in each list is a fallback: it is what
// lets CI (and any machine without Iosevka) still compile instead of failing.
//
// "New Computer Modern" is embedded in the Typst binary itself, so the body
// text is byte-identical everywhere with no font install at all.

#let body-font = ("New Computer Modern", "Latin Modern Roman")
#let mono-font = ("Iosevka Term SS18", "DejaVu Sans Mono")
#let math-font = "New Computer Modern Math"

// -- Page and type ----------------------------------------------------------

#let paper-size = "a4"
#let page-margin = 2.5cm

// One number sets the type for a whole document, the way `\documentclass[11pt]`
// does: every template takes a `font-size` option, `base-size` by default, and
// derives the rest from it through the scales below. So `font-size: 12pt` moves
// the running header, the captions and the title along with the body, instead
// of growing the body and leaving the furniture stranded at its old size.
//
// Each multiple is written as a fraction over the default base, so it reads as
// the size it produces there -- `9.5 / 11` is "9.5pt when the base is 11pt".
// The proportions are the ones these templates have always had; only the base
// moves.

#let base-size = 11pt

#let doc-sizes(base) = (
  body: base,
  mono: 9.5 / 11 * base, // inline code
  mono-block: 8.5 / 11 * base, // code blocks, a step smaller than inline
  caption: 9.5 / 11 * base,
  header: 8.5 / 11 * base,
  footer: 9 / 11 * base,
  title: 18 / 11 * base, // the document title
  subtitle: 12 / 11 * base,
  course: 10 / 11 * base,
)

#let par-leading = 0.65em
#let heading-above = 1.5em
#let heading-below = 0.75em
#let heading-scheme = "1."
#let equation-scheme = "(1)"

// -- Build stamp formats ----------------------------------------------------
//
// The first is used when the build system injects a real timestamp; the second
// when it does not and only the date is knowable. See `build-stamp`.

#let build-time-format = "[year]-[month]-[day] [hour]:[minute]"
#let build-date-format = "[year]-[month]-[day]"
#let build-prefix = "Last build: "

// -- Colours ----------------------------------------------------------------
//
// Six saturated hues, one job each, spaced far enough apart that you never
// have to compare two of them to tell them apart -- you know which is which
// from peripheral vision, mid-page-turn.
//
//   scarlet   leaves the document (http, mailto)
//   cobalt    stays inside it (labels, refs, citations)
//   violet    headings
//   amber     rules, equation tags, figure numbers
//   teal      page furniture: header, footer, captions
//   magenta   held in reserve for plots
//
// Every hue set as text clears 4.5:1 on white, so "vivid" never costs
// legibility. The two that do not clear it -- amber and the box tints -- are
// only ever used as rules, marks and backgrounds, never as running text.

#let scarlet = rgb("#e01b24") // 4.8:1
#let cobalt = rgb("#0050ff") // 5.9:1
#let violet = rgb("#7b2ff7") // 5.9:1
#let teal = rgb("#00857a") // 4.5:1
#let amber = rgb("#e07a00") // marks only
#let magenta = rgb("#d6006f") // 5.1:1
#let saphire_blue = rgb("#1d1e33")

// -- Roles ------------------------------------------------------------------
//
// The names below are what `template.typ` consumes. Reassign a role to a
// different hue above and every document follows on the next build.

#let link-url = scarlet
#let link-internal = cobalt

#let accent = teal
#let muted = saphire_blue

#let rule-color = amber

// -- Code blocks ------------------------------------------------------------
//
// Block code is highlighted with VS Code's own colour themes, converted to the
// TextMate format Typst reads by `themes/vscode-to-tmtheme.py` (the header of
// that script says how to regenerate them). Each entry pairs a theme file with
// the box it sits in: `bg` is the box fill, `fg` the colour of any token the
// theme leaves unstyled, `gutter` the line numbers, set quiet enough to sit
// back from the code. The theme files are read here, next to this file, and
// handed on as bytes, so they are found wherever the theme is checked out and
// whatever `--root` a build passes.
//
// The light box is a neutral grey rather than Light Modern's own pure white
// editor background, which would vanish on the page. The box has no outline:
// the fill alone marks it off, the way a listing is set in a paper.
//
// Documents pick one with `code-theme: "light"` or `"dark"`; add an entry here
// to offer another.

#let code-themes = (
  light: (
    theme: read("themes/vscode-light-modern.tmTheme", encoding: none),
    bg: luma(96%),
    fg: rgb("#3b3b3b"),
    gutter: luma(66%),
  ),
  dark: (
    theme: read("themes/vscode-dark-modern.tmTheme", encoding: none),
    bg: rgb("#1f1f1f"),
    fg: rgb("#cccccc"),
    gutter: rgb("#5a5a5a"),
  ),
)

#let default-code-theme = "light"

#let code-radius = 3pt
#let code-inset = (x: 10pt, y: 8pt)
// Between the line numbers and the code.
#let code-gutter-gap = 1em

// -- Optional tokens --------------------------------------------------------
//
// Everything above replaces a token the template already reads, so a document
// re-skins with no other edit. These are new and inert until it reads them.

// Headings in violet: the third primary of the set, never a destination, and
// bold enough that section starts are findable while flipping pages.

#let heading-color = violet


// Numbers that label rather than inform -- equation tags, theorem counters,
// figure numbers. Amber is too light for 11pt body text but perfect at the
// margin, where the job is to be spotted, not read.

#let number-color = amber

// Boxed environments: a 6% wash plus a saturated 3pt bar down the left edge.
// The bar is what the eye actually catches; the wash only holds the block
// together. Pair `*-bg` with `*-bar` in the template.

#let theorem-bg = cobalt.lighten(94%)
#let theorem-bar = cobalt

#let definition-bg = teal.lighten(94%)
#let definition-bar = teal

#let warning-bg = amber.lighten(90%)
#let warning-bar = amber

// Categorical palette for plots and diagrams. Ordered by how far apart the
// first few sit, so a two- or three-series chart gets maximum separation and
// a figure still looks like it belongs to the page around it.

#let series = (cobalt, scarlet, teal, amber, violet, magenta)

// -- Slides -----------------------------------------------------------------
//
// Same families and same palette as everything else, but on 16:9 landscape
// paper rather than the documents' A4, because that is the shape of every
// projector and screen a deck is shown on -- A4 turned on its side is 1.41:1
// and would letterbox with a band down each edge. Typst's "presentation-16-9"
// is 297mm x 167.06mm: exactly 16:9, and the same 297mm width as A4 landscape,
// so the magnification below is unchanged.
//
// A deck takes the same `font-size` as a document -- 11pt by default -- and
// magnifies it, because a slide is read from across a room rather than at arm's
// length. The magnification is the ratio of the two frame widths (297mm here
// against beamer's 160mm), so 11pt lands on the page at 20.4pt and projects at
// the apparent size of 11pt beamer text.

#let slide-paper = "presentation-16-9"
// Vertical margins are tighter than the horizontal ones: 16:9 is a short page,
// and 2cm top and bottom would spend a fifth of its height on white.
#let slide-margin = (x: 2.5cm, y: 1.5cm)

#let slide-magnification = 297 / 160

// Multiples of the magnified body rather than of the base, so each reads as the
// size it produces on a default deck: `16 / 20` is "16pt where the body sets at
// 20pt". Logo height and gutter are deliberately not here -- they are geometry
// on the page, not type, and do not follow the text size.
#let slide-sizes(base) = {
  let body = slide-magnification * base
  (
    body: body,
    mono: 16 / 20 * body,
    mono-block: 15 / 20 * body,
    caption: 15 / 20 * body,
    footer: 11 / 20 * body,
    heading: 26 / 20 * body, // a slide's own title
    subheading: 22 / 20 * body,
    title: 34 / 20 * body, // the deck title, on the title slide
    subtitle: 20 / 20 * body,
    course: 13 / 20 * body,
    affiliation: 15 / 20 * body,
    email: 14 / 20 * body,
    date: 14 / 20 * body,
    stamp: 10 / 20 * body, // the build stamp under the title block
  )
}

// Rather than the body's 0.65em: bullets set this large need the extra air, and
// a slide is short enough that the looser leading costs no page.
#let slide-leading = 0.8em

#let slide-logo-height = 1.5cm
#let slide-logo-gap = 1.4cm
