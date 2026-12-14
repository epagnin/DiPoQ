#import "template.typ": *

= Hardness

== Syndrome Decoding Problem
 #side-by-side(
    stagger(start: 1)[
      - SD believed to be hard on average, shown NP-complete.
      - Has held up against decades of cryptanalysis.
      - Equivalent to general decoding: finding the closest codeword given a word.
      - Decision variant exists: distinguish $(H, e H^top)$, where $e$ is uniformly random and $"wt"(e) = u$, from $(H, s')$ with $s'$ uniformly random.
    ],
    [
      #phase([Definition: Syndrome Decoding Problem (SD)]) \
      Given a random parity-check matrix $H$, a syndrome $s$ and a weight $u$, find a word $e$ such that $e H^top = s$ and $"wt"(e) <= u$.
    ],
  )

== Information Set Decoding
#stagger(start: 1)[
- The most popular algorithm for solving SD (and thus setting parameters) uses _information sets_: sets of indices of $G$ which completely define a linear code.#speaker-note[I.e. the columns of $G$ that are linearly independent]
- Still has exponential complexity $2^(c n)$, where $c approx 0.1$.
]

#align(center, block(width: 60%, align(left)[
  #anim(phase([Information Set Decoding]))
  #stagger[
  + Pick a random *information set* $I$.
  + Use Gaussian elimination to put $H$ in *systematic form* on the complement $I^C$ using an invertible matrix $U$.
  + *Guess* the error on $I$: iterate through $e_I = x in bb(F)^k$ with $"wt"(x) <= p$.#speaker-note[We iterate through all parts $x$ on the information set that have wt lt p, and hope that there is some that also satisfies wt e lt u.]
  + *Solve* for the rest: the error on $I^C$ is then fixed, $e_(I^C) = s U^T - x A^T$.
  + If $"wt"(e) <= u$, *output* $e$. Otherwise, go back to step 1 with a new $I$.
  ]
]))

== Hardness of Decoding
#stagger(start: 1)[
  - The look-up table method discussed has $q^(n-k)$ rows, grows quickly.
  - *Structured* codes come with fast decoders.
  - For a *random* linear code ISD is the best known algorithm.
  - Another assumption: the structure can be hidden so that it's indistinguishable from a random code.
]