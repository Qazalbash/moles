// The moles logo: a mole looking out of its molehill, beside the name.
//
// Drawn entirely with Typst shapes in the theme's own colours and body face,
// so retuning `theme.typ` re-skins the logo too. Build with `make logo`, which
// writes logo.{svg,pdf,png} and, for dark backgrounds, logo-dark.{svg,pdf,png}
// next to this file.

#import "../theme.typ": *

// The page shrinks to the drawing and has no fill, so every export is tightly
// cropped and transparent.
#set page(width: auto, height: auto, margin: 6pt, fill: none)
#set text(font: body-font)

// `--input mode=dark` gives the variant for dark backgrounds: the mole and the
// lettering turn pale, the eyes dark, and the saturated hues stay as they are.
#let dark = sys.inputs.at("mode", default: "light") == "dark"

#let fur = if dark { sapphire_blue.lighten(88%) } else { sapphire_blue }
#let eye = if dark { sapphire_blue } else { white }
#let earth = amber
#let skin = magenta.lighten(35%)

// A filled ellipse given by its centre rather than its corner.
#let _blob(x, y, rx, ry, fill) = place(
  dx: x - rx,
  dy: y - ry,
  ellipse(width: 2 * rx, height: 2 * ry, fill: fill),
)

// The mark alone, on a 120pt x 100pt canvas. Order matters: the mound is drawn
// over the body so the mole sits in the hill, and the paws over the mound so
// they rest on its rim.
#let mark = box(width: 120pt, height: 100pt, {
  // body and head
  _blob(60pt, 50pt, 23pt, 30pt, fur)
  // molehill
  place(curve(
    fill: earth,
    curve.move((8pt, 92pt)),
    curve.cubic((22pt, 42pt), (98pt, 42pt), (112pt, 92pt)),
    curve.close(mode: "straight"),
  ))
  // the ground it stands on
  place(dy: 92pt, line(length: 120pt, stroke: (
    paint: fur,
    thickness: 4pt,
    cap: "round",
  )))
  // paws on the rim
  _blob(41pt, 57pt, 7.5pt, 5pt, skin)
  _blob(79pt, 57pt, 7.5pt, 5pt, skin)
  // eyes and snout
  _blob(51pt, 33pt, 2.6pt, 2.6pt, eye)
  _blob(69pt, 33pt, 2.6pt, 2.6pt, eye)
  _blob(60pt, 42pt, 6.5pt, 5pt, skin)
})

#let wordmark = text(
  size: 64pt,
  weight: "bold",
  fill: fur,
  tracking: -0.01em,
  "moles",
)

#grid(
  columns: 2,
  column-gutter: 14pt,
  align: bottom,
  mark,
  // Sit the baseline of the name on the ground line of the mark.
  pad(bottom: 6pt, wordmark),
)
