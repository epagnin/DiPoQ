// Chalmers purple theme (the look of pudding.key) for typstage.
//
// Compile:
//   typst compile slides.typ slides.html --format html --features html   // animated talk
//   typst compile slides.typ                                             // PDF, one page per slide
//   typst compile slides.typ --input steps=true                          // PDF, one page per reveal step
//   typst compile slides.typ --input handout=3                           // handout, 3 slides per page
//   typst watch   slides.typ slides.html --format html --features html   // live preview on :3000
//
// In your slide files:  `= Title` is a section slide, `== Title` a slide.
// Reveals: #pause (top level of a slide only), anim[…], stagger[…], alternatives(…).
// Two columns: side-by-side(left, right); split: (1fr, 1fr) for equal widths, align: top to top-align.

#import "@preview/typstage:0.3.0": *
#import "@preview/typstage:0.3.0" as typstage  // everything else: typstage.<name>

// Re-exported so slide files only need `#import "template.typ": *`.
#let (pause, anim, stagger, alternatives, tiles, morph, pin, cue, build, scene,
      side-by-side, statement, fit, invert, speaker-note, info, contents, bleed, video, embed) = (
      pause, anim, stagger, alternatives, tiles, morph, pin, cue, build, scene,
      side-by-side, statement, fit, invert, speaker-note, info, contents, bleed, video, embed)

// Palette sampled from pudding.pdf
#let purple = rgb("#6746EB")      // header band, slide titles
#let deep-purple = rgb("#342085") // section / question slides
#let beige = rgb("#F0EDE6")       // title-slide band
#let rule-gray = rgb("#7F7F7F")   // left half of the title underline
#let teal = rgb("#61E9D3")        // right half of the title underline
#let box-teal = rgb("#66CDC1")    // prover-side boxes
#let box-lilac = rgb("#C29DC8")   // verifier-side boxes
#let box-slate = rgb("#4F6D93")
#let box-red = rgb("#C0180F")
#let bubble = rgb("#DCDCDC")      // grey callouts / speech bubbles
#let muted = luma(120)

// Kept for backwards compatibility with earlier slides.
#let accent = purple
#let accent2 = box-red

#let margin-x = 42pt
#let band-h = 32pt
#let body-font = ("Helvetica Neue", "Helvetica", "Arial")
#let math-fonts = ("STIX Two Math", "New Computer Modern Math")

// Grey + teal underline below slide titles.
#let title-rule = stack(
  dir: ltr,
  rect(width: 77pt, height: 3pt, fill: rule-gray, stroke: none),
  rect(width: 68pt, height: 3pt, fill: teal, stroke: none),
)

// ---- Theme ---------------------------------------------------------------------

// Purple band with the talk title, then the slide title with its two-colour rule.
#let cct-header(short-title) = (t, title, geo, s) => {
  let k = geo.scale
  place(top + left, block(
    width: geo.width, height: band-h * k, fill: purple, inset: (x: margin-x * k),
    align(horizon, text(size: 9.5pt * k, weight: "bold", fill: white,
      if short-title != none { short-title } else { context info().title })),
  ))
  place(top + left, dx: margin-x * k, dy: (band-h + 20pt) * k, block(width: geo.width - 2 * margin-x * k, {
    block(above: 0pt, below: 12pt * k, title)
    block(above: 0pt, below: 0pt, scale(k * 100%, origin: top + left, reflow: true, title-rule))
  }))
}

// Small grey slide number, bottom right.
#let cct-footer(t, d, geo) = place(bottom + right, dx: -margin-x * geo.scale, dy: -12pt * geo.scale,
  text(size: 7pt * geo.scale, fill: muted, str(d.slide.number)))

// Deep-purple slide with centred white text.
#let cct-section(t, s, geo) = {
  place(top + left, rect(width: geo.width, height: geo.height, fill: deep-purple, stroke: none))
  place(center + horizon, block(width: geo.width - 4 * margin-x * geo.scale,
    align(center, text(size: 26pt * geo.scale, fill: white, font: body-font, s.title))))
}

