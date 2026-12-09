// Bibliography for the talk. Entries follow the reference list of ePrint 2026/965,
// using the published (conference/journal) version where one exists (checked Sept 2026).
// Still preprints: CLLZ26, KMN23, GWC19, AFQ25, PPZ24, E+26.
// Use #src("KEY") for an inline [KEY] marker and #cites("KEY", ...) for the
// grey reference line at the bottom of a slide. Unknown keys fail to compile.

#import "template.typ": cite-line, muted

#let bib = (
  // Our work
  "CLLZ26": [Celi, Lehmann, Levin, Zacharakis. Device Binding for Anonymous Credentials on Legacy Phones. IACR ePrint 2026/965.],
  "CLR24": [Celi, Levin, Rowell. CDLS: Proving Knowledge of Committed Discrete Logarithms with Soundness. AFRICACRYPT 2024.],
  "CLLZ-IETF": [Celi, Lehmann, Levin, Zacharakis. Schnorr-Type Proofs of Possession for ECDSA Device Binding. IETF draft-cllz-cfrg-ecdsa-pop-00, 2026 (presented at IETF 126).],

  // Sigma-protocol / ECDSA building blocks
  "FLM21": [Faz-Hernández, Ladd, Maram. ZKAttest: Ring and Group Signatures for Existing ECDSA Keys. SAC 2021.],
  "AGM18": [Agrawal, Ganesh, Mohassel. Non-Interactive Zero-Knowledge Proofs for Composite Statements. CRYPTO 2018.],
  "OKMZ25": [Orrù, Kadianakis, Maller, Zaverucha. Beyond the Circuit: How to Minimize Foreign Arithmetic in ZKP Circuits. CiC 2025.],
  "KMN23": [Kadianakis, Maller, Novakovic. Sigmabus: Binding Sigmas in Circuits for Fast Curve Operations. IACR ePrint 2023/1406.],
  "Ubi25": [Amrein (Ubique). zkattest-rs. github.com/UbiqueInnovation/zkattest-rs, 2025.],

  // Frameworks and proof systems
  "LSZ25": [Lehmann, Sidorenko, Zacharakis. Vision: A Modular Framework for Anonymous Credential Systems. SSR 2025.],
  "KP23": [Kothapalli, Parno. Algebraic Reductions of Knowledge. CRYPTO 2023.],
  "B+18": [Bünz, Bootle, Boneh, Poelstra, Wuille, Maxwell. Bulletproofs: Short Proofs for Confidential Transactions and More. IEEE S&P 2018.],
  "GWC19": [Gabizon, Williamson, Ciobotaru. PLONK: Permutations over Lagrange-Bases for Oecumenical Noninteractive Arguments of Knowledge. IACR ePrint 2019/953.],
  "AFQ25": [Ambrona, Firsov, Querejeta-Azurmendi. Efficient Foreign-Field Arithmetic in PLONK. IACR ePrint 2025/695.],

  // Credentials
  "BBS04": [Boneh, Boyen, Shacham. Short Group Signatures. CRYPTO 2004.],
  "LKWL26": [Looker, Kalos, Whitehead, Lodder. The BBS Signature Scheme. IRTF CFRG draft-irtf-cfrg-bbs-signatures-10, 2026.],
  "FS26": [Frigo, shelat. Anonymous Credentials from ECDSA (Longfellow). IACR Communications in Cryptology 3(1), 2026.],
  "KS26": [Kaviani, Setty. Vega: Low-Latency Zero-Knowledge Proofs over Existing Credentials. IEEE S&P 2026.],
  "PPZ24": [Paquin, Policharla, Zaverucha. Crescent: Stronger Privacy for Existing Credentials. IACR ePrint 2024/2013.],
  "E+26": [Eagen, Ngo, Rushi, Tong, Tsai, Xia. OpenAC: Open Design for Transparent and Lightweight Anonymous Credentials. IACR ePrint 2026/251.],

  // Regulation and standards
  "eIDAS24": [Regulation (EU) 2024/1183 amending Regulation (EU) No 910/2014 (eIDAS 2.0).],
  "ARF": [European Commission. EU Digital Identity Wallet: Architecture and Reference Framework, v2.4.0. 2026.],
  "ISO24843": [ISO/IEC WD 24843: Information security — Attribute-based credentials. Working draft, 2025.],
  "ETSI24": [ETSI TR 119 476 V1.2.1: Analysis of selective disclosure and zero-knowledge proofs applied to Electronic Attestation of Attributes. 2024.],
  "TS13": [European Commission. EUDI Wallet TS13 v1.0: ZKPs Based on Arithmetic Circuits. Dec. 2025.],
  "TS14": [European Commission. EUDI Wallet TS14 v1.0: ZKPs Based on Multi-Message Signatures, §5.1. Feb. 2026.],
  "ETSI-TS": [ETSI DTS/ESI-0019476-2 (TS 119 476-2): Selective Disclosure and ZKPs for Electronic Attestation of Attributes; Part 2: Implementation in EUDI Wallet. Early draft, 2026.],
  "BBS-Blind": [Kalos, Bernstein. Blind BBS Signatures. IRTF CFRG draft-irtf-cfrg-bbs-blind-signatures-03, 2026.],
  "JWP-BBS": [Bormann, Zundel. BBS and Modular Sub-proofs with JSON Web Proofs. IETF draft-bormann-jwp-modular-bbs-03, 2026.],
)

// Links shown only on the References slide, to keep slide footers short.
#let urls = (
  "TS13": "https://github.com/eu-digital-identity-wallet/eudi-doc-standards-and-technical-specifications/tree/main/docs/technical-specifications",
  "TS14": "https://github.com/eu-digital-identity-wallet/eudi-doc-standards-and-technical-specifications/tree/main/docs/technical-specifications",
  "ETSI-TS": "https://portal.etsi.org/webapp/WorkProgram/Report_WorkItem.asp?WKI_ID=74931",
  "CLLZ-IETF": "https://datatracker.ietf.org/doc/draft-cllz-cfrg-ecdsa-pop/",
)

#let check(k) = assert(k in bib, message: "unknown reference key: " + k)

// Inline marker: #src("FLM21") → [FLM21], #src("FLM21", "CLR24") → [FLM21, CLR24].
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
