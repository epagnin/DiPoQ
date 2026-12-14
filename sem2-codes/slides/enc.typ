#import "template.typ": *
#import "refs.typ": src, cites  // [KEY] markers and the reference line at the foot of a slide

= Code-based Encryption

// Duration: ~25 mins
// Content follows `sem2-codes/main.pdf`, Section "Encryption from Codes", without the Niederreiter variant and BIKE:
// 1. Encryption from codes: the two blueprints (hide the code vs. public code + sparse secret)
// 2. McEliece: the scheme revealed step by step, toy example with Ham(3,2), security, Classic McEliece and parameters
// 3. HQC: setting, the scheme revealed step by step, toy example with the repetition code, security, hardness and KEM,
//    instantiation and parameters
// 4. Summary: McEliece vs. HQC

// References: `#cites(...)` is placed at the foot of the slide and goes first in the slide body, so that
// it is visible from the first step (anything after a #pause only appears at that step).

// --- Helpers (the same as in intro.typ; every included file has its own scope) -------------
#let boxed(head, body) = block(width: 100%, above: 0.9em, below: 0.9em)[#head \ #body]
#let defn(title, body) = boxed(phase([Definition: #title]), body)
#let thm(body, title: [Theorem]) = boxed(phase(title, color: box-lilac), body)
#let ex(body, title: [Example]) = boxed(phase(title), body)
#let takeaway(body) = block(width: 100%, above: 0.9em, below: 0.9em, callout[*Takeaway.* #body])

// Notation
#let rnd = $attach(<-, t: \$)$          // sample uniformly at random (as in zk.typ)
#let lab(x) = text(weight: "bold", x)   // name of a step inside a protocol box

// Binary words as rows of cells, position i under X^i (same look as the cyclic-code slides).
#let bit-color = rgb("#2b6cb0")
#let bits-table(..rows, cell: 1.1em) = {
  let rows = rows.pos()
  let n = rows.at(0).at(1).len()
  grid(columns: (auto,) + (cell,) * n, column-gutter: 2pt, row-gutter: 3pt, align: center + horizon,
    [], ..range(n).map(i => text(size: 0.6em, fill: muted, $X^#i$)),
    ..rows.map(((label, bits)) => (
      box(inset: (right: 0.6em), text(size: 0.85em, label)),
      ..bits.map(b => box(width: cell, height: cell, stroke: 0.6pt + bit-color,
        fill: if b == 1 { bit-color } else { white },
        align(center + horizon, text(size: 0.65em, fill: if b == 1 { white } else { bit-color }, str(b))))),
    )).flatten(),
  )
}

// --- Slides ---------------------------------------------------------------------------------

== Encryption from Codes
#cites("McE78", "Ale03", "ABD+18", "NIST25")
#stagger(start: 1)[
  - Goal: public-key encryption, in practice a KEM, whose security rests on the hardness of decoding (SD, from section _Hardness_).
  - Common shape: *ciphertext = codeword + error* and *decryption = decoding*. The receiver holds a trapdoor that makes decoding easy; everyone else faces a random-looking code.
]
#anim[
  #grid(columns: (1fr, 1fr), column-gutter: 1.2em,
    [#phase([Blueprint 1: hide the code]) \
     Publish a disguised generator matrix of a code with an efficient decoder. The decoder is the trapdoor. Needs: the disguise must look random. _McEliece (1978)_ #src("McE78").],
    [#phase([Blueprint 2: public code, sparse secret], color: box-lilac) \
     The decodable code is public. The error added is too large to decode, but a sparse secret cancels most of it. Needs: only (quasi-cyclic) SD. _Alekhnovich (2003), HQC (2017)_ #src("Ale03", "ABD+18").],
  )
]
#anim[
  - NIST: Classic McEliece was a finalist, BIKE and HQC alternates. In March 2025 NIST selected HQC as its second post-quantum KEM, next to the lattice-based ML-KEM #src("NIST25").
]
#notes[Recall the takeaway of the intro: code-based crypto lives in the gap between easy decoding of structured codes and hard decoding of random codes. BIKE (QC-MDPC) is the third candidate; it is in the report but not in the talk.]

