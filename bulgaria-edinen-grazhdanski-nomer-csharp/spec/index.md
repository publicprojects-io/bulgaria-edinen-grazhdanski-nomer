# Spec: Uniform Civil Number (EGN) (Bulgaria) — C#

- **Package**: `PublicProjects.BulgariaEdinenGrazhdanskiNomer`
- **Source**: [`src/PublicProjects.BulgariaEdinenGrazhdanskiNomer/BulgariaEdinenGrazhdanskiNomer.cs`](../src/PublicProjects.BulgariaEdinenGrazhdanskiNomer/BulgariaEdinenGrazhdanskiNomer.cs)
- **Status**: implemented
- **Twin**: the Rust crate `bulgaria-edinen-grazhdanski-nomer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `bulgaria-edinen-grazhdanski-nomer` components and validator; [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `BulgariaEdinenGrazhdanskiNomer.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `7523169263` | `7523169263` |

## Contract

### `BulgariaEdinenGrazhdanskiNomer.Validate(string value) : BulgariaEdinenGrazhdanskiNomerError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).
- The rules are tried in this order and the first broken is returned:

1. `BulgariaEdinenGrazhdanskiNomerError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `BulgariaEdinenGrazhdanskiNomerError.Length`: too few or too many characters once separators are removed.
3. `BulgariaEdinenGrazhdanskiNomerError.Date`: the embedded date of birth is not a real calendar date.
4. `BulgariaEdinenGrazhdanskiNomerError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `BulgariaEdinenGrazhdanskiNomerError.K`).

- `BulgariaEdinenGrazhdanskiNomer.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `BulgariaEdinenGrazhdanskiNomer.Parse(x)` throws `BulgariaEdinenGrazhdanskiNomerException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `BulgariaEdinenGrazhdanskiNomer.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `BulgariaEdinenGrazhdanskiNomerError.Characters` | `characters that cannot appear in this identifier` | yes |
| `BulgariaEdinenGrazhdanskiNomerError.Length` | `the wrong number of characters` | yes |
| `BulgariaEdinenGrazhdanskiNomerError.Checksum` | `the check digit or check letter does not match` | yes |
| `BulgariaEdinenGrazhdanskiNomerError.Date` | `an embedded date that is not a real calendar date` | yes |
| `BulgariaEdinenGrazhdanskiNomerError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `7523169263` | `null` |
| `8032056031` | `null` |
| `8032056032` | `BulgariaEdinenGrazhdanskiNomerError.Checksum` |
| `8013326031` | `BulgariaEdinenGrazhdanskiNomerError.Date` |
| `803205603` | `BulgariaEdinenGrazhdanskiNomerError.Length` |
| `803205603x` | `BulgariaEdinenGrazhdanskiNomerError.Characters` |
| `9921010012` | `null` |
| `0042290016` | `null` |
| `7501010010` | `null` |
| `0022290016` | `BulgariaEdinenGrazhdanskiNomerError.Date` |
| `7523169264` | `BulgariaEdinenGrazhdanskiNomerError.Checksum` |
| `§523169263` | `BulgariaEdinenGrazhdanskiNomerError.Characters` |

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
2. the code in `src/PublicProjects.BulgariaEdinenGrazhdanskiNomer/BulgariaEdinenGrazhdanskiNomer.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` component documentation.
