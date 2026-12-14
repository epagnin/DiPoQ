#import "template.typ": *

= Intro: Coding Theory

// Duration: 25 mins
// Content (follows `sem2-codes/main.pdf` but skips the section "Bounds on Codes"):
// 1. Codes and Communication Channels (use the same tikzpicture figure as in the pdf depicting a channel encoder)
// 2. Hamming Distance and Error Detection/Correction (Takeaway: Computing error detection/correction capability relies on computing the distance)
// 3. Linear Codes.
//  3.1 Finite Fields and Vector Spaces over Finite Fields (Takeaway: Recipe for building linear codes.
//      For `q = p^m` where `p` is prime, first find an irreducible polynomial f(x) of degree `m` over `Z_p[x]`, second, build the field F_q = Z_p[x]/f(x),
//      third, build the vector space `F_q^n`, fourth, a linear code is a subspace `C\subset F_q^n`. Include simple example)
//  3.2 Weight and distance (Takeaway: for a linear code one has to inspect q^k - 1 weights instead of all pairwise distances (what is this number?))
//  3.3 Generator and parity-check matrices (Takeaway: how to compute the distance of a linear code from its parity-check matrix)
//  3.4 Standard Form and equivalence (Takeaway: If generator matrix is in standar form then finding the parity-check one is easy)
//  3.5 Syndrome Decoding (Compact version of slides in `Coding-Theory/4MA424-5-Encoding and decoding using linear codesFil.pdf`, i.e.,
//      Encoding with a Linear Code, Cosets, Coset leader, Syndrome decoding. Use the example in slide 23 of `Coding-Theory/4MA424-5-Encoding and decoding using linear codesFil.pdf`)

// --- Helpers for this section ---------------------------------------------
// Boxed headings in the style of examples.typ: definitions teal, theorems lilac.
// Block-level, so that consecutive boxes and the text after them start on their own line.
#let boxed(head, body) = block(width: 100%, above: 0.9em, below: 0.9em)[#head \ #body]
#let defn(title, body) = boxed(phase([Definition: #title]), body)
#let thm(body, title: [Theorem]) = boxed(phase(title, color: box-lilac), body)
#let ex(body, title: [Example]) = boxed(phase(title), body)
#let proof(body) = boxed(phase([Proof], color: box-slate), body)
#let takeaway(body) = block(width: 100%, above: 0.9em, below: 0.9em, callout[*Takeaway.* #body])

// The channel figure of the report: message → encoder → channel (noise from above) → decoder → receiver.
#let chan-box(body, width: auto) = box(width: width, stroke: 1pt + box-slate, radius: 4pt,
  inset: (x: 10pt, y: 6pt), align(center, text(size: 14pt, body)))
#let channel-figure = align(center, block(width: 88%, grid(
  columns: (auto, 1fr, auto, 1fr, auto, 1fr, auto, 1fr, auto),
  column-gutter: 8pt, row-gutter: 2pt, align: center + horizon,
  [], [], [], [], [#text(size: 13pt, fill: muted)[noise] \ #text(size: 13pt, fill: muted, $arrow.b$)], [], [], [], [],
  chan-box[message], arrow-r(none), chan-box[channel \ encoder], arrow-r(none),
  chan-box(width: 90pt)[channel], arrow-r(none), chan-box[channel \ decoder], arrow-r(none),
  chan-box[receiver],
)))