== The McEliece Cryptosystem
#cites("McE78")
#proto(p: "Sender", v: "Receiver", start: 1, row-gutter: 0.6em,
  [], [], [#lab[KeyGen: pick a decodable code] \
    an $[n, k]$-code $C$ with generator matrix $G$ and \
    a decoder $C."Decode"$ that corrects $t$ errors],
  [], [], [#lab[KeyGen: hide it] \
    $U rnd "GL"_k (FF_2)$, $P rnd$ permutation matrices \
    $G_"pub" <- U G P$ \
    $"pk" = G_"pub"$, $"sk" = (U, C, P)$],
  [], to-p[$"pk" = G_"pub"$], [],
  [#lab[Encrypt] $(m in FF_2^k)$ \
    $e rnd cal(S)^n_t$ (weight exactly $t$) \
    $c <- m G_"pub" + e$], to-v[$c$], [],
  [], [], [#lab[Decrypt] \
    $c' <- c P^(-1)$, $quad m' <- C."Decode"(c')$ \
    return $m = m' U^(-1)$],
)
#notes[The decoder of C is the trapdoor. U mixes the rows (same code, other basis), P permutes the coordinates (equivalent code). G_pub should look like a random k × n matrix. Original proposal: binary Goppa codes, unbroken since 1978.]

== The McEliece Cryptosystem
#callout[
  *Correctness.* $c P^(-1) = (m G_"pub" + e) P^(-1) = (m U) G + e P^(-1)$ is a codeword of $C$ plus an error of weight $t$, so $C."Decode"$ returns $m U$, and $m = (m U) U^(-1)$. Decryption *never* fails.
]
#pause
#ex(title: [Example: McEliece with $"Ham"(3, 2)$])[
  $C = "Ham"(3, 2)$ ($t = 1$) with the parity-check matrix $H$ from before (column $i$ is $i$ in binary), and
  #text(size: 13pt)[$ G = mat(delim: "[", 1, 1, 1, 0, 0, 0, 0; 1, 0, 0, 1, 1, 0, 0; 0, 1, 0, 1, 0, 1, 0; 1, 1, 0, 1, 0, 0, 1), quad
    U = mat(delim: "[", 1, 1, 0, 1; 1, 0, 0, 1; 0, 1, 1, 1; 1, 1, 0, 0), quad
    G_"pub" = U G P = mat(delim: "[", 1, 1, 1, 1, 0, 0, 0; 1, 0, 0, 1, 1, 0, 0; 0, 1, 0, 1, 1, 1, 0; 1, 1, 0, 0, 1, 0, 1), $]
  $P$ moves coordinate $i$ to position $sigma(i)$, $sigma = (1 space 3)(2 space 7 space 4 space 5)$; a message $u$ sits in positions $3, 5, 6, 7$ of $u G$.
]
#pause
- *Encrypt* $m = 1011$ with $e = 0000010$: $c = m G_"pub" + e = 0110011 + 0000010 = 0110001$.
#pause
- *Decrypt:* $c P^(-1) = 1100100$ has syndrome $110$, so bit $6$ is flipped: the codeword is $1100110$.
#pause
- Positions $3, 5, 6, 7$ give $m U = 0110$, and $m = 0110 dot U^(-1) = 1011$. #sym.checkmark
#notes[Syndrome 110 = 6 in binary, the column of H at position 6. Positions 3, 5, 6, 7 are the identity columns of G, so they carry the message of the codeword directly.]

== McEliece: Security
#cites("Gop70", "Pat75", "BLP08", "SS92", "OTD10")
#side-by-side(split: (1.25fr, 1fr), align: top, stagger(start: 1)[
  - Two assumptions: *(i)* $G_"pub"$ is indistinguishable from a uniformly random $k times n$ matrix; *(ii)* SD is hard for random codes.
  - Under (i), recovering $m$ from $c$ is SD for a random code. The best _message-recovery_ attacks are the generic ISD algorithms (section _Hardness_), and they fix the parameters: McEliece's original $n = 1024$, $k = 524$, $t = 50$ fell to optimised ISD in 2008 #src("BLP08").
  - _Key-recovery_ attacks use the structure of the code family. They broke generalised Reed–Solomon codes (1992) #src("SS92") and QC-LDPC codes #src("OTD10"), but not binary Goppa codes: (i) has held for 45+ years.
], anim(at: 4)[#defn[Binary Goppa code][
  Let $g in FF_(2^m) [x]$ be irreducible of degree $t$ and $L = (alpha_1, dots, alpha_n)$ distinct elements of $FF_(2^m)$. Then
  $ Gamma(L, g) = {c in FF_2^n : sum_(i=1)^n c_i / (x - alpha_i) equiv 0 mod g(x)} $
  is an $[n, >= n - m t, >= 2t + 1]$-code #src("Gop70"). Patterson's algorithm #src("Pat75") corrects $t$ errors, and there are about $2^(m t) \/ t$ choices of $g$.
]])
#notes[Goppa codes can be distinguished from random codes only at high rates, far from the proposed parameters. NIST still notes this weakens the "especially conservative" argument.]

