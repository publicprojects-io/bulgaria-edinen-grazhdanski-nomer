# bulgaria-edinen-grazhdanski-nomer-with-c

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust): same rules, same results.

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

Copy `include/bulgaria_edinen_grazhdanski_nomer.h` and `src/bulgaria_edinen_grazhdanski_nomer.c` into your project, or build the static library:

```sh
make            # build/libbulgaria_edinen_grazhdanski_nomer.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "bulgaria_edinen_grazhdanski_nomer.h"`.

## Quick start

```c
#include "bulgaria_edinen_grazhdanski_nomer.h"

/* A well-formed value passes. */
bulgaria_edinen_grazhdanski_nomer_validate("7523169263"); /* BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK */
bulgaria_edinen_grazhdanski_nomer_is_valid("7523169263"); /* true */

/* A malformed value fails with the rule it broke. */
bulgaria_edinen_grazhdanski_nomer_validate("§523169263"); /* BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "bulgaria_edinen_grazhdanski_nomer.h"

void example_validate(void) {
    const char *typed = "7523169263";
    if (bulgaria_edinen_grazhdanski_nomer_validate(typed) == BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK) {
        /* Accept the value. */
    }
    assert(bulgaria_edinen_grazhdanski_nomer_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "bulgaria_edinen_grazhdanski_nomer.h"

static const char *message(bulgaria_edinen_grazhdanski_nomer_result result) {
    switch (result) {
    case BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK:
        return "";
    case BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case BULGARIA_EDINEN_GRAZHDANSKI_NOMER_LENGTH:
        return "This number has the wrong number of characters.";
    case BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case BULGARIA_EDINEN_GRAZHDANSKI_NOMER_DATE:
        return "The date of birth in this number is not a real date.";
    case BULGARIA_EDINEN_GRAZHDANSKI_NOMER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(bulgaria_edinen_grazhdanski_nomer_validate("§523169263")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "bulgaria_edinen_grazhdanski_nomer.h"

void example_parse(void) {
    bulgaria_edinen_grazhdanski_nomer_value id;
    if (bulgaria_edinen_grazhdanski_nomer_parse("7523169263", &id) == BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "7523169263") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "bulgaria_edinen_grazhdanski_nomer.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = bulgaria_edinen_grazhdanski_nomer_compact("7523169263", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "7523169263") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "bulgaria_edinen_grazhdanski_nomer.h"

void example_many(void) {
    const char *inputs[] = {"7523169263", "§523169263", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (bulgaria_edinen_grazhdanski_nomer_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "bulgaria_edinen_grazhdanski_nomer.h"

void example_describe(void) {
    bulgaria_edinen_grazhdanski_nomer_result result = bulgaria_edinen_grazhdanski_nomer_validate("§523169263");
    assert(result == BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(bulgaria_edinen_grazhdanski_nomer_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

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

## Format

10 digits: the first 6 are the date of birth (YYMMDD), the next 3 encode area and birth order (ninth digit even for boy, odd for girl), and the tenth is a check digit.

## Validation rules

Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder of 10 gives 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `803205603x` |
| `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_LENGTH` | too few or too many characters once separators are removed | `803205603` |
| `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_DATE` | the embedded date of birth is not a real calendar date | `8013326031` |
| `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8032056032` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `bulgaria_edinen_grazhdanski_nomer_result bulgaria_edinen_grazhdanski_nomer_validate(const char *value)` | Check a value: `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK`, or the kind of the first rule it broke. |
| `bool bulgaria_edinen_grazhdanski_nomer_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t bulgaria_edinen_grazhdanski_nomer_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `bulgaria_edinen_grazhdanski_nomer_validate_n`, `bulgaria_edinen_grazhdanski_nomer_is_valid_n`, `bulgaria_edinen_grazhdanski_nomer_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `bulgaria_edinen_grazhdanski_nomer_result bulgaria_edinen_grazhdanski_nomer_parse(const char *value, bulgaria_edinen_grazhdanski_nomer_value *out)` | Validate and keep the compact form in a `bulgaria_edinen_grazhdanski_nomer_value`. |
| `const char *bulgaria_edinen_grazhdanski_nomer_describe(bulgaria_edinen_grazhdanski_nomer_result result)` | A short description of the rule, which never contains any part of the input. |
| `bulgaria_edinen_grazhdanski_nomer_result` | `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK` (0), `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS`, `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_LENGTH`, `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHECKSUM`, `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_DATE`, `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `bulgaria_edinen_grazhdanski_nomer_` or `BULGARIA_EDINEN_GRAZHDANSKI_NOMER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/bulgaria_edinen_grazhdanski_nomer.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
