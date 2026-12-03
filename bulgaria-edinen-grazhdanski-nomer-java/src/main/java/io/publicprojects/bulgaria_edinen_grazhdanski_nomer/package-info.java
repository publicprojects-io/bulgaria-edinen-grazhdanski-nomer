/**
 * Validate the Uniform Civil Number (EGN) of Bulgaria (Единен граждански номер (ЕГН) / Edinen grazhdanski nomer (EGN)).
 *
 * <p>Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset
 * of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a
 * gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.
 *
 * <p>Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a
 * three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder
 * of 10 gives 0).
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#DATE}: the embedded date of birth is not a real calendar date.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code bulgaria-edinen-grazhdanski-nomer}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.bulgaria_edinen_grazhdanski_nomer;