== Classic McEliece
#cites("CM22", "NIST25")
#stagger(start: 1)[
  - The plain scheme is not IND-CPA: given $c$ and candidates $m_0, m_1$, test whether $"wt"(c - m_0 G_"pub") = t$. In the example, $"wt"(c - 1011 dot G_"pub") = 1$ but $"wt"(c - 0110 dot G_"pub") = 4$.
  - Classic McEliece #src("CM22") is a KEM: the sender encrypts a *random* $e in cal(S)^n_t$ and derives the shared key by hashing $e$; if decoding fails, decapsulation returns a pseudorandom key (implicit rejection). It is IND-CCA2 in the QROM assuming only that the scheme is one-way.
]
#anim[
  #align(center, text(size: 13pt, table(columns: 8, align: (left, ..(center,) * 7),
    [parameter set], [security], $m$, $n$, $t$, $k$, [$|"pk"|$ (B)], [$|c|$ (B)],
    [mceliece348864], [128], [12], [3 488], [64], [2 720], [261 120], [96],
    [mceliece460896], [192], [13], [4 608], [96], [3 360], [524 160], [156],
    [mceliece6688128], [256], [13], [6 688], [128], [5 024], [1 044 992], [208],
  )))
]
#anim[#takeaway[The smallest ciphertexts of all candidates and fast encryption and decryption, but public keys about $100 times$ those of HQC and several $100 times$ those of ML-KEM. NIST did not select it #src("NIST25"), but ISO/IEC standardisation is ongoing.]]
#notes[Binary Goppa codes with n close to 2^m and k = n − mt. The KEM uses the dual (Niederreiter) form: the ciphertext is the syndrome of e, mt bits. Key generation is slow; suits settings where public keys are rarely transmitted.]

== HQC: Hamming Quasi-Cyclic
#cites("ABD+18", "HQC26", "Ale03", "NIST25")
#stagger(start: 1)[
  - Proposed by Aguilar-Melchor, Blazy, Deneuville, Gaborit and Zémor (2017) #src("ABD+18"). In March 2025 NIST selected HQC for standardisation as a second post-quantum KEM, next to ML-KEM #src("NIST25").
  - The idea #src("Ale03"): the decodable code is *public*. A message is encrypted as a codeword plus an error too large to decode, and the secret key cancels most of that error. Nothing is hidden in the code, so security relies only on decoding random quasi-cyclic codes.
  - Arithmetic in $R = FF_2 [X] \/ (X^n - 1)$: read $a in FF_2^n$ as $a_0 + a_1 X + dots + a_(n-1) X^(n-1)$, as for cyclic codes. The product $u v$ is taken in $R$; equivalently $u v = u dot "rot"(v)^top$ for the circulant matrix $"rot"(v)$ of $v$.
]
#anim[
  #grid(columns: (1fr, 1fr), column-gutter: 1.2em,
    [#phase([Code 1: public and decodable]) \ an $[n, k]$-code $C$ with generator matrix $G$ and an efficient decoder $C."Decode"$.],
    [#phase([Code 2: random quasi-cyclic], color: box-lilac) \ a $[2n, n]$-code with parity-check matrix $H = (I_n | "rot"(h))$, $h in FF_2^n$ random. No decoder needed.],
  )
  #v(0.4em)
  Weights $w, w_r, w_e approx sqrt(n)$ are public parameters, and $cal(S)^n_w$ is the set of words of weight $w$.
]
#notes[Compare with the QC code slide: an index-2 quasi-cyclic code is described by one polynomial h. Alekhnovich's 2003 scheme is the ancestor of this blueprint.]

== HQC-PKE: The Scheme
#cites("ABD+18")
#proto(p: "Sender", v: "Receiver", start: 1, row-gutter: 0.4em,
  [], [], [#lab[KeyGen] \
    $h rnd FF_2^n$, $quad x, y rnd cal(S)^n_w$ \
    $s <- x + h y$ \
    $"pk" = (h, s)$, $"sk" = y$],
  [], to-p[$"pk" = (h, s)$], [],
  [#lab[Encrypt] $(m in FF_2^k)$ \
    $r_1, r_2 rnd cal(S)^n_(w_r)$, $quad e rnd cal(S)^n_(w_e)$ \
    $u <- r_1 + h r_2$ \
    $v <- m G + s r_2 + e$], to-v[$c = (u, v)$], [],
  [], [], [#lab[Decrypt] \
    return $C."Decode"(v - u y)$],
)
#anim[#callout[
  *Correctness.* $h y r_2$ cancels: $v - u y = m G + e'$ with $e' = x r_2 - r_1 y + e$, $"wt"(e') <= 2 w w_r + w_e$. Decryption succeeds iff $C."Decode"$ corrects $e'$; it can fail, with a small _decryption failure rate_ (DFR).
]]
#notes[h y r_2 cancels because R is commutative. Think ElGamal: h y r_2 plays the role of g^(ar). The receiver computes it as (h r_2) y, the sender as (h y) r_2, both only up to a low-weight error. s is a syndrome of (x, y): it hides y like g^a hides a.]

