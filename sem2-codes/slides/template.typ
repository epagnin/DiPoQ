// Slide template matching the look of pudding.key (Chalmers purple theme).
// Compile:            typst compile slides.typ
// With speaker notes: typst compile slides.typ --input notes=true
// Live preview:       typst watch slides.typ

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

#let show-notes = sys.inputs.at("notes", default: "false") == "true"

#let margin-x = 42pt
#let band-h = 32pt

// Filled in by `deck` so every slide header can show the talk title.
#let header-title = state("header-title", "")

#let deck(title: "", short-title: none, author: "", body) = {
  set document(title: title, author: author)
  set page(
    paper: "presentation-16-9",
    margin: (x: margin-x, top: band-h + 22pt, bottom: 28pt),
    footer: context {
      let n = counter(page).get().first()
      if n > 1 {
        set text(size: 7pt, fill: muted)
        align(right, str(n))
      }
    },
    footer-descent: 40%,
  )
  set text(size: 17pt, fill: black, font: ("Helvetica Neue", "Helvetica", "Arial"))
  show math.equation: set text(font: ("STIX Two Math", "New Computer Modern Math"))
  set par(leading: 0.6em)
  set list(marker: ([•], [•], [–]), indent: 0.4em, body-indent: 0.5em, spacing: 0.75em)
  set enum(indent: 0.4em, spacing: 0.75em)
  set table(stroke: 0.6pt + box-teal)
  // Footnotes: small grey notes at the bottom of the slide, styled like the reference line.
  // (Helvetica Neue has no superscript digits, so draw the marker as a scaled-down number.)
  set super(typographic: false, size: 0.6em, baseline: -0.5em)
  set footnote.entry(separator: none, clearance: 0.5em, gap: 0.3em, indent: 0pt)
  show footnote.entry: set text(size: 9.5pt, fill: muted)
  header-title.update(if short-title != none { short-title } else { title })
  body
}

// Purple band across the top with the talk title, as in pudding.
#let band = context place(top + left, block(
  width: 100%, height: band-h, fill: purple, inset: (x: margin-x),
  align(horizon, text(size: 9.5pt, weight: "bold", fill: white, header-title.get())),
))

// Grey + teal underline below slide titles.
#let title-rule = stack(
  dir: ltr,
  rect(width: 77pt, height: 3pt, fill: rule-gray, stroke: none),
  rect(width: 68pt, height: 3pt, fill: teal, stroke: none),
)

// A regular content slide.
#let slide(title: none, body) = page(background: band)[
  #counter(footnote).update(0) // footnotes restart at 1 on every slide
  #if title != none {
    block(below: 12pt, text(size: 25pt, weight: "bold", fill: purple, title))
    block(below: 20pt, title-rule)
  }
  #body
]

// Title slide: beige band, big purple title, logos, date.
#let title-slide(
  title: "",
  subtitle: none,
  name: "Emil Babayev & Adrian Perez Keilty",
  affiliation: [Chalmers CryptoTeam • Department of Computer Science and Engineering],
  authors: none, // optional line of co-authors / "joint work with"
  venue: none,
  date: datetime.today().display("[day padding:none] [month repr:long] [year]"),
  logo: "CCT-logo.svg",
  logo2: "CCT-logo.svg",
) = page(
  margin: 0pt,
  footer: none,
  background: {
    place(top + left, rect(width: 100%, height: 51%, fill: beige, stroke: none))
    place(top + left, dx: 16pt, dy: 421pt, line(length: 810pt, stroke: 1pt + black))
  },
)[
  // Title, bottom-aligned inside the beige band
  #place(top + left, dx: margin-x, block(width: 760pt, height: 226pt, align(bottom)[
    #text(size: 40pt, weight: "bold", fill: purple, title)
    #if subtitle != none { v(-6pt); text(size: 17pt, fill: purple.darken(15%), subtitle) }
  ]))
  // Name, affiliation, co-authors
  #place(top + left, dx: margin-x, dy: 252pt, block(width: 520pt)[
    #text(size: 18pt, name)
    #v(-4pt)
    #text(size: 13.5pt, affiliation)
    #if authors != none { v(2pt); text(size: 12pt, fill: muted, authors) }
    #if venue != none { v(-2pt); text(size: 12pt, fill: muted, venue) }
  ])
  #if logo != none { place(top + right, dx: -margin-x + 10pt, dy: 356pt, image(logo, width: 190pt)) }
  #place(top + left, dx: margin-x, dy: 448pt, text(size: 11pt, weight: "bold", date))
  #if logo2 != none { place(top + right, dx: -margin-x + 10pt, dy: 428pt, image(logo2, height: 40pt)) }
]

// Deep-purple slide with centred white text (parts, questions, takeaways).
#let section-slide(title, subtitle: none, body: none) = page(
  fill: deep-purple,
  footer: context {
    set text(size: 7pt, fill: white)
    align(right, str(counter(page).get().first()))
  },
)[
  #set text(fill: white)
  #set align(center + horizon)
  #text(size: 26pt, title)
  #if subtitle != none { v(0.3em); text(size: 20pt, style: "italic", subtitle) }
  #if body != none { v(0.8em); body }
]

// Hidden unless compiled with --input notes=true.
#let notes(body) = if show-notes {
  place(bottom, dy: 0.2cm, block(
    width: 100%, fill: rgb("#fff8dc"), stroke: 0.5pt + luma(180), inset: 8pt, radius: 3pt,
    text(size: 10pt, fill: black, [*Notes:* ] + body),
  ))
}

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
#let phase(body, color: box-teal) = box(
  fill: color, inset: (x: 8pt, y: 5pt), radius: 2pt,
  text(fill: white, size: 13pt, weight: "medium", body),
)

#let cols(..items, gutter: 2em) = grid(
  columns: (1fr,) * items.pos().len(), gutter: gutter, ..items,
)

// Two-party protocol figure: rows are (prover, arrow, verifier) triples.
// Non-empty prover cells are drawn as teal boxes, verifier cells as lilac.
#let proto(p: "Prover", v: "Verifier", ..rows) = {
  let cells = rows.pos().enumerate().map(((i, c)) => {
    let empty = c == [] or c == none or c == ""
    if empty { [] }
    else if calc.rem(i, 3) == 0 { phase(c, color: box-teal) }
    else if calc.rem(i, 3) == 2 { phase(c, color: box-lilac) }
    else { c }
  })
  align(center, grid(
    columns: (auto, 8em, auto), column-gutter: 1.2em, row-gutter: 0.5em,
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

#let cite-line(body) = place(bottom + left, dy: 0.3cm, block(width: 94%, text(size: 9.5pt, fill: muted, body)))