# bulgaria-edinen-grazhdanski-nomer-with-python

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in Python.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Python twin of the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.

**Where to find it:** Bulgarian national identity card (Лична карта), passport, driving licence, and birth certificate.

| | |
|---|---|
| Country | Bulgaria (България), ISO 3166 code `BG` |
| Identifier | Uniform Civil Number (EGN) |
| Native name | Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
pip install publicprojects-bulgaria-edinen-grazhdanski-nomer
```

The package needs Python 3.10 or later and has no dependencies. Import it as `publicprojects_bulgaria_edinen_grazhdanski_nomer`; it ships type information (`py.typed`), so mypy and other type checkers see its full API.

## Quick start

```python
from publicprojects_bulgaria_edinen_grazhdanski_nomer import ErrorKind, is_valid, validate

# A well-formed value passes.
validate("7523169263")  # None
is_valid("7523169263")  # True

# A malformed value fails with the rule it broke.
validate("§523169263") is ErrorKind.CHARACTERS  # True
```

## Tutorial

### 1. Validate what the user typed

```python
from publicprojects_bulgaria_edinen_grazhdanski_nomer import is_valid, validate

typed = "7523169263"
if validate(typed) is None:
    # Accept the value.
    pass
assert is_valid(typed)
```

### 2. Tell the user what is wrong

```python
from publicprojects_bulgaria_edinen_grazhdanski_nomer import ErrorKind, validate

messages = {
    ErrorKind.CHARACTERS: "This number contains characters that are not allowed.",
    ErrorKind.LENGTH: "This number has the wrong number of characters.",
    ErrorKind.CHECKSUM: "This number looks mistyped: its check digit does not match.",
    ErrorKind.DATE: "The date of birth in this number is not a real date.",
    ErrorKind.STRUCTURE: "This number does not follow the issuing rules.",
}

error = validate("§523169263")
assert error is not None
assert messages[error] == "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```python
from publicprojects_bulgaria_edinen_grazhdanski_nomer import BulgariaEdinenGrazhdanskiNomer

number = BulgariaEdinenGrazhdanskiNomer.parse("7523169263")
assert number.value == "7523169263"
assert str(number) == "7523169263"
assert f"stored {len(number.value)} characters" == "stored 10 characters"
```

### 4. Normalize before storing

```python
from publicprojects_bulgaria_edinen_grazhdanski_nomer import compact

assert compact("7523169263") == "7523169263"
```

### 5. Check many values at once

```python
from publicprojects_bulgaria_edinen_grazhdanski_nomer import is_valid, validate

inputs = ["7523169263", "§523169263", ""]
accepted = [value for value in inputs if is_valid(value)]
assert accepted == ["7523169263"]

problems = sum(1 for value in inputs if validate(value) is not None)
assert problems == 2
```

### 6. Catch an invalid value

```python
from publicprojects_bulgaria_edinen_grazhdanski_nomer import (
    BulgariaEdinenGrazhdanskiNomer,
    ErrorKind,
    IdentifierError,
)

try:
    BulgariaEdinenGrazhdanskiNomer.parse("§523169263")
except IdentifierError as error:
    assert error.kind is ErrorKind.CHARACTERS
    assert str(error) == ErrorKind.CHARACTERS.description
else:
    raise AssertionError("expected IdentifierError")

assert BulgariaEdinenGrazhdanskiNomer.try_parse("§523169263") is None
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `7523169263` | `None` |
| `8032056031` | `None` |
| `8032056032` | `ErrorKind.CHECKSUM` |
| `8013326031` | `ErrorKind.DATE` |
| `803205603` | `ErrorKind.LENGTH` |
| `803205603x` | `ErrorKind.CHARACTERS` |
| `9921010012` | `None` |
| `0042290016` | `None` |
| `7501010010` | `None` |
| `0022290016` | `ErrorKind.DATE` |
| `7523169264` | `ErrorKind.CHECKSUM` |
| `§523169263` | `ErrorKind.CHARACTERS` |

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Validation rules

Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `803205603x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `803205603` |
| `ErrorKind.DATE` | the embedded date of birth is not a real calendar date | `8013326031` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8032056032` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value: str) -> ErrorKind | None` | Check a value; on failure, name the rule it broke. |
| `is_valid(value: str) -> bool` | Check a value when only yes or no matters. |
| `compact(value: str) -> str` | The normalized form that is validated and stored. |
| `BulgariaEdinenGrazhdanskiNomer` | A validated, immutable value: `BulgariaEdinenGrazhdanskiNomer(value)` or `BulgariaEdinenGrazhdanskiNomer.parse(value)` (raise `IdentifierError`), `BulgariaEdinenGrazhdanskiNomer.try_parse(value)` (returns `None`), `.value`, `str()`; equality, hashing and ordering use the compact form. |
| `ErrorKind` | Enum `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `.description` gives a fixed description. |
| `IdentifierError` | Raised by `parse`; `.kind` names the rule. Subclass of `ValueError`. |

A value that is not a `str` is a programming error, not invalid data: every function raises `TypeError` for it. Full documentation is in the docstrings (`help(publicprojects_bulgaria_edinen_grazhdanski_nomer)`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the docstrings and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Fully typed (`mypy --strict`), `ruff` clean; ASCII-only character tests (never `str.isdigit`, which accepts other scripts), as the Rust crate's byte tests.
- **Same as Rust.** Results match the Rust crate `bulgaria-edinen-grazhdanski-nomer` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
pytest                  # unit tests, worked examples and the README examples
mypy                    # strict type check of src and tests
ruff check && ruff format --check
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