== HQC: A Toy Example
#ex(title: [Example: HQC with the repetition code])[
  $n = 13$ and $C = {0 dots 0, 1 dots 1}$ is the repetition code, decoded by majority vote (corrects $6$ errors). With $w = 2$ and $w_r = w_e = 1$, $"wt"(e') <= 2 dot 2 dot 1 + 1 = 5$, so decryption never fails.
]
#pause
- *KeyGen:* $h = 1 + X^2 + X^3 + X^5 + X^6 + X^9 + X^10$, $x = X^4 + X^9$, $y = X + X^7$, so $s = x + h y = 1 + X + X^4 + X^6 + X^11 + X^12$.
#pause
- *Encrypt* $m = 1$, i.e. $m G = 1 + X + dots + X^12$, with $r_1 = X^8$, $r_2 = X^3$, $e = X^5$: \
  $u = r_1 + h r_2 = 1 + X^3 + X^5 + X^6 + X^9 + X^12$ and $v = m G + s r_2 + e = 1 + X^6 + X^8 + X^10 + X^11 + X^12$.
#pause
- *Decrypt:* $u y = X + X^3 + X^4 + X^12$, and $v - u y = 1 + X + X^3 + X^4 + X^6 + X^8 + X^10 + X^11$ has $8$ ones out of $13$: the majority vote returns $m = 1$.
#pause
#align(center, bits-table(
  ($m G$, (1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1)),
  ($e' = x r_2 - r_1 y + e$, (0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 0, 0, 1)),
  ($v - u y = m G + e'$, (1, 1, 0, 1, 1, 0, 1, 0, 1, 0, 1, 1, 0)),
))
#notes[e' = X^2 + X^5 + X^7 + X^9 + X^12 has weight 5, the maximum here. Real parameters: n ≈ 17 000, weights ≈ 70, and e' has weight ≈ 6 100, far above what the code corrects in the worst case.]

== HQC: Security
#cites("ABD+18", "HQC26")
#stagger(start: 1)[
  - Both public values are syndromes of low-weight words for random quasi-cyclic codes:
    $ (I_n | "rot"(h)) (x, y)^top = s^top, quad quad mat(I_n, 0, "rot"(h); 0, I_n, "rot"(s)) (r_1, e, r_2)^top = (u, v - m G)^top. $
  - Recovering the key from $(h, s)$, or the message from $(u, v)$, is SD for a random quasi-cyclic code of index $2$ or $3$: the _quasi-cyclic syndrome decoding_ (QCSD) problem.
]
#anim[#thm[HQC-PKE is IND-CPA secure if the decisional 2-QCSD and 3-QCSD problems are hard. #src("ABD+18", "HQC26")]]
#anim[
  - Decisional: the decision variant of SD (section _Hardness_) restricted to the matrices above. Proof by two game hops: replace $s$ by a uniform vector (2-DQCSD), then $(u, v - m G)$ (3-DQCSD); now $v$ is a one-time pad on $m G$.
]
#notes[Technicality: the parity a(1) = wt(a) mod 2 is a ring homomorphism R → F_2, so s(1) = w + h(1) w is not uniform. The specification fixes the parities in the problems, at a cost of at most one bit of security.]