// Two codewords at distance ≥ 2v + 1: their balls of radius v do not meet.
#let balls = {
  let R = 36pt
  let D = 104pt
  let cx = 24pt + R
  let cy = R + 6pt
  box(width: 2 * R + D + 60pt, height: 2 * R + 34pt, {
    place(dx: cx - R, dy: cy - R, circle(radius: R, stroke: 1pt + box-teal, fill: box-teal.lighten(75%)))
    place(dx: cx + D - R, dy: cy - R, circle(radius: R, stroke: 1pt + box-lilac, fill: box-lilac.lighten(70%)))
    place(dx: cx, dy: cy, line(length: D, stroke: (paint: muted, thickness: 0.8pt, dash: "dashed")))
    place(dx: cx, dy: cy - R, line(angle: 90deg, length: R, stroke: 0.8pt + muted))
    place(dx: cx + 4pt, dy: cy - R / 2 - 9pt, text(size: 13pt, $v$))
    place(dx: cx - 2.5pt, dy: cy - 2.5pt, circle(radius: 2.5pt, fill: black))
    place(dx: cx + D - 2.5pt, dy: cy - 2.5pt, circle(radius: 2.5pt, fill: black))
    place(dx: cx - 14pt, dy: cy + 1pt, text(size: 13pt, $c$))
    place(dx: cx + D + 5pt, dy: cy + 1pt, text(size: 13pt, $c'$))
    place(dx: cx + D / 2 - 42pt, dy: cy + R + 8pt, text(size: 13pt, $d(c, c') >= 2v + 1$))
  })
}

// --- Slides -----------------------------------------------------------------

== Codes and Communication Channels
#channel-figure
#v(0.2em)
An _encoder_ adds redundancy to the message; after the noisy channel, a _decoder_ tries to recover what was sent. We want a high rate *and* to correct many errors, and the two conflict.
#pause
#defn[Codes][
  Let $A$ be an _alphabet_ with $q >= 2$ symbols.
  - A _word_ of length $n$ is a string $w = w_1 w_2 dots.c w_n$, i.e. a vector in $A^n$.
  - A _$q$-ary code_ of length $n$ is a non-empty subset $C subset.eq A^n$. Its elements are _codewords_, $M = |C|$ is its _size_, and $C$ is an _$(n, M)$-code_ with _rate_ $R(C) = 1/n log_q M$.
]
#pause
#ex[$C = {0001, 2111, 2122, 1001, 0022}$ is a ternary $(4, 5)$-code with rate $1/4 log_3 5 approx 0.37$.]
#notes[Shannon (1948): reliable communication is possible at every rate below the channel capacity, but the proof is not constructive. Coding theory looks for explicit codes with efficient encoders and decoders.]

== Hamming Distance
#side-by-side(split: (1.2fr, 1fr), align: top, [
  #defn[Hamming distance][
    For $x, y in A^n$, $d(x, y) = |{i : x_i != y_i}|$ is the number of positions in which they differ.
  ]
  #anim(at: 3)[
    $d$ is a _metric_ on $A^n$; in particular $d(x, z) <= d(x, y) + d(y, z)$. \
    _Nearest-neighbour decoding_: decode a received word to a closest codeword.
  ]
  #anim(at: 4)[
    #defn[Minimum distance][
      $d(C) = min{d(x, y) : x, y in C, x != y}$. An $(n, M)$-code with minimum distance $d$ is an _$(n, M, d)$-code_.
    ]
  ]
], [
  #anim(at: 2)[#ex[$d(01234, 11210) = 3$ over $A = {0, 1, 2, 3, 4}$.]]
  #v(0.6em)
  #anim(at: 5)[#ex[
    $C_1 = {000, 011, 101, 110}$ is a $(3, 4, 2)$-code. 
    \ $C_2 = {000000, 010101, 101010, 111111}$ is a $(6, 4, 3)$-code.
  ]]
])

== Error Detection and Correction
#defn[Error detection and correction][
  A code $C$ is _$u$-error-detecting_ if changing between $1$ and $u$ symbols of a codeword never gives another codeword, and _$v$-error-correcting_ if nearest-neighbour decoding returns the sent codeword whenever at most $v$ symbols were corrupted.
]
#pause
#side-by-side(split: (1.3fr, 1fr), [
  #thm[
    $C$ is $u$-error-detecting iff $d(C) >= u + 1$, and $v$-error-correcting iff $d(C) >= 2v + 1$.
  ]
  So a code with minimum distance $d$ detects $d - 1$ and corrects $floor((d - 1) \/ 2)$ errors.
], balls)
#pause
#ex[$C_2$ ($d = 3$) detects $2$ errors and corrects $1$; $C_1$ ($d = 2$) detects $1$ error and corrects none.]
#pause
#takeaway[What a code can detect and correct is decided by $d(C)$, so computing $d(C)$ is the central task. For an arbitrary $(n, M)$-code this means $binom(M, 2)$ pairwise distances.]
#notes[Correction: if at most v errors occur, the received word is within distance v of the sent codeword and, by the triangle inequality, at distance at least v + 1 from every other codeword. The balls of radius v around codewords are disjoint.]

