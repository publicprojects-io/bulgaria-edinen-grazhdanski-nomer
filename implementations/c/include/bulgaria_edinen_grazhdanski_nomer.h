/**
 * @file bulgaria_edinen_grazhdanski_nomer.h
 * @brief Validate the Uniform Civil Number (EGN) of Bulgaria (Единен граждански номер (ЕГН) /
 *     Edinen grazhdanski nomer (EGN)).
 *
 * Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset
 * of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a
 * gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.
 *
 * Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a
 * three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder
 * of 10 gives 0).
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS: a character outside the identifier's alphabet,
 *   such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - BULGARIA_EDINEN_GRAZHDANSKI_NOMER_LENGTH: too few or too many characters once separators are
 *   removed.
 * - BULGARIA_EDINEN_GRAZHDANSKI_NOMER_DATE: the embedded date of birth is not a real calendar date.
 * - BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHECKSUM: the check digit or check letter does not match the
 *   rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * Strings are NUL-terminated and read as bytes (UTF-8), exactly as the Rust crate reads its
 * &str. Every function is total: it returns for any string of any length and any bytes, never
 * reads or writes out of bounds, and keeps no state, so it is safe to call from any thread.
 *
 * This library is the C twin of the Rust crate bulgaria-edinen-grazhdanski-nomer: same rules, same
 * error kinds, same worked examples. The contract is in spec/index.md.
 */
#ifndef BULGARIA_EDINEN_GRAZHDANSKI_NOMER_H
#define BULGARIA_EDINEN_GRAZHDANSKI_NOMER_H

#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * The result of validation: BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK, or why the identifier failed
 * (which rule it broke).
 *
 * The error kinds are the same in every identifier library of this family, and match the Rust
 * crates' Error variants. Describe one with bulgaria_edinen_grazhdanski_nomer_describe(); the
 * description never contains any part of the input, so it is safe to log.
 */
typedef enum bulgaria_edinen_grazhdanski_nomer_result {
    /** Every rule passes: the value is well formed. */
    BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK = 0,
    /**
     * Characters: Characters that cannot appear in this identifier. For this identifier: a
     * character outside the identifier's alphabet, such as a letter where only digits belong, a
     * lower-case letter, or a symbol.
     */
    BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS = 1,
    /**
     * Length: The wrong number of characters. For this identifier: too few or too many characters
     * once separators are removed.
     */
    BULGARIA_EDINEN_GRAZHDANSKI_NOMER_LENGTH = 2,
    /**
     * Checksum: The check digit or check letter does not match. For this identifier: the check
     * digit or check letter does not match the rest of the number, which usually means a typing
     * mistake.
     */
    BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHECKSUM = 3,
    /**
     * Date: An embedded date of birth that is not a real calendar date. For this identifier: the
     * embedded date of birth is not a real calendar date.
     */
    BULGARIA_EDINEN_GRAZHDANSKI_NOMER_DATE = 4,
    /**
     * Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
     * impossible serial). Never reported by this identifier; it exists so that every identifier
     * package has the same error kinds.
     */
    BULGARIA_EDINEN_GRAZHDANSKI_NOMER_STRUCTURE = 5,
} bulgaria_edinen_grazhdanski_nomer_result;

/**
 * The size of bulgaria_edinen_grazhdanski_nomer_value::compact: longer than the compact form of any
 * valid value.
 */
#define BULGARIA_EDINEN_GRAZHDANSKI_NOMER_VALUE_CAPACITY 64

/**
 * A Uniform Civil Number (EGN) (Bulgaria) that has passed
 * bulgaria_edinen_grazhdanski_nomer_validate(), held in its compact form. Make one with
 * bulgaria_edinen_grazhdanski_nomer_parse(); two spellings of one identifier give equal compact
 * strings (compare them with strcmp).
 */
typedef struct bulgaria_edinen_grazhdanski_nomer_value {
    /** The compact form, NUL-terminated. */
    char compact[BULGARIA_EDINEN_GRAZHDANSKI_NOMER_VALUE_CAPACITY];
} bulgaria_edinen_grazhdanski_nomer_value;

