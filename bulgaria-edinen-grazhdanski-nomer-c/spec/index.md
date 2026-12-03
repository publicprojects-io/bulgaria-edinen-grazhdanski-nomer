# Spec: Uniform Civil Number (EGN) (Bulgaria) — C

- **Package**: `bulgaria-edinen-grazhdanski-nomer-with-c`
- **Source**: [`src/bulgaria_edinen_grazhdanski_nomer.c`](../src/bulgaria_edinen_grazhdanski_nomer.c)
- **Status**: implemented
- **Twin**: the Rust crate `bulgaria-edinen-grazhdanski-nomer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `bulgaria-edinen-grazhdanski-nomer` components and validator; [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Bulgaria (България) |
| ISO 3166 code | `BG` |
| Identifier | Uniform Civil Number (EGN) |
| Native name | Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) |
| Check digit | yes |

Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.

Where a person finds it: Bulgarian national identity card (Лична карта), passport, driving licence, and birth certificate.

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Normalization

### `size_t bulgaria_edinen_grazhdanski_nomer_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `7523169263` | `7523169263` |

## Contract

### `bulgaria_edinen_grazhdanski_nomer_result bulgaria_edinen_grazhdanski_nomer_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).
- The rules are tried in this order and the first broken is returned:

1. `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_LENGTH`: too few or too many characters once separators are removed.
3. `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_DATE`: the embedded date of birth is not a real calendar date.
4. `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK`, `Err(Error::K)` ↔ `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_K`).

- `bulgaria_edinen_grazhdanski_nomer_validate` returns `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS`.
- `bulgaria_edinen_grazhdanski_nomer_is_valid(x)` is true exactly when `bulgaria_edinen_grazhdanski_nomer_validate(x)` is `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK`.
- `bulgaria_edinen_grazhdanski_nomer_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `bulgaria_edinen_grazhdanski_nomer_parse(x, &v)` returns what `bulgaria_edinen_grazhdanski_nomer_validate(x)` returns; on `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `bulgaria_edinen_grazhdanski_nomer_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_LENGTH` | `the wrong number of characters` | yes |
| `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_DATE` | `an embedded date that is not a real calendar date` | yes |
| `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `7523169263` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK` |
| `8032056031` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK` |
| `8032056032` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHECKSUM` |
| `8013326031` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_DATE` |
| `803205603` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_LENGTH` |
| `803205603x` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS` |
| `9921010012` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK` |
| `0042290016` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK` |
| `7501010010` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK` |
| `0022290016` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_DATE` |
| `7523169264` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHECKSUM` |
| `§523169263` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/bulgaria_edinen_grazhdanski_nomer.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` component documentation.
