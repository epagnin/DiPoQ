#import "template.typ": *

= Code-based Zero Knowledge

== Motivation
#stagger(start: 1)[
- We want signatures!
- Signatures from codes have proven difficult.
- Hash-and-sign does not work for the codes we know: we lose security.
- $=>$ Use Fiat-Shamir on a Zero-Knowledge Protocol (ZKP)!
- We have a look at three ZKP's today.
]

== Stern's Protocol
#side-by-side(split: (1fr, 1.15fr),
  stagger(start: 1)[
- Seminal, proposed by Stern in 1993.
- Many code-based ZKP's built on Stern (up to recently).
- Proves knowledge of $e$ s.t $"wt"(e) = w$ and $e H^top = s$ (SD).
- Create three commitments, two of the openings can be used together to prove the relation.
- The verifier samples $b = 0,1,2$. Reveal two openings, check by the verifier.
- Cheating probability $2/3$, requires many rounds.]
,[
  #proto(
    [Commit to \ $c_1, c_2, c_3$], to-v[$c_1, c_2, c_3$], [],
    [], to-p[$b$], [Sample \ $b <-$ {0, 1, 2}],
    [Open two $c_i$ \ (chosen by $b$)], to-v[openings], [],
    [], [], [Check $e H^top = s$ \ with the openings],
  )
])


== The Aguilar–Gaborit–Schrek Protocol
#stagger(start: 1)[
- Stern is nice, but high communication due to weak soundess.
  - The AGS scheme improves this, reducing cheating probability to $1/2$ (by increasing the challenge space).
  - Proves SD only over quasi-cyclic codes.
  - Consider a block vector $a = (x_1^1, dots, x_k^1, dots, x_1^j, dots, x_k^j)$ of $j$ blocks with $k$ entries each. 
  - Introduce $"Rot"_i^k (a) = (x_(1-i mod k)^1, dots, x_(k - i mod k)^1, dots, x^j_(1-i mod k), dots, x_(k-i mod k)^j)$
]

#align(center, block(width: 60%, align(left)[
  #anim(phase([Setup]))
  #stagger[
  - Fix quasi-cyclic $G in bb(F)_2^(k times n)$ and a commitment scheme $"Com"$.
  - Take "message" $m in bb(F)_2^k$ and error $e in bb(F)_2^n$ such that $"wt"(e) = w$, as witness.
  - Output erroneous codeword $c = m G + e$ as public info.
  ]
]))

== The Aguilar-Gaborit-Schrek Protocol
#let Com = math.sans("Com")
#let GG = $upright(sans(G))$             // generator matrix
#let vb(x) = math.upright(x)  // upright bold vectors
#let rot(x) = $"Rot"_z^k (vb(#x))$
#let rnd = $attach(<-, t: \$)$           // sample uniformly at random
#proto(start: 1, row-gutter: 0.6em,
  [$vb(u) rnd FF_2^k, space sigma rnd S_n$ \ $c_0 <- Com(sigma)$ \ $c_1 <- Com(sigma(vb(u) GG))$],
    to-v[$c_0, c_1$], [],
  [], to-p[$z$], [$z rnd {1, dots, k}$],
  [$c_2 <- Com(sigma(vb(u) GG + rot(e)))$], to-v[$c_2$], [],
  [], to-p[$b$], [$b rnd {0, 1}$],
  [$b = 0: r <- (sigma, vb(u) + rot(m))$ \ $b = 1: r <- (sigma(vb(u) GG), sigma(rot(e)))$],
    to-v[$r$], [],
  [], [], [
    *If $b = 0$:* accept if $c_0 = Com(sigma)$ and \
    #h(1em) $c_2 = Com(sigma((vb(u) + rot(m)) GG + rot(c)))$ \
    *If $b = 1$:* accept if $"wt"(sigma(rot(e))) = w$, \
    #h(1em) $c_1 = Com(sigma(vb(u) GG))$ and \
    #h(1em) $c_2 = Com(sigma(vb(u) GG) + sigma(rot(e)))$
  ],
)#speaker-note[$u$ is a random mask for $m$. Committing to a rotation of the verifier's choosing ensures soundness: without it, the prover could cheat in the $b = 0$ check. If $b = 0$, the verifier checks that the committed vector has the same syndrome as the shifted public key. If $b = 1$, the verifier checks that the same vector is the vector committed in $c_2$ plus an error of weight exactly $w$.]

== A New Hope: Return of the SDitH
#side-by-side(
  [
    #stagger(start: 1, spacing: 0.75em)[
      - A completely different approach: arbitrary soundness error $1/N$.
      - Based on MPCitH: $N$ is the number of parties.
      - The sacrifice is computation complexity.
      - $y = x H^top$ is easy to prove, the difficult part is $"wt"(x) <= w$.
      - Prove $x_i v_i = 0$ using polynomials:
        - Construct $v$ by evaluating a polynomial $Q$ of degree $w$.
        - $v$ has at most $w$ zero coordinates, so $x$ has at most $w$ non-zero coordinates.
    ]
    #v(0.75em, weak: true)
    // After the SDitH box on the right (steps 6–9).
    #stagger(start: 10, spacing: 0.75em)[
      - SDitH signature scheme is NIST candidate, now based on VOLEitH.
    ]
  ],
  [
    #anim(at: 6, phase([SDitH]))
    #stagger(start: 7)[
      - Build polynomials $S,Q,P,F$ that encode the relation $"wt"(x) <= w$ when $S dot Q = P dot F$.
      - Split into additive shares, run MPCitH to check $S dot Q = P dot F$ on random evaluation points $r_j$.
      - Send transcript for all parties except one, the verifier reruns and checks against a hash.
    ]
  ],
)