== Finite Fields
From now on the alphabet is a _finite field_ $bb(F)_q$. One exists iff $q = p^m$ for a prime $p$, and it is unique up to isomorphism. A recipe for linear codes:
#side-by-side(split: (1.25fr, 1fr), align: top, stagger(start: 1)[
  + Take $ZZ_p = {0, 1, dots, p - 1}$ with arithmetic modulo $p$: a field iff $p$ is prime.
  + Find an _irreducible_ $f(x) in ZZ_p [x]$ of degree $m$: one that is not a product of polynomials of lower degree.
  + Set $bb(F)_q = ZZ_p [x] \/ (f(x))$, the polynomials of degree $< m$ with arithmetic modulo $f$. Writing $alpha$ for $x$: $bb(F)_q = {a_0 + a_1 alpha + dots + a_(m-1) alpha^(m-1)}$ with $f(alpha) = 0$.
  + $bb(F)_q^n$ is a vector space over $bb(F)_q$. A _linear code_ will be a subspace $C subset.eq bb(F)_q^n$.
], anim(at: 5)[#ex(title: [Example: $bb(F)_4$])[
  $q = 4 = 2^2$. $f(x) = x^2 + x + 1$ has no root in $ZZ_2$, so it is irreducible. \
  $bb(F)_4 = {0, 1, alpha, alpha + 1}$ with $alpha^2 = alpha + 1$; e.g. $alpha (alpha + 1) = alpha^2 + alpha = 1$. \
  $alpha$ is _primitive_: $bb(F)_4^* = {alpha, alpha^2, alpha^3} = {alpha, alpha + 1, 1}$.
]])
#notes[Every finite field has a primitive element: the multiplicative group is cyclic. Reed–Solomon codes (later) are built from one.]

== Linear Codes
#defn[Linear code][
  A _linear code_ of length $n$ over $bb(F)_q$ is a subspace $C subset.eq bb(F)_q^n$. If $dim C = k$ it is an _$[n, k]$-code_, and an _$[n, k, d]$-code_ if moreover $d(C) = d$. Its _dual code_ $C^perp = {v in bb(F)_q^n : v dot c = 0 "for all" c in C}$ is an $[n, n - k]$-code.
]
- Square brackets always mean linear: an $[n, k, d]$-code is an $(n, q^k, d)$-code with rate $k \/ n$.
- $C^perp$ is the null space of any matrix whose rows span $C$, so $dim C + dim C^perp = n$ and $(C^perp)^perp = C$.
#pause
#ex[
  - $C_1$ and $C_2$ are binary $[3, 2, 2]$- and $[6, 2, 3]$-codes, and $C_1^perp = {000, 111}$.
  - ${000, 121, 212} subset.eq bb(F)_3^3$ is linear, but ${0000, 1010, 0202, 1212}$ is not: $1010 + 1010 = 2020$ is missing.
  - Over $bb(F)_4$, ${lambda (1, alpha, alpha + 1) : lambda in bb(F)_4} = {000, (1, alpha, alpha + 1), (alpha, alpha + 1, 1), (alpha + 1, 1, alpha)}$ is a $[3, 1, 3]$-code.
]

