#import "template.typ": *
// #import "refs.typ": *

#show: deck.with(
  title: "Code-Based Cryptography",
  author: "Babayev and Perez Keilty",
)

// ============================================================
// Title
// ============================================================

#title-slide(
  title: [Code-Based Cryptography],
  subtitle: [A seminar in the DiPoQC course],
  name: "Emil Babayev & Adrian Perez Keilty",
  // authors: [],
  // date: "26 June 2026",  // defaults to today
)

#include "intro.typ"
#include "examples.typ"
#include "enc.typ"
#include "zk.typ"




// #slide(title: [References])[
//   #bib-list()
// ]
