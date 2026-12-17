# bulgaria-edinen-grazhdanski-nomer-with-ruby

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust): same rules, same results.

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
gem install publicprojects-bulgaria-edinen-grazhdanski-nomer
```

Or in a Gemfile:

```ruby
gem "publicprojects-bulgaria-edinen-grazhdanski-nomer"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/bulgaria_edinen_grazhdanski_nomer"`; everything lives in the module `PublicProjects::BulgariaEdinenGrazhdanskiNomer`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/bulgaria_edinen_grazhdanski_nomer"

# A well-formed value passes.
PublicProjects::BulgariaEdinenGrazhdanskiNomer.validate("7523169263") # => nil
PublicProjects::BulgariaEdinenGrazhdanskiNomer.valid?("7523169263") # => true

# A malformed value fails with the rule it broke.
PublicProjects::BulgariaEdinenGrazhdanskiNomer.validate("§523169263") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/bulgaria_edinen_grazhdanski_nomer"

typed = "7523169263"
PublicProjects::BulgariaEdinenGrazhdanskiNomer.validate(typed) # => nil
PublicProjects::BulgariaEdinenGrazhdanskiNomer.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/bulgaria_edinen_grazhdanski_nomer"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::BulgariaEdinenGrazhdanskiNomer.validate("§523169263")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/bulgaria_edinen_grazhdanski_nomer"

number = PublicProjects::BulgariaEdinenGrazhdanskiNomer::Identifier.parse("7523169263")
number.value # => "7523169263"
number.to_s # => "7523169263"
"stored #{number.value.length} characters" # => "stored 10 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/bulgaria_edinen_grazhdanski_nomer"

PublicProjects::BulgariaEdinenGrazhdanskiNomer.compact("7523169263") # => "7523169263"
```

### 5. Check many values at once

```ruby
require "publicprojects/bulgaria_edinen_grazhdanski_nomer"

inputs = ["7523169263", "§523169263", ""]
inputs.select { |value| PublicProjects::BulgariaEdinenGrazhdanskiNomer.valid?(value) } # => ["7523169263"]
inputs.count { |value| PublicProjects::BulgariaEdinenGrazhdanskiNomer.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/bulgaria_edinen_grazhdanski_nomer"

error =
  begin
    PublicProjects::BulgariaEdinenGrazhdanskiNomer::Identifier.parse("§523169263")
  rescue PublicProjects::BulgariaEdinenGrazhdanskiNomer::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::BulgariaEdinenGrazhdanskiNomer.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::BulgariaEdinenGrazhdanskiNomer::Identifier.try_parse("§523169263") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `7523169263` | `nil` |
| `8032056031` | `nil` |
| `8032056032` | `:checksum` |
| `8013326031` | `:date` |
| `803205603` | `:length` |
| `803205603x` | `:characters` |
| `9921010012` | `nil` |
| `0042290016` | `nil` |
| `7501010010` | `nil` |
| `0022290016` | `:date` |
| `7523169264` | `:checksum` |
| `§523169263` | `:characters` |

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Validation rules

Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `803205603x` |
| `:length` | too few or too many characters once separators are removed | `803205603` |
| `:date` | the embedded date of birth is not a real calendar date | `8013326031` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8032056032` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::BulgariaEdinenGrazhdanskiNomer.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::BulgariaEdinenGrazhdanskiNomer.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::BulgariaEdinenGrazhdanskiNomer.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::BulgariaEdinenGrazhdanskiNomer.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::BulgariaEdinenGrazhdanskiNomer::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::BulgariaEdinenGrazhdanskiNomer::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::BulgariaEdinenGrazhdanskiNomer::KINDS` | The five error kinds, in order. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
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
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
