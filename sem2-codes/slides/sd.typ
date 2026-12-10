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
- The most popular algorithm for solving SD (and thus setting parameters) uses _information sets_: sets of indices which completely define a linear code.
- Still has exponential complexity $2^(e n)$, where $e approx 0.1$.
]

#align(center, block(width: 60%, align(left)[
  #anim(phase([Information Set Decoding]))
  #stagger[
  + Pick a random *information set* $I$.
  + Use Gaussian elimination to put $H$ in *systematic form* on the complement $I^C$.
  + *Guess* the error on $I$: try every $x$ with $"wt"(x) <= p$.
  + *Solve* for the rest: the error on $I^C$ is then fixed, $e_(I^C) = s' - x A^T$.
  + If $"wt"(e) <= u$, *output* $e$. Otherwise, go back to step 1 with a new $I$.
  ]
]))