// Title slide: beige band, big purple title, name/affiliation, logos, date.
// Built by `cct-theme` so it can carry the things typstage's title slide doesn't know about.
#let cct-title-slide(affiliation, authors, venue, logo, logo2) = (t, s, geo) => {
  let k = geo.scale
  set text(font: body-font, fill: black)
  place(top + left, rect(width: geo.width, height: 51% * geo.height, fill: beige, stroke: none))
  place(top + left, dx: 16pt * k, dy: 421pt * k, line(length: 810pt * k, stroke: 1pt * k + black))
  place(top + left, dx: margin-x * k, block(width: 760pt * k, height: 226pt * k, align(bottom)[
    #text(size: 40pt * k, weight: "bold", fill: purple, s.title)
    #if s.subtitle not in (none, []) { v(-6pt * k); text(size: 17pt * k, fill: purple.darken(15%), s.subtitle) }
  ]))
  place(top + left, dx: margin-x * k, dy: 252pt * k, block(width: 520pt * k)[
    #text(size: 18pt * k, s.author)
    #v(-4pt * k)
    #text(size: 13.5pt * k, affiliation)
    #if authors != none { v(2pt * k); text(size: 12pt * k, fill: muted, authors) }
    #if venue != none { v(-2pt * k); text(size: 12pt * k, fill: muted, venue) }
  ])
  if logo != none { place(top + right, dx: (-margin-x + 10pt) * k, dy: 356pt * k, image(logo, width: 190pt * k)) }
  let date = if s.date == none { datetime.today() } else { s.date }
  place(top + left, dx: margin-x * k, dy: 448pt * k, text(size: 11pt * k, weight: "bold",
    if type(date) == datetime { date.display("[day padding:none] [month repr:long] [year]") } else { date }))
  if logo2 != none { place(top + right, dx: (-margin-x + 10pt) * k, dy: 428pt * k, image(logo2, height: 40pt * k)) }
}

#let cct-theme(
  short-title: none,
  affiliation: [Chalmers CryptoTeam • Department of Computer Science and Engineering],
  authors: none,
  venue: none,
  logo: "CCT-logo.svg",
  logo2: "CCT-logo.svg",
) = theme(
  paper: white, ink: black, strong: deep-purple, accent: purple, muted: muted,
  surface: white, border: luma(84%),
  font: body-font, math-font: math-fonts,
  size: 17pt, title-size: 25pt, weight: "bold",
  title-fill: p => purple,
  header: cct-header(short-title),
  band-height: 101pt, head-gap: 0pt, // where the body starts
  footer: cct-footer,
  progress: "none",
  title-slide: cct-title-slide(affiliation, authors, venue, logo, logo2),
  section: cct-section,
)

// Typography that must also reach animated pieces (typstage sets those in a frame of their own).
#let cct-style(it) = {
  set par(leading: 0.6em)
  set list(marker: ([•], [•], [–]), indent: 0.4em, body-indent: 0.5em, spacing: 0.75em)
  set enum(indent: 0.4em, spacing: 0.75em)
  set table(stroke: 0.6pt + box-teal)
  // Helvetica Neue has no superscript digits, so draw footnote markers as scaled-down numbers.
  set super(typographic: false, size: 0.6em, baseline: -0.5em)
  it
}

// Drop-in replacement for the old `deck`: also makes the title slide from these arguments.
#let deck(
  title: [], subtitle: [], short-title: none, author: [], date: none,
  affiliation: [Chalmers CryptoTeam • Department of Computer Science and Engineering],
  authors: none, venue: none, logo: "CCT-logo.svg", logo2: "CCT-logo.svg",
  ..args, body,
) = {
  // Label rules have to come before `presentation` to reach header, footer and moving pieces.
  show label("ts-slide-notes"): set text(size: 9.5pt, fill: muted)
  let handout = sys.inputs.at("handout", default: none)
  show: presentation.with(
    title: title, subtitle: subtitle, author: author, date: date,
    theme: cct-theme(short-title: short-title, affiliation: affiliation, authors: authors, venue: venue, logo: logo, logo2: logo2),
    margin: (x: margin-x, top: 32pt, bottom: 28pt),
    style: cct-style,
    transition: "none",
    pages: if sys.inputs.at("steps", default: "false") == "true" { "step" } else { "slide" },
    handout: if handout == none { false } else { int(handout) },
    ..args,
  )
  body
}

// Speaker notes: shown in the speaker view (press `n` in the browser) and beside the slide in the handout.
#let notes = speaker-note

// ---- Building blocks (unchanged) -----------------------------------------------
// `card` and `callout` below are your own and replace typstage's versions of the same name.
// typstage's are still there as `typstage.card` / `typstage.callout`.

// Dashed box marking something you still need to add (image, diagram, old slide).
#let placeholder(body, height: auto) = block(
  width: 100%, height: height, inset: 12pt, radius: 6pt,
  stroke: (paint: box-red, thickness: 1pt, dash: "dashed"),
  align(center + horizon, text(fill: box-red, size: 13pt, [*TODO:* ] + body)),
)

