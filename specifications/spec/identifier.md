---
title: "Identifier: Uniform Civil Number (EGN) (Bulgaria)"
identifier: bulgaria-edinen-grazhdanski-nomer
version: 0.1.1
status: accepted
---

# Identifier: Uniform Civil Number (EGN) (Bulgaria)

| | |
|---|---|
| Country | Bulgaria |
| Country (native) | България |
| ISO 3166 code | `BG` |
| Identifier | Uniform Civil Number (EGN) |
| Native name | Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

## Description

Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.

## Where it is found

Bulgarian national identity card (Лична карта), passport, driving licence, and birth certificate.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust).
