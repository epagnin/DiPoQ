#import "template.typ": *

#let bit-color = rgb("#2b6cb0")

= Some Examples of Codes

== A Simple Example: Hamming Codes
  #notes[Test]
  // #pause can't reach into `side-by-side` columns, so: `stagger` reveals the list one point per
  // step (the first on entry), and each `anim` takes the next free step after that.
  #side-by-side(stagger(start: 1)[
  - Hamming codes are among the simplest linear codes. 
  - $"Ham"(r,2)$ has length $2^r-1$ and a parity-check matrix where columns are all non-zero vectors of $bb(F)^r_2$.
  - It is a $[2^r-1, 2^r-1-r, 3]$-code, so can correct one-bit error.
  - They are _perfect_: Highest possible rate for this length ($2^r-1$) and minimum distance (3).
  ], [
    #anim[
      #phase([Example]) \
      $"Ham"(3,2)$, a $[7,4,3]$-code.
      $ H = mat(delim: "[",
        0, 0, 0, 1, 1, 1, 1;
        0, 1, 1, 0, 0, 1, 1;
        1, 0, 1, 0, 1, 0, 1;
      ) $
    ]
    #anim[Invented by Richard Hamming in 1950 to correct errors in a punchcard reader!]
  ])

// Generator matrix of a cyclic code: each row is the row above, shifted.
#let gen-band(k: 4, r: 3, cell: 1.5em) = {
  let n = k + r
  grid(columns: (cell,) * n, rows: cell, gutter: 2pt,
    ..range(k).map(i => range(n).map(j => {
      let d = j - i
      if d >= 0 and d <= r {
        box(width: cell, height: cell, fill: bit-color, stroke: 0.6pt + bit-color,
          align(center + horizon, text(size: 0.75em, fill: white, $g_#d$)))
      } else {
        box(width: cell, height: cell, stroke: 0.6pt + luma(200),
          align(center + horizon, text(size: 0.75em, fill: luma(170), $0$)))
      }
    })).flatten())
}

== Cyclic Codes
  #notes[Test]
  #side-by-side(stagger(start: 1)[
  - _Cyclic_ means all cyclic shifts of codewords of a linear code are in the code.
  - Let $R = (bb(F)_q [x]) / ((x^n - 1))$. $C subset bb(F)^n_q$ is a cyclic code iff $C$ is an ideal of $R$.
  - In other words, a cyclic code is fully determined by its _generator polynomial_ $g$: the unique monic polynomial of least degree in $C$.
  - We have that $g | (x^n - 1)$.
  - A very *compact representation*: $G$ and $H$ can be represented by polynomials.
  - *Efficient computation* using polynomial operations.
  ], anim[
    The generator matrix $G$ is a (truncated) circulant matrix.
    #align(center)[$G = $ #box(baseline: 45%, gen-band())]
  ])

// --- Helpers for drawing binary codewords ---------------------------------


