# bulgaria-edinen-grazhdanski-nomer-with-php

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in PHP.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The PHP twin of the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust): same rules, same results.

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
composer require publicprojects/bulgaria-edinen-grazhdanski-nomer-with-php
```

The package needs PHP 8.1 or later and no extension beyond the core. Its namespace is `PublicProjects\BulgariaEdinenGrazhdanskiNomer`, so it can be used alongside the other identifier packages of this family.

## Quick start

```php
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\BulgariaEdinenGrazhdanskiNomer;

// A well-formed value passes.
BulgariaEdinenGrazhdanskiNomer::validate('7523169263'); // null
BulgariaEdinenGrazhdanskiNomer::isValid('7523169263'); // true

// A malformed value fails with the rule it broke.
BulgariaEdinenGrazhdanskiNomer::validate('§523169263'); // ErrorKind::Characters
```

## Tutorial

### 1. Validate what the user typed

```php
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\BulgariaEdinenGrazhdanskiNomer;

$typed = '7523169263';
if (BulgariaEdinenGrazhdanskiNomer::validate($typed) === null) {
    // Accept the value.
    echo "accepted\n";
}

// Prints:
// accepted
```

### 2. Tell the user what is wrong

```php
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\BulgariaEdinenGrazhdanskiNomer;
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\ErrorKind;

$message = fn (ErrorKind $error): string => match ($error) {
    ErrorKind::Characters => 'This number contains characters that are not allowed.',
    ErrorKind::Length => 'This number has the wrong number of characters.',
    ErrorKind::Checksum => 'This number looks mistyped: its check digit does not match.',
    ErrorKind::Date => 'The date of birth in this number is not a real date.',
    ErrorKind::Structure => 'This number does not follow the issuing rules.',
};

$error = BulgariaEdinenGrazhdanskiNomer::validate('§523169263');
if ($error !== null) {
    echo $message($error), "\n";
}

// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```php
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\BulgariaEdinenGrazhdanskiNomer;

$id = BulgariaEdinenGrazhdanskiNomer::parse('7523169263');
echo $id, "\n";
echo 'stored ', strlen($id->value()), " characters\n";

// Prints:
// 7523169263
// stored 10 characters
```

### 4. Normalize before storing

```php
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\BulgariaEdinenGrazhdanskiNomer;

echo BulgariaEdinenGrazhdanskiNomer::compact('7523169263'), "\n";

// Prints:
// 7523169263
```

### 5. Check many values at once

```php
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\BulgariaEdinenGrazhdanskiNomer;

$inputs = ['7523169263', '§523169263', ''];
$accepted = array_values(array_filter($inputs, BulgariaEdinenGrazhdanskiNomer::isValid(...)));
$problems = count($inputs) - count($accepted);
echo count($accepted), ' ', $problems, "\n";

// Prints:
// 1 2
```

### 6. Catch an invalid value

```php
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\BulgariaEdinenGrazhdanskiNomer;
use PublicProjects\BulgariaEdinenGrazhdanskiNomer\IdentifierException;

try {
    BulgariaEdinenGrazhdanskiNomer::parse('§523169263');
} catch (IdentifierException $e) {
    echo $e->kind()->name, "\n";
    echo $e->getMessage(), "\n";
}
echo BulgariaEdinenGrazhdanskiNomer::tryParse('§523169263') === null ? 'null' : 'parsed', "\n";

// Prints:
// Characters
// characters that cannot appear in this identifier
// null
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `7523169263` | `null` |
| `8032056031` | `null` |
| `8032056032` | `ErrorKind::Checksum` |
| `8013326031` | `ErrorKind::Date` |
| `803205603` | `ErrorKind::Length` |
| `803205603x` | `ErrorKind::Characters` |
| `9921010012` | `null` |
| `0042290016` | `null` |
| `7501010010` | `null` |
| `0022290016` | `ErrorKind::Date` |
| `7523169264` | `ErrorKind::Checksum` |
| `§523169263` | `ErrorKind::Characters` |

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Validation rules

Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind::Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `803205603x` |
| `ErrorKind::Length` | too few or too many characters once separators are removed | `803205603` |
| `ErrorKind::Date` | the embedded date of birth is not a real calendar date | `8013326031` |
| `ErrorKind::Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8032056032` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `BulgariaEdinenGrazhdanskiNomer::validate(string $value): ?ErrorKind` | Check a value; on failure, name the rule it broke. |
| `BulgariaEdinenGrazhdanskiNomer::isValid(string $value): bool` | Check a value when only yes or no matters. |
| `BulgariaEdinenGrazhdanskiNomer::compact(string $value): string` | The normalized form that is validated and stored. |
| `BulgariaEdinenGrazhdanskiNomer` | A validated value: `parse` (throws), `tryParse` (returns `null`), `value`, `__toString`, `equals`, `jsonSerialize`. |
| `ErrorKind` | A string-backed enum: `Characters`, `Length`, `Checksum`, `Date`, `Structure`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `InvalidArgumentException`. |

Every method takes a `string` under `declare(strict_types=1)`; a non-string is a `TypeError`, not invalid data. Full documentation is in the PHPDoc comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the PHPDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `declare(strict_types=1)` in every file; checked by PHPStan at its highest level; the class is final and immutable.
- **Bytes, like Rust.** PHP strings are bytes, as Rust's are, so the validator reads them byte by byte with ASCII-only tests; no `mbstring` needed.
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
composer install
vendor/bin/phpunit   # unit tests, worked examples and the README examples
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
