#import "template.typ": *

#section-slide([Some Examples of Codes])

#slide(title: [A Simple Example: Hamming Codes])[
  #cols([
  - Hamming codes are among the simplest linear codes.
  - $"Ham"(r,2)$ has length $2^r-1$ and a parity-check matrix where columns are all non-zero vectors of $bb(F)^r_2$.
  - It is a $[2^r-1, 2^r-1-r, 3]$-code, so can correct one-bit error.
  - They are _perfect_: Highest possible rate for this length ($2^r-1$) and minimum distance (3).
  #notes[Test]],[
    #phase([Example]) \
    $"Ham"(3,2)$, a $[7,4,3]$-code.
    $ H = mat(delim: "[",
      0, 0, 0, 1, 1, 1, 1;
      0, 1, 1, 0, 0, 1, 1;
      1, 0, 1, 0, 1, 0, 1;
    ) $ \
    Invented by Richard Hamming in 1950 to correct errors in a punchcard reader!
  ])
]

#slide(title: [Cyclic Codes])[
  - _Cyclic_ means all cyclic shifts of codewords of a linear code are in the code.
  - Let $R = bb(F)_q[x] / ((x^n - 1))$. $C subset bb(F)^n_q$ is a cyclic code iff $C$ is an ideal of $R$.
  - In other words, a cyclic code is fully determined by it's _generator polynomial_: the unique monic polynomial of least degree in $C$.
  - A very *compact representation*: $G$ and $H$ can be represented by polynomials.
  - *Efficient computation* using polynomial operations.
  #notes[Test]
]

// --- Helpers for drawing binary codewords ---------------------------------
#let bit-color = rgb("#2b6cb0")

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

#slide(title: [Example: Hamming Codes Are Cyclic])[
  #let g = (1, 1, 0, 1, 0, 0, 0)
  - $g(x) = 1 + x + x^3$ divides $x^7 - 1$ over $bb(F)_2$, so it generates a cyclic $[7,4,3]$-code, equivalent to $"Ham"(3,2)$.
  - Multiplying by $x$ is a cyclic shift: $x^7 = 1$ in $R$, so the last bit wraps around.
  #v(0.2em)
  #align(center, grid(columns: (auto, auto, 9em), column-gutter: 2em, align: horizon,
    bit-ring(g, center-label: text(size: 1.1em, fill: bit-color)[↻ $times x$]),
    shift-grid(g, cell: 1.1em),
    text(size: 0.85em)[Every shift is again a codeword. These are exactly the 7 codewords of weight 3.],
  ))
  #notes[x^7 - 1 = (x+1)(x^3+x+1)(x^3+x^2+1) over F_2. Codewords are m(x)g(x) with deg m < 4, so 16 codewords. g = 1101000; multiplying by x shifts every coefficient up one position and x^6 wraps to x^7 = 1.]
]

#slide(title: [Quasi-Cyclic Codes])[

]

#slide(title: [A Practical Example: Reed-Solomon Codes])[

]