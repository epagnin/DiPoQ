// Bibliography for the talk. Entries follow `sem2-codes/references.bib` of the report
// (surnames, title, venue and year only, to keep slide footers short).
// Use #src("KEY") for an inline [KEY] marker and #cites("KEY", ...) for the
// grey reference line at the bottom of a slide. Unknown keys fail to compile.
// `cites` is placed content: put it first in a slide body, before any #pause,
// so that it is visible from the first step.

#import "template.typ": cite-line, muted

#let bib = (
  // McEliece and Goppa codes
  "McE78": [McEliece. A Public-Key Cryptosystem Based on Algebraic Coding Theory. DSN Progress Report 42-44, 1978.],
  "Gop70": [Goppa. A New Class of Linear Correcting Codes. Problemy Peredachi Informatsii 6(3), 1970.],
  "Pat75": [Patterson. The Algebraic Decoding of Goppa Codes. IEEE Trans. Inf. Theory, 1975.],
  "MS77": [MacWilliams, Sloane. The Theory of Error-Correcting Codes. North-Holland, 1977.],
  "BLP08": [Bernstein, Lange, Peters. Attacking and Defending the McEliece Cryptosystem. PQCrypto 2008.],
  "SS92": [Sidelnikov, Shestakov. On Insecurity of Cryptosystems Based on Generalized Reed–Solomon Codes. Discrete Math. Appl. 2(4), 1992.],
  "OTD10": [Otmani, Tillich, Dallot. Cryptanalysis of Two McEliece Cryptosystems Based on Quasi-Cyclic Codes. Math. Comput. Sci. 3, 2010.],
  "CM22": [Albrecht, Bernstein, et al. Classic McEliece: Conservative Code-Based Cryptography. NIST PQC Round 4 submission, 2022.],

  // HQC
  "Ale03": [Alekhnovich. More on Average Case vs Approximation Complexity. FOCS 2003.],
  "ABD+18": [Aguilar-Melchor, Blazy, Deneuville, Gaborit, Zémor. Efficient Encryption from Random Quasi-Cyclic Codes. IEEE Trans. Inf. Theory 64(5), 2018.],
  "HQC26": [Gaborit, Aguilar-Melchor, Aragon, Bettaieb, Bidoux, Blazy, Deneuville, Persichetti, Zémor, et al. Hamming Quasi-Cyclic (HQC): Specification, Version 5.1. 2026.],
  "AGZ20": [Aragon, Gaborit, Zémor. HQC-RMRS, an Instantiation of the HQC Encryption Framework with a More Efficient Auxiliary Error-Correcting Code. arXiv:2005.10741, 2020.],
  "BDM+26": [Bitzer, Deneuville, Munisamy, Purtipli, Ritterhoff, Wachter-Zeh. HQC Beyond the Standard: Ciphertext Compression and Refined DFR Analysis. EUROCRYPT 2026.],
  "For66": [Forney. Concatenated Codes. MIT Press, 1966.],

  // Hardness and generic transforms
  "BMvT78": [Berlekamp, McEliece, van Tilborg. On the Inherent Intractability of Certain Coding Problems. IEEE Trans. Inf. Theory 24(3), 1978.],
  "CS16": [Canto Torres, Sendrier. Analysis of Information Set Decoding for a Sub-linear Error Weight. PQCrypto 2016.],
  "Sen11": [Sendrier. Decoding One Out of Many. PQCrypto 2011.],
  "FO99": [Fujisaki, Okamoto. Secure Integration of Asymmetric and Symmetric Encryption Schemes. CRYPTO 1999.],
  "HHK17": [Hofheinz, Hövelmanns, Kiltz. A Modular Analysis of the Fujisaki–Okamoto Transformation. TCC 2017.],

  // Standards
  "NIST25": [NIST. Status Report on the Fourth Round of the NIST Post-Quantum Cryptography Standardization Process. NIST IR 8545, 2025.],
  "FIPS203": [NIST. Module-Lattice-Based Key-Encapsulation Mechanism Standard. FIPS 203, 2024.],
)

// Links shown only on the References slide, to keep slide footers short.
#let urls = (
  "CM22": "https://classic.mceliece.org",
  "HQC26": "https://pqc-hqc.org/doc/hqc_specifications_v5.1.pdf",
  "NIST25": "https://csrc.nist.gov/pubs/ir/8545/final",
  "FIPS203": "https://csrc.nist.gov/pubs/fips/203/final",
)

#let check(k) = assert(k in bib, message: "unknown reference key: " + k)

// Inline marker: #src("Pat75") → [Pat75], #src("FO99", "HHK17") → [FO99, HHK17].
#let src(..keys) = {
  for k in keys.pos() { check(k) }
  text(size: 0.75em, fill: muted, "[" + keys.pos().join(", ") + "]")
}

// Grey line of full entries at the bottom of the slide, as in pudding.
#let cites(..keys) = cite-line(keys.pos().map(k => {
  check(k)
  [#strong("[" + k + "]") #bib.at(k)]
}).join(h(0.4em) + [·] + h(0.4em)))

// Full reference list (for a backup slide).
#let bib-list(size: 9pt) = {
  set text(size: size)
  columns(2, gutter: 1.5em, for (k, v) in bib.pairs().sorted(key: p => lower(p.first())) {
    let u = urls.at(k, default: none)
    block(below: 0.55em, [#strong("[" + k + "]") #v #if u != none { link(u, text(fill: muted, u.split("://").last())) }])
  })
}
