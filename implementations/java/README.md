# bulgaria-edinen-grazhdanski-nomer-with-java

Validate the **Uniform Civil Number (EGN)** of **Bulgaria** — Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN) (България) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`bulgaria-edinen-grazhdanski-nomer`](https://github.com/publicprojects-io/bulgaria-edinen-grazhdanski-nomer/tree/main/implementations/rust): same rules, same results.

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

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>bulgaria-edinen-grazhdanski-nomer-with-java</artifactId>
  <version>0.1.1</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:bulgaria-edinen-grazhdanski-nomer-with-java:0.1.1")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.bulgaria_edinen_grazhdanski_nomer` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer;

// A well-formed value passes.
BulgariaEdinenGrazhdanskiNomer.validate("7523169263"); // Optional.empty
BulgariaEdinenGrazhdanskiNomer.isValid("7523169263"); // true

// A malformed value fails with the rule it broke.
BulgariaEdinenGrazhdanskiNomer.validate("\u00a7523169263"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.ErrorKind;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "7523169263";
if (BulgariaEdinenGrazhdanskiNomer.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(BulgariaEdinenGrazhdanskiNomer.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.ErrorKind;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
        case CHARACTERS -> "This number contains characters that are not allowed.";
        case LENGTH -> "This number has the wrong number of characters.";
        case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
        case DATE -> "The date of birth in this number is not a real date.";
        case STRUCTURE -> "This number does not follow the issuing rules.";
};

Optional<ErrorKind> error = BulgariaEdinenGrazhdanskiNomer.validate("\u00a7523169263");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.ErrorKind;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

BulgariaEdinenGrazhdanskiNomer id = BulgariaEdinenGrazhdanskiNomer.parse("7523169263");
assertEquals("7523169263", id.value());
assertEquals("stored 10 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.ErrorKind;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("7523169263", BulgariaEdinenGrazhdanskiNomer.compact("7523169263"));
```

### 5. Check many values at once

```java
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.ErrorKind;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("7523169263", "\u00a7523169263", "");
List<String> accepted = inputs.stream().filter(BulgariaEdinenGrazhdanskiNomer::isValid).toList();
assertEquals(List.of("7523169263"), accepted);

long problems = inputs.stream().map(BulgariaEdinenGrazhdanskiNomer::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.ErrorKind;
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> BulgariaEdinenGrazhdanskiNomer.parse("\u00a7523169263"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(BulgariaEdinenGrazhdanskiNomer.tryParse("\u00a7523169263").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `7523169263` | `Optional.empty()` |
| `8032056031` | `Optional.empty()` |
| `8032056032` | `Optional.of(ErrorKind.CHECKSUM)` |
| `8013326031` | `Optional.of(ErrorKind.DATE)` |
| `803205603` | `Optional.of(ErrorKind.LENGTH)` |
| `803205603x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `9921010012` | `Optional.empty()` |
| `0042290016` | `Optional.empty()` |
| `7501010010` | `Optional.empty()` |
| `0022290016` | `Optional.of(ErrorKind.DATE)` |
| `7523169264` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§523169263` | `Optional.of(ErrorKind.CHARACTERS)` |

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
| `BulgariaEdinenGrazhdanskiNomer.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `BulgariaEdinenGrazhdanskiNomer.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `BulgariaEdinenGrazhdanskiNomer.compact(String) : String` | The normalized form that is validated and stored. |
| `BulgariaEdinenGrazhdanskiNomer` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `IllegalArgumentException`. |

A null string is a programming error, not invalid data: every method throws `NullPointerException` for it. Full documentation is in the Javadoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Javadoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `-Xlint:all -Werror`; the class is final and immutable.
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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [Unique citizenship number](https://en.wikipedia.org/wiki/Unique_citizenship_number)
- [Specification](spec/index.md)
- Lily Design System `bulgaria-edinen-grazhdanski-nomer-input` and `bulgaria-edinen-grazhdanski-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
