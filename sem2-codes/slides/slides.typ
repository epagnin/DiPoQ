#import "template.typ": *
// #import "refs.typ": *

#show: deck.with(
  title: [Code-Based Cryptography],
  subtitle: [A seminar in the DiPoQC course],
  author: [Emil Babayev & Adrian Perez Keilty],
  // authors: [],
  // date: datetime(year: 2026, month: 6, day: 26),  // defaults to today
)

== Agenda
#contents(from:1, to: 5)

== The Appeal of Codes
#stagger(start: 1)[
  - Old and well-studied.
  - Easy and efficient implementations.
  - Closely connected to related fields, such as lattices.
]

#include "intro.typ"
#include "sd.typ"
#include "examples.typ"
#include "enc.typ"
#include "zk.typ"


= Thank you!
// == References
// #bib-list()