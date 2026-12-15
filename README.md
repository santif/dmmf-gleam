# Domain Modeling Made Functional in Gleam

A translation of the code examples in Scott Wlaschin's book [Domain Modeling Made Functional](https://pragprog.com/book/swdddf/domain-modeling-made-functional) from F# to [Gleam](https://gleam.run/).

The prose of the book is not included. Each chapter's examples live in a test module, and types whose constructors are private in F# are `opaque` types in `src/`.

* [Chapter 4](test/chapter_four_test.gleam) — partial, carried over from the original repository
* [Chapter 5](test/chapter_five_test.gleam) — partial, carried over from the original repository
* [Chapter 6](test/chapter_six_test.gleam) — the examples in that chapter

Chapters 1 to 3 have no F# listings. Chapters 7 to 13 are not translated yet.

## Run tests

```sh
gleam test
```
