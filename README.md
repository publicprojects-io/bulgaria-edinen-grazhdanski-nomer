# Uniform Civil Number (EGN) (Bulgaria)

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Bulgaria (България), ISO 3166 code `BG` |
| Identifier | Uniform Civil Number (EGN) |
| Native name | Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) |
| Example | `7523169263` (compact form `7523169263`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Date`, `Checksum` |

Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.

**Where to find it:** Bulgarian national identity card (Лична карта), passport, driving licence, and birth certificate.

## Format and validation rules

**Format:** 10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

**Rules:** Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/bulgaria-edinen-grazhdanski-nomer-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/bulgaria-edinen-grazhdanski-nomer-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/bulgaria-edinen-grazhdanski-nomer-with-specifications/test-vectors.json)
- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`bulgaria-edinen-grazhdanski-nomer-c`](bulgaria-edinen-grazhdanski-nomer-c/) | [README](bulgaria-edinen-grazhdanski-nomer-c/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-c/spec/index.md) |
| C++ | [`bulgaria-edinen-grazhdanski-nomer-cpp`](bulgaria-edinen-grazhdanski-nomer-cpp/) | [README](bulgaria-edinen-grazhdanski-nomer-cpp/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-cpp/spec/index.md) |
| C# | [`bulgaria-edinen-grazhdanski-nomer-csharp`](bulgaria-edinen-grazhdanski-nomer-csharp/) | [README](bulgaria-edinen-grazhdanski-nomer-csharp/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-csharp/spec/index.md) |
| Elixir | [`bulgaria-edinen-grazhdanski-nomer-elixir`](bulgaria-edinen-grazhdanski-nomer-elixir/) | [README](bulgaria-edinen-grazhdanski-nomer-elixir/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-elixir/spec/index.md) |
| Go | [`bulgaria-edinen-grazhdanski-nomer-go`](bulgaria-edinen-grazhdanski-nomer-go/) | [README](bulgaria-edinen-grazhdanski-nomer-go/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-go/spec/index.md) |
| Java | [`bulgaria-edinen-grazhdanski-nomer-java`](bulgaria-edinen-grazhdanski-nomer-java/) | [README](bulgaria-edinen-grazhdanski-nomer-java/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-java/spec/index.md) |
| JavaScript | [`bulgaria-edinen-grazhdanski-nomer-javascript`](bulgaria-edinen-grazhdanski-nomer-javascript/) | [README](bulgaria-edinen-grazhdanski-nomer-javascript/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-javascript/spec/index.md) |
| Kotlin | [`bulgaria-edinen-grazhdanski-nomer-kotlin`](bulgaria-edinen-grazhdanski-nomer-kotlin/) | [README](bulgaria-edinen-grazhdanski-nomer-kotlin/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-kotlin/spec/index.md) |
| PHP | [`bulgaria-edinen-grazhdanski-nomer-php`](bulgaria-edinen-grazhdanski-nomer-php/) | [README](bulgaria-edinen-grazhdanski-nomer-php/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-php/spec/index.md) |
| Python | [`bulgaria-edinen-grazhdanski-nomer-python`](bulgaria-edinen-grazhdanski-nomer-python/) | [README](bulgaria-edinen-grazhdanski-nomer-python/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-python/spec/index.md) |
| Ruby | [`bulgaria-edinen-grazhdanski-nomer-ruby`](bulgaria-edinen-grazhdanski-nomer-ruby/) | [README](bulgaria-edinen-grazhdanski-nomer-ruby/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-ruby/spec/index.md) |
| Rust | [`bulgaria-edinen-grazhdanski-nomer-rust`](bulgaria-edinen-grazhdanski-nomer-rust/) | [README](bulgaria-edinen-grazhdanski-nomer-rust/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-rust/spec/index.md) |
| Swift | [`bulgaria-edinen-grazhdanski-nomer-swift`](bulgaria-edinen-grazhdanski-nomer-swift/) | [README](bulgaria-edinen-grazhdanski-nomer-swift/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-swift/spec/index.md) |
| TypeScript | [`bulgaria-edinen-grazhdanski-nomer-typescript`](bulgaria-edinen-grazhdanski-nomer-typescript/) | [README](bulgaria-edinen-grazhdanski-nomer-typescript/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-typescript/spec/index.md) |
| Zig | [`bulgaria-edinen-grazhdanski-nomer-zig`](bulgaria-edinen-grazhdanski-nomer-zig/) | [README](bulgaria-edinen-grazhdanski-nomer-zig/README.md) | [spec](bulgaria-edinen-grazhdanski-nomer-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