== HQC: Hardness, and from PKE to KEM
#cites("BMvT78", "CS16", "Sen11", "FO99", "HHK17")
#stagger(start: 1)[
  - SD is NP-complete #src("BMvT78"), but no such result is known for the quasi-cyclic variants; the best attacks are still the generic ISD algorithms.
  - For small weight $t$ and rate $R$, ISD costs about $(1 - R)^(-t)$ #src("CS16"): $2^(2w)$ for the key ($t = 2w$, $R = 1 \/ 2$) and $(3 \/ 2)^(3 w_r)$ for the message ($t = 3 w_r$, $R = 1 \/ 3$). The cyclic structure gives $n$ related instances, but only a $sqrt(n)$ speed-up #src("Sen11").
  - $n$ is a prime such that $2$ generates $(ZZ \/ n ZZ)^*$: then $X^n - 1 = (X + 1)(1 + X + dots + X^(n-1))$ with both factors irreducible, so $R$ has no small quotient rings for algebraic attacks.
]
#anim[
  #phase([From PKE to KEM], color: box-lilac)
  - HQC-PKE is malleable, $(u, v + m' G)$ encrypts $m + m'$, and decryption failures leak information about $y$.
  - HQC-KEM applies the Fujisaki–Okamoto transform #src("FO99", "HHK17") with implicit rejection: encrypt a random $m$ with randomness derived from $m$; decapsulation re-encrypts and checks. IND-CCA2 in the ROM, provided the DFR is below $2^(-lambda)$ at security level $lambda$.
]

== HQC: Instantiation and Parameters
#cites("For66", "AGZ20", "HQC26", "BDM+26")
#stagger(start: 1)[
  - $e'$ is dense: each coordinate is $1$ with probability $approx 0.35$, far beyond what any code corrects in the worst case. HQC uses a *concatenated code* #src("For66") and decodes well beyond half the minimum distance.
  - Outer code: a shortened Reed–Solomon code over $FF_256$, $[46, 16, 31]$ for HQC-1 (corrects $15$ bytes). Inner code #src("AGZ20"): $"RM"(1, 7)$ repeated $3$ times, a $[384, 8, 192]$-code decoded by exhaustive search.
  - $k = 128$, length $17 thin 664$, and $n = 17 thin 669$ is the next suitable prime. Decoding almost always succeeds: the inner rate $8 \/ 384 approx 0.02$ is well below the capacity $approx 0.07$ of the channel with crossover probability $0.35$.
]
#anim[
  #align(center, text(size: 13pt, table(columns: 9, align: (left, ..(center,) * 8),
    [instance], [security], $n$, $k$, $w$, $w_r = w_e$, [$|"pk"|$ (B)], [$|c|$ (B)], [DFR #src("HQC26", "BDM+26")],
    [HQC-1], [128], [17 669], [128], [67], [76], [2 241], [4 433], $< 2^(-127)$,
    [HQC-3], [192], [35 851], [192], [101], [114], [4 514], [8 978], $< 2^(-192)$,
    [HQC-5], [256], [57 637], [256], [132], [150], [7 237], [14 421], $< 2^(-256)$,
  )))
]
#anim[#takeaway[Compared with ML-KEM-512 ($800$ B key, $768$ B ciphertext), HQC is larger and slower. In exchange there is no hidden code to attack: security reduces to well-studied decoding problems.]]
#notes[With w = 67, w_r = 76 the ISD estimates give about 2^134 and 2^133 for HQC-1, about 2^126 after the sqrt(n) speed-up. Keys are seeds: h and the secret vectors are expanded from 32-byte seeds. Implementations must be constant time: a timing leak in fixed-weight sampling once allowed key recovery.]

== Summary: McEliece vs. HQC
#cites("CM22", "HQC26", "NIST25")
// A bare `text(size: …, table(…))` at the top level of a slide is flattened to its cells by typstage; `anim` keeps it intact.
#anim(at: 1, text(size: 14pt, table(columns: (auto, 1fr, 1fr), align: (left, left, left),
  [], [*McEliece / Classic McEliece*], [*HQC*],
  [Trapdoor], [a hidden Goppa code and its decoder], [the sparse secret $y$],
  [Public key], [the disguised matrix $G_"pub"$], [$(h, s)$, a random-looking syndrome],
  [Ciphertext], [codeword $+$ error of weight $t$], [$(u, v)$: codeword $+$ error too large to decode],
  [Assumptions], [$G_"pub" approx$ random *and* SD], [QCSD only],
  [Decryption failures], [never], [DFR $< 2^(-128)$, handled by the FO transform],
  [Sizes (level 1)], [$261 thin 120$ B key, $96$ B ciphertext], [$2 thin 241$ B key, $4 thin 433$ B ciphertext],
  [Status], [NIST round-4 finalist; ISO/IEC 18033-2 ongoing], [selected by NIST in March 2025],
)))
#pause
- Not today: *BIKE*, the third NIST candidate, whose trapdoor is a sparse (QC-MDPC) parity-check matrix. See the report.
#pause
#takeaway[Encryption from codes is codeword $+$ error, decryption is decoding. The trapdoor is a hidden decodable code or a sparse secret; the attacker always faces syndrome decoding of a random-looking code.]