// Grey rounded box, like the speech bubbles / notation boxes in pudding.
#let callout(body, color: bubble) = block(
  width: 100%, inset: (x: 14pt, y: 10pt), radius: 10pt, fill: color, body,
)

// Solid coloured box with white text (pudding's protocol-phase boxes).
#let phase(body, color: box-teal, inset: (x: 8pt, y: 5pt)) = box(
  fill: color, inset: inset, radius: 2pt,
  text(fill: white, size: 13pt, weight: "medium", body),
)

// Two-party protocol figure: rows are (prover, arrow, verifier) triples.
// Non-empty prover cells are drawn as teal boxes, verifier cells as lilac.
// `start: n` reveals the figure row by row: row 1 at step n, row 2 at step n + 1, …
// `arrow-width` is the width of the middle column (use to-v/to-p of the same width).
#let proto(p: "Prover", v: "Verifier", start: none, arrow-width: 8em, row-gutter: 0.5em, ..rows) = {
  let cells = rows.pos().enumerate().map(((i, c)) => {
    let empty = c == [] or c == none or c == ""
    let cell = if empty { [] }
      else if calc.rem(i, 3) == 0 { phase(align(left, c), color: box-teal, inset: (x: 10pt, y: 8pt)) }
      else if calc.rem(i, 3) == 2 { phase(align(left, c), color: box-lilac, inset: (x: 10pt, y: 8pt)) }
      else { c }
    if start == none or empty { cell } else { anim(at: start + calc.quo(i, 3), cell) }
  })
  align(center, grid(
    columns: (auto, arrow-width, auto), column-gutter: 1.2em, row-gutter: row-gutter,
    align: (right + horizon, center + horizon, left + horizon),
    text(size: 13pt, fill: muted, p), [], text(size: 13pt, fill: muted, v),
    ..cells,
  ))
}

// All arrows in the deck: a stretched NCM arrow glyph (STIX Two's stretched arrow renders
// badly) at a fixed size, with an optional 13pt label above (`top`) and/or below (`bottom`).
#let ncm(body) = { show math.equation: set text(font: "New Computer Modern Math"); body }
#let arrow-glyph(dir, width) = text(size: 17pt, ncm(math.equation(
  math.stretch(if dir == "r" { sym.arrow.r } else { sym.arrow.l }, size: width))))
#let harrow(dir, width, top: none, bottom: none) = {
  let lab(x) = align(center, text(size: 13pt, x))
  let parts = ()
  if top != none { parts.push(lab(top)) }
  parts.push(align(center, arrow-glyph(dir, width)))
  if bottom != none { parts.push(lab(bottom)) }
  stack(spacing: 3pt, ..parts)
}

// Protocol figures (`proto`): fixed-width arrows, label above.
#let to-v(m) = harrow("r", 7em, top: m)
#let to-p(m) = harrow("l", 7em, top: m)

// Diagrams: the same arrows, stretched to fill their grid cell.
#let arrow-r(label) = layout(size => harrow("r", size.width, top: label))
#let arrow-l(label) = layout(size => harrow("l", size.width, top: label))
// Request/response pair between a left and a right party:
// `req` labels the upper ← arrow (right party to left), `resp` goes under the lower → arrow.
#let exchange(req, resp, gap: 4pt) = layout(size => stack(spacing: gap,
  harrow("l", size.width, top: req),
  harrow("r", size.width, bottom: resp),
))
#let party(name, color: box-slate) = block(
  width: 100%, fill: color, radius: 4pt, inset: (x: 10pt, y: 12pt),
  align(center, text(fill: white, weight: "bold", size: 16pt, name)),
)

// Small bordered "document" box, e.g. a credential travelling along an arrow.
#let card(body, color: box-slate) = box(
  fill: white, stroke: 1.2pt + color, radius: 3pt, inset: (x: 6pt, y: 4pt),
  text(size: 12pt, body),
)

// Grey reference line at the foot of the slide (see refs.typ for `cites`). It is anchored at the *top*
// of the body and pushed down by the body height: a `place(bottom, …)` makes Typst expand the body
// to the whole region, so typstage measures a full slide and switches to its panned canvas, while a
// top-anchored place is invisible to that measurement. The block ends 0.3cm below the body, in the
// bottom margin, as in pudding.
#let body-width = 841.89pt - 2 * margin-x        // canvas width minus the side margins
#let body-height = 473.56pt - 101pt - 28pt       // canvas height minus band-height and bottom margin (see deck)
#let cite-line(body) = context {
  let line = text(size: 9.5pt, fill: muted, body)
  let h = measure(block(width: 94% * body-width, line)).height
  place(top + left, dy: body-height + 0.3cm - h, block(width: 94%, line))
}