/**
 * Validates a Uniform Civil Number (EGN) (Bulgaria). The value is first reduced to its compact form
 * (see bulgaria_edinen_grazhdanski_nomer_compact()); the rules then run in order and the first one
 * broken is returned. A passing value is well formed; it is not proof that the identifier was
 * issued.
 *
 * @param value A NUL-terminated string, read as UTF-8 bytes. NULL is rejected as
 *              BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS.
 * @return BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK when every rule passes, otherwise the kind of the
 *     first rule broken.
 */
bulgaria_edinen_grazhdanski_nomer_result bulgaria_edinen_grazhdanski_nomer_validate(const char *value);

/**
 * True when bulgaria_edinen_grazhdanski_nomer_validate() returns
 * BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK.
 *
 * @param value A NUL-terminated string, or NULL (which is not valid).
 */
bool bulgaria_edinen_grazhdanski_nomer_is_valid(const char *value);

/**
 * As bulgaria_edinen_grazhdanski_nomer_validate(), for a string given by its bytes and length
 * rather than NUL-terminated, so
 * it may contain NUL bytes (which no identifier allows).
 *
 * @param value  The bytes of the string; NULL is rejected as
 *               BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS.
 * @param length The number of bytes.
 */
bulgaria_edinen_grazhdanski_nomer_result bulgaria_edinen_grazhdanski_nomer_validate_n(const char *value, size_t length);

/**
 * True when bulgaria_edinen_grazhdanski_nomer_validate_n() returns
 * BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK.
 *
 * @param value  The bytes of the string, or NULL (which is not valid).
 * @param length The number of bytes.
 */
bool bulgaria_edinen_grazhdanski_nomer_is_valid_n(const char *value, size_t length);

/**
 * Writes the form that is validated and stored. The identifier with its separators (space, dot,
 * dash, slash) removed; nothing else is touched. It never fails: validation, not normalization,
 * decides whether a value is acceptable. Applying it twice gives the same result as applying it
 * once.
 *
 * It behaves like snprintf: it returns the length of the whole compact form (without the NUL)
 * and, when out_size is not zero, writes as much of it as fits in out_size - 1 bytes followed by
 * a NUL. The result was cut short exactly when the return value is out_size or more; a cut may
 * fall inside a multi-byte character. Nothing is written when out_size is zero.
 *
 * @param value    A NUL-terminated string; NULL compacts to the empty string.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t bulgaria_edinen_grazhdanski_nomer_compact(const char *value, char *out, size_t out_size);

/**
 * As bulgaria_edinen_grazhdanski_nomer_compact(), for a string given by its bytes and length rather
 * than NUL-terminated. A NUL
 * byte in the value is kept in the compact form like any other non-separator byte, so use the
 * returned length rather than strlen on the result.
 *
 * @param value    The bytes of the string; NULL compacts to the empty string.
 * @param length   The number of bytes.
 * @param out      The buffer to write to; may be NULL (nothing is written).
 * @param out_size The size of out in bytes.
 * @return The length of the compact form, which may be more than out_size - 1.
 */
size_t bulgaria_edinen_grazhdanski_nomer_compact_n(const char *value, size_t length, char *out, size_t out_size);

/**
 * Validates the value as bulgaria_edinen_grazhdanski_nomer_validate() does and, when it is valid,
 * keeps its compact form.
 *
 * @param value A NUL-terminated string, or NULL (rejected as
 *              BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS).
 * @param out   Receives the compact form when the result is BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK,
 *              and the empty string
 *              otherwise; NULL is rejected as BULGARIA_EDINEN_GRAZHDANSKI_NOMER_CHARACTERS.
 * @return The same result as bulgaria_edinen_grazhdanski_nomer_validate().
 */
bulgaria_edinen_grazhdanski_nomer_result bulgaria_edinen_grazhdanski_nomer_parse(const char *value, bulgaria_edinen_grazhdanski_nomer_value *out);

/**
 * A short lower-case description of a result, the same text as the Rust crate's Display for
 * the matching Error (and "valid" for BULGARIA_EDINEN_GRAZHDANSKI_NOMER_OK). It never contains any
 * part of the input.
 *
 * @param result A bulgaria_edinen_grazhdanski_nomer_result value.
 * @return A static string; "unknown result" for a value outside the enum.
 */
const char *bulgaria_edinen_grazhdanski_nomer_describe(bulgaria_edinen_grazhdanski_nomer_result result);

#ifdef __cplusplus
}
#endif

#endif /* BULGARIA_EDINEN_GRAZHDANSKI_NOMER_H */