== Weight and Distance
#defn[Hamming weight][
  $"wt"(x) = |{i : x_i != 0}| = d(x, 0)$. The _minimum weight_ of $C$ is $"wt"(C) = min{"wt"(c) : c in C, c != 0}$.
]
#pause
#thm[If $C$ is linear, then $d(C) = "wt"(C)$.]
#proof[
  If $d(x, y) = d(C)$ with $x != y$, then $x - y in C without {0}$, so $d(C) = "wt"(x - y) >= "wt"(C)$. Conversely, if $"wt"(x) = "wt"(C)$, then $"wt"(C) = d(x, 0) >= d(C)$ since $0 in C$.
]
#pause
#takeaway[For a linear $[n, k]$-code, inspect the $q^k - 1$ weights of the non-zero codewords instead of all pairwise distances. How many pairs are there?]
#pause
#ex[$binom(q^k, 2) = q^k (q^k - 1) \/ 2$ pairs, about $q^k \/ 2$ times more. $C_2$ has non-zero weights $3, 3, 6$, so $d(C_2) = 3$: three weights instead of six distances. Linearity is needed: ${000, 011, 110, 111}$ has $"wt" = 2$ but $d = 1$.]

== Generator and Parity-Check Matrices
#defn[Generator and parity-check matrix][
  Let $C$ be an $[n, k]$-code. A _generator matrix_ of $C$ is a $k times n$ matrix $G$ whose rows form a basis of $C$. 
]
#pause
A _parity-check matrix_ of $C$ is an $(n - k) times n$ matrix $H$ that is a generator matrix of $C^perp$.
#pause
$ C = {u G : u in bb(F)_q^k} = {v in bb(F)_q^n : v H^top = 0}, quad "and" quad G H^top = O. $
#pause
#side-by-side(split: (1.25fr, 1fr), align: top, [
  #thm[$d(C) >= d$ iff every $d - 1$ columns of $H$ are linearly independent. So $d(C)$ is the smallest number of linearly dependent columns of $H$.]
  Why: if $h_1, dots, h_n$ are the columns of $H$, then $c H^top = sum_i c_i h_i^top$, so a codeword of weight $w$ is a vanishing combination of $w$ columns.
], anim(at: 3)[#ex[
  $ H = mat(delim: "[", 1, 0, 0, 1, 0, 1; 1, 1, 0, 0, 1, 1; 0, 1, 1, 1, 0, 1; 0, 0, 1, 0, 1, 0) $
  Columns distinct and non-zero $=>$ $d(C) >= 3$. \
  $h_2 + h_3 + h_5 = 0$ $=>$ $d(C) = 3$.
]])
#notes[Image of G, kernel of H. In the example C is a binary [6, 2, 3]-code.]

== Standard Form and Equivalence
#side-by-side(split: (1.3fr, 1fr), align: top, [
  #defn[Standard form][$G = (I_k | X)$ and $H = (Y | I_(n-k))$ are in _standard form_.]
  #anim(at: 2)[
    #thm[If $G = (I_k | X)$ generates $C$, then $H = (-X^top | I_(n-k))$ is a parity-check matrix of $C$.]
    Its rows are independent, and $H G^top = -X^top + X^top = O$.
  ]
], anim(at: 3)[#ex[Over $bb(F)_5$,
  $ G = mat(delim: "[", 1, 0, 0, 2, 4; 0, 1, 0, 3, 2; 0, 0, 1, 0, 1) "gives" H = mat(delim: "[", 3, 2, 0, 1, 0; 1, 3, 4, 0, 1). $
]])
#pause
- Not every code has a generator matrix in standard form (${000, 001, 100, 101}$ has none), but every linear code is _equivalent_ to one that has: permute the coordinates, or multiply a coordinate by a non-zero scalar. Both preserve all distances.
- Recipe: row-reduce $G$ to reduced row echelon form, then move the pivot columns to the front: $U G P = (I_k | X)$.
#pause
#takeaway[With $G = (I_k | X)$ the parity-check matrix comes for free, and encoding is _systematic_: $u G = (u | u X)$ carries the message $u$ in its first $k$ digits.]