// Codeword as a ring of bits: position i is the coefficient of x^i.
#let bit-ring(bits, r: 3.2em, node: 0.85em, center-label: none) = {
  let n = bits.len()
  let size = 2 * (r + node) + 2.4em
  box(width: size, height: size, {
    for (i, b) in bits.enumerate() {
      let a = 90deg - i * 360deg / n
      place(center + horizon, dx: r * calc.cos(a), dy: -r * calc.sin(a),
        circle(radius: node, stroke: 1pt + bit-color,
          fill: if b == 1 { bit-color } else { white },
          align(center + horizon,
            text(fill: if b == 1 { white } else { bit-color }, weight: "bold", str(b)))))
      let lr = r + node + 0.7em
      place(center + horizon, dx: lr * calc.cos(a), dy: -lr * calc.sin(a),
        text(size: 0.65em, fill: luma(110), $x^#i$))
    }
    if center-label != none { place(center + horizon, center-label) }
  })
}

// All cyclic shifts of a codeword, one per row.
#let shift-grid(bits, cell: 1.25em) = {
  let n = bits.len()
  let rows = range(n).map(k => bits.slice(n - k) + bits.slice(0, n - k))
  grid(columns: (auto,) + (cell,) * n, column-gutter: 2pt, row-gutter: 2pt,
    align: horizon,
    ..rows.enumerate().map(((k, row)) => {
      let label = if k == 0 { $g(x)$ } else if k == 1 { $x g(x)$ } else { $x^#k g(x)$ }
      (box(inset: (right: 0.4em), text(size: 0.75em, label)),) + row.map(b =>
        box(width: cell, height: cell, stroke: 0.6pt + bit-color,
          fill: if b == 1 { bit-color } else { white }))
    }).flatten()
  )
}

== Example: A Cyclic Code
  #let g = (1, 1, 0, 1, 0, 0, 0)
  // One point per step (first on entry); the matrix comes with the third point (step 3).
  #stagger(start: 1)[
  - Fix $n = 7$, $g(x) = 1 + x + x^3$ is a unique (irreducible) monic polynomial that divides $x^7 - 1$ that generates a cyclic code.
  - The code is $[7,4,3]$, actually equivalent to $"Ham" (3,2)$!
  // - $g(x) = 1 + x + x^3$ divides $x^7 - 1$ over $bb(F)_2$, so it generates a cyclic $[7,4,3]$-code, equivalent to $"Ham"(3,2)$.
  - Multiplying by $x$ is a cyclic shift: $x^7 = 1$ in $R$, so the last bit wraps around.
  ]
  #v(0.2em)
  #anim(at: 3, block(width: 100%, align(center, grid(columns: (auto), column-gutter: 2em, align: horizon,
    // bit-ring(g, center-label: text(size: 1.1em, fill: bit-color)[↻ $times x$]),
    shift-grid(g, cell: 1.1em)
  ))))
  #notes[x^7 - 1 = (x+1)(x^3+x+1)(x^3+x^2+1) over F_2. Codewords are m(x)g(x) with deg m < 4, so 16 codewords. g = 1101000; multiplying by x shifts every coefficient up one position and x^6 wraps to x^7 = 1.]

== Quasi-Cyclic Codes
  #side-by-side(
    stagger(start: 1)[- A broader class is Quasi-Cyclic (QC) codes: they are "cyclic sometimes".
    - If $n = i a$ for some $a$, the generator matrix is a block matrix of $a times a$ circulant matrices.
    - Can be represented by $i$ polynomials.
    - Tradeoff between *efficiency* (lower $i$) and *unstructuredness* (higher $i$).
    ],
    [
      #phase([Definition: Quasi-Cyclic Codes]) \
      If $a = (a_0, dots, a_(n-1))$, let $"Rot"_i (a) = (a_(n-i), dots, a_(n-1), a_0, dots, a_(n-i-1))$. \ An $[n,k]$-code $cal(C)$ is _quasi-cyclic_ if $"Rot"_i (c) in cal(C)$ for all $c in cal(C)$ and some $i$.
    ],
  )

// Three equal pictures: 1 above 3 on the left, 2 on the right, centred between them.
#let photo-angle(a, b, c, size: 8em, gap: 1em) = {
  let pic(p) = box(width: size, height: size,
    if type(p) == str { image(p, width: 100%, height: 100%, fit: "contain") }
    else { box(width: 100%, height: 100%, stroke: 1pt + luma(180), align(center + horizon, p)) })
  grid(columns: 2, column-gutter: gap, row-gutter: gap, align: center + horizon,
    pic(a), grid.cell(rowspan: 2, pic(b)),
    pic(c),
  )
}

== A Practical Example: Reed-Solomon Codes
  #notes[Maximum Distance Separable I.e the highest possible distance for these parameters and thus the best EC-capabilities.]
  #side-by-side(
    stagger(start: 1)[
      - A Reed-Solomon code over $bb(F)_q$ with designed distance $delta$ is a $[q-1, q - delta, delta]$-code, and it is MDS (!)
  - Complete control over the number of correctable errors through $delta$.
  - Generated by $g(x) = (x - alpha^b)(x - alpha^(b + 1)) dots (x - alpha^(b + delta - 2))$, where $alpha$ is a primitive element of $bb(F)_q$ and $b >= 0$, so cyclic!
  - Used everywhere: CD/DVD, QR/Aztec, pictures from Voyager...
  - but also in crypto, as we will see.
    ],
    [
      #align(center, photo-angle("slide-imgs/cd.png", "slide-imgs/qr.png", "slide-imgs/voyager.png"))
    ]
  )