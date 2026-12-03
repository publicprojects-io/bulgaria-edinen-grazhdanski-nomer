# bulgaria-edinen-grazhdanski-nomer

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in Rust.

- No dependencies, no `unsafe`, no panics, no allocation beyond the compact string.
- One function to check a value, one newtype to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).

## Introduction

Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.

**Where to find it:** Bulgarian national identity card (Лична карта), passport, driving licence, and birth certificate.

| | |
|---|---|
| Country | Bulgaria (България), ISO 3166 code `BG` |
| Identifier | Uniform Civil Number (EGN) |
| Native name | Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) |
| Check digit | yes, verified by this crate |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```toml
[dependencies]
bulgaria-edinen-grazhdanski-nomer = "0.1.0"
```

The minimum supported Rust version is 1.100.

## Quick start

```rust
use bulgaria_edinen_grazhdanski_nomer::{is_valid, validate, Error};

// A well-formed value passes.
assert_eq!(validate("7523169263"), Ok(()));
assert!(is_valid("7523169263"));

// A malformed value fails with the rule it broke.
assert_eq!(validate("§523169263"), Err(Error::Characters));
```

## Tutorial

### 1. Validate what the user typed

`validate` accepts the value as typed and checks its `compact` form: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use bulgaria_edinen_grazhdanski_nomer::validate;

let typed = "7523169263";
if validate(typed).is_ok() {
    // Accept the value.
}
```

### 2. Tell the user what is wrong

Each `Error` variant names one rule, so a form can show a specific message. Match on it to
write messages in your own words and language.

```rust
use bulgaria_edinen_grazhdanski_nomer::{validate, Error};

fn message(error: Error) -> &'static str {
    match error {
        Error::Characters => "This number contains characters that are not allowed.",
        Error::Length => "This number has the wrong number of characters.",
        Error::Checksum => "This number looks mistyped: its check digit does not match.",
        Error::Date => "The date of birth in this number is not a real date.",
        Error::Structure => "This number does not follow the issuing rules.",
    }
}

let error = validate("§523169263").unwrap_err();
assert_eq!(message(error), "This number contains characters that are not allowed.");
```

`Error` also implements `Display` and `std::error::Error`, so it works with `?` and with error
reporting crates. It never contains any part of the input, so it is safe to log.

### 3. Keep the validated value

`BulgariaEdinenGrazhdanskiNomer` holds a value that has passed `validate`, in compact form. Pass it around instead
of a `String`, and the type system remembers that the value was checked.

```rust
use bulgaria_edinen_grazhdanski_nomer::BulgariaEdinenGrazhdanskiNomer;

fn record(id: &BulgariaEdinenGrazhdanskiNomer) -> String {
    format!("stored {} characters", id.as_str().len())
}

let id: BulgariaEdinenGrazhdanskiNomer = "7523169263".parse().unwrap();
assert_eq!(id.as_str(), "7523169263");
println!("{}", record(&id));
```

`BulgariaEdinenGrazhdanskiNomer` implements `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`, `Clone`, `Eq`,
`Ord` and `Hash`. Equality uses the compact form, so different spellings of one identifier
compare equal.

### 4. Normalize before storing

`compact` gives the form to store and compare: the identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

```rust
use bulgaria_edinen_grazhdanski_nomer::compact;

assert_eq!(compact("7523169263"), "7523169263");
```

### 5. Check many values at once

```rust
use bulgaria_edinen_grazhdanski_nomer::{is_valid, validate};

let inputs = ["7523169263", "§523169263", ""];
let accepted: Vec<&str> = inputs.into_iter().filter(|value| is_valid(value)).collect();
assert_eq!(accepted, ["7523169263"]);

let problems: Vec<String> = inputs
    .into_iter()
    .filter_map(|value| validate(value).err())
    .map(|error| error.to_string())
    .collect();
assert_eq!(problems.len(), 2);
```

## Examples

Every row below is a test in this crate.

| Input | Result |
|---|---|
| `7523169263` | `Ok(())` |
| `8032056031` | `Ok(())` |
| `8032056032` | `Err(Error::Checksum)` |
| `8013326031` | `Err(Error::Date)` |
| `803205603` | `Err(Error::Length)` |
| `803205603x` | `Err(Error::Characters)` |
| `9921010012` | `Ok(())` |
| `0042290016` | `Ok(())` |
| `7501010010` | `Ok(())` |
| `0022290016` | `Err(Error::Date)` |
| `7523169264` | `Err(Error::Checksum)` |
| `§523169263` | `Err(Error::Characters)` |

```rust
use bulgaria_edinen_grazhdanski_nomer::{validate, Error};

assert_eq!(validate("7523169263"), Ok(()));
assert_eq!(validate("8032056031"), Ok(()));
assert_eq!(validate("8032056032"), Err(Error::Checksum));
assert_eq!(validate("8013326031"), Err(Error::Date));
assert_eq!(validate("803205603"), Err(Error::Length));
assert_eq!(validate("803205603x"), Err(Error::Characters));
assert_eq!(validate("9921010012"), Ok(()));
assert_eq!(validate("0042290016"), Ok(()));
assert_eq!(validate("7501010010"), Ok(()));
assert_eq!(validate("0022290016"), Err(Error::Date));
assert_eq!(validate("7523169264"), Err(Error::Checksum));
assert_eq!(validate("§523169263"), Err(Error::Characters));
```

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Validation rules

Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

The rules run in order, and the first one broken is reported:

| Variant | Meaning for this identifier | Example input |
|---|---|---|
| `Error::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `803205603x` |
| `Error::Length` | too few or too many characters once separators are removed | `803205603` |
| `Error::Date` | the embedded date of birth is not a real calendar date | `8013326031` |
| `Error::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8032056032` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(&str) -> Result<(), Error>` | Check a value; on failure, name the rule it broke. |
| `is_valid(&str) -> bool` | Check a value when only yes or no matters. |
| `compact(&str) -> String` | The normalized form that is validated and stored. |
| `BulgariaEdinenGrazhdanskiNomer` | A validated value: `parse`, `as_str`, `into_string`, `FromStr`, `TryFrom<&str>`, `Display`, `AsRef<str>`. |
| `Error` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `Display` and `std::error::Error`. |

Full documentation is in the rustdoc: `cargo doc --open`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the rustdoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** `validate` returns for every `&str`, including empty strings and any Unicode; it
  never panics. A test feeds it multi-byte characters at every position.
- **Standalone.** The crate has no dependencies and shares no code with the other identifier
  crates in its family: it carries its own copy of every helper it uses.
- **Strict lints.** `unsafe` is forbidden; missing documentation and every Clippy pedantic lint
  are errors.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This crate never logs, stores or transmits anything, and its errors carry no part of
the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
cargo test                        # unit tests, doctests and the README examples
cargo clippy --all-targets        # pedantic lints are denied
cargo doc --no-deps --open
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this crate follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