== Cosets and Nearest-Neighbour Decoding
#side-by-side(split: (1.15fr, 1fr), align: top, [
  - Encode a message $u in bb(F)_q^k$ as $u G in C$: $q^k$ messages, $n - k$ check digits. Send $v in C$, receive $w = v + e$ with _error pattern_ $e$.
  #anim(at: 2)[#defn[Coset, coset leader][
    The _coset_ of $u in bb(F)_q^n$ is $C + u = {c + u : c in C}$. Cosets partition $bb(F)_q^n$ into $q^(n-k)$ sets of size $q^k$, and $C + u = C + v$ iff $u - v in C$. A _coset leader_ is a word of least weight in its coset.
  ]]
  #anim(at: 4)[Since $w - e = v in C$, the received $w$ and the error $e$ lie in the *same coset*. Nearest-neighbour decoding: subtract a leader of $C + w$ from $w$.]
], [
  #anim(at: 3)[#ex[$G = mat(delim: "[", 1, 0, 0, 1; 0, 1, 1, 1)$ generates the binary $[4, 2]$-code $C = {0000, 0111, 1001, 1110}$; e.g. $01 arrow.r.bar 0111$. The cosets, leaders underlined:
    $ C + 0000 &= {underline(0000), 0111, 1001, 1110} \
      C + 0001 &= {underline(0001), 0110, underline(1000), 1111} \
      C + 0010 &= {underline(0010), 0101, 1011, 1100} \
      C + 0100 &= {underline(0100), 0011, 1101, 1010} $
  ]]
  #anim(at: 5)[Receive $w = 1101 in C + 0100$: decode as $v = 1101 - 0100 = 1001$.]
])
#notes[C + 0001 has two leaders: complete decoding picks one, incomplete decoding asks for retransmission. Searching all cosets for w is slow; syndromes fix that.]

== Syndrome Decoding
#side-by-side(split: (1.2fr, 1fr), align: top, [
  #defn[Syndrome][For a parity-check matrix $H$ of $C$ and $w in bb(F)_q^n$, the _syndrome_ of $w$ is $S(w) = w H^top in bb(F)_q^(n-k)$.]
  #anim(at: 2)[
    - $S$ is linear and $S(w) = 0$ iff $w in C$, so $S(u) = S(v)$ iff $C + u = C + v$: the $q^(n-k)$ syndromes label the cosets.
    - A _syndrome look-up table_ lists every coset leader with its syndrome.
  ]
  #anim(at: 3)[
    #phase([Syndrome decoding of a received word $w$], color: box-lilac)
    + Compute $S(w) = w H^top$.
    + Look up the leader $e$ with $S(e) = S(w)$.
    + Decode $w$ as $v = w - e$.
  ]
], [
  #anim(at: 4)[#ex[$G = (I_2 | X)$, so $H = (-X^top | I_2) = mat(delim: "[", 0, 1, 1, 0; 1, 1, 0, 1)$ and
    #align(center, table(columns: 5, align: center,
      [leader], $0000$, $0001$, $0010$, $0100$,
      [syndrome], $00$, $01$, $10$, $11$))
    ($1000$ also leads $C + 0001$; incomplete decoding marks that row with $*$.)
  ]]
  #anim(at: 5)[Receive $w = 1101$: $S(w) = h_1 + h_2 + h_4 = 11$, the leader is $0100$, so $v = 1001$.]
])
#notes[Same decoding as on the previous slide, but the coset is found by a matrix-vector product and one table look-up instead of a search.]

== Decoding: Easy or Hard?
#stagger(start: 1)[
  - The look-up table has $q^(n-k)$ rows: syndrome decoding of a general linear code takes exponential time or space. For the lengths cryptography needs ($n - k$ in the thousands) it is hopeless.
  - *Structured* codes (Hamming, cyclic, Reed–Solomon, …) come with fast decoders: see _Some Examples of Codes_.
  - For a *random* linear code nothing much better than brute force is known. Decoding is believed to be hard (more in the next section: _Hardness_).
]
#anim[#takeaway[Code-based cryptography lives in this gap. The legitimate party holds a trapdoor, a structured code or a sparse secret, that makes decoding easy, while everyone else faces a random-looking code.]]
