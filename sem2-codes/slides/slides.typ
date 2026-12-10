#import "template.typ": *
// #import "refs.typ": *

#show: deck.with(
  title: [Code-Based Cryptography],
  subtitle: [A seminar in the DiPoQC course],
  author: [Emil Babayev & Adrian Perez Keilty],
  // authors: [],
  // date: datetime(year: 2026, month: 6, day: 26),  // defaults to today
)

#include "intro.typ"
#include "sd.typ"
#include "examples.typ"
#include "enc.typ"
#include "zk.typ"

// == References
// #bib-list()