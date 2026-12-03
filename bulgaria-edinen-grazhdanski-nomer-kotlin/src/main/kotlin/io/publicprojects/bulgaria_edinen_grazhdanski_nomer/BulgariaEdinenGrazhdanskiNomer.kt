package io.publicprojects.bulgaria_edinen_grazhdanski_nomer

/**
 * A Uniform Civil Number (EGN) (Bulgaria) that has passed validate, held in its compact form; its
 * companion object holds the functions that validate one.
 *
 * Ten digits in the form YYMMDD-RRRGC: the first six encode the date of birth (with a month offset
 * of +20 for 19th-century births and +40 for 21st-century births), three regional/serial digits, a
 * gender digit (even for male, odd for female), and a weighted Modulus-10 check digit.
 *
 * Ten digits: YYMMDD with the century in the month (+20 for the 1800s, +40 for the 2000s), a
 * three-digit serial and a check digit, the weighted sum 2 4 8 5 10 9 7 3 6 modulo 11 (a remainder
 * of 10 gives 0).
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * The constructor is private: the only ways to make a value are [parse] and [parseOrNull], and
 * both validate first, so holding one proves the value is well formed. Equality uses the compact
 * form, so two spellings of the same identifier are equal. This is a plain class rather than a
 * value class so that Java callers see ordinary method names.
 *
 * This package is the Kotlin twin of the Rust crate `bulgaria-edinen-grazhdanski-nomer`: same
 * rules, same error kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * ```kotlin
 * BulgariaEdinenGrazhdanskiNomer.validate("7523169263") // null
 * BulgariaEdinenGrazhdanskiNomer.parse("7523169263").value // "7523169263"
 * ```
 *
 * @property value The identifier in its [compact] form.
 */
class BulgariaEdinenGrazhdanskiNomer private constructor(val value: String) : Comparable<BulgariaEdinenGrazhdanskiNomer> {
    /** True when both hold the same compact form. */
    override fun equals(other: Any?): Boolean = other is BulgariaEdinenGrazhdanskiNomer && value == other.value

    override fun hashCode(): Int = value.hashCode()

    /** Orders by the compact form. */
    override fun compareTo(other: BulgariaEdinenGrazhdanskiNomer): Int = value.compareTo(other.value)

    /** The [compact] form, without separators. */
    override fun toString(): String = value

    companion object {
        /**
         * Validates a Uniform Civil Number (EGN) (Bulgaria). The value is first
         * reduced to its [compact] form; the rules then run in order and the first one broken is
         * returned. The errors this identifier can report, in that order:
         *
         * - [ErrorKind.CHARACTERS]: a character outside the identifier's alphabet, such as a letter
         *   where only digits belong, a lower-case letter, or a symbol.
         * - [ErrorKind.LENGTH]: too few or too many characters once separators are removed.
         * - [ErrorKind.DATE]: the embedded date of birth is not a real calendar date.
         * - [ErrorKind.CHECKSUM]: the check digit or check letter does not match the rest of the
         *   number, which usually means a typing mistake.
         *
         * @param value the identifier as typed or stored, with or without separators
         * @return null when every rule passes, otherwise the first rule broken. A passing value is
         *     well formed; it is not proof that the identifier was issued.
         */
        @JvmStatic
        fun validate(value: String): ErrorKind? =
            // Separators are removed first, then the identifier's own rules run on what remains.
            validateCompact(compactUnchecked(value))

        /**
         * True when [validate] accepts the identifier.
         *
         * @param value the identifier as typed or stored
         */
        @JvmStatic
        fun isValid(value: String): Boolean = validate(value) == null

        /**
         * The identifier with its separators (space, dot, dash, slash) removed; nothing else is
         * touched.
         *
         * [validate] calls this first, and [BulgariaEdinenGrazhdanskiNomer] stores its result. It
         * never fails on a string: validation, not normalization, decides whether a value is
         * acceptable. Applying it twice gives the same result as applying it once.
         *
         * @param value the identifier as typed or stored
         * @return the compact form
         */
        @JvmStatic
        fun compact(value: String): String = compactUnchecked(value)

        /**
         * Validates the identifier and keeps its [compact] form.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier
         * @throws IdentifierException naming the first rule broken
         */
        @JvmStatic
        fun parse(value: String): BulgariaEdinenGrazhdanskiNomer {
            validate(value)?.let { throw IdentifierException(it) }
            return BulgariaEdinenGrazhdanskiNomer(compactUnchecked(value))
        }

        /**
         * Like [parse], but returns null instead of throwing for an invalid value.
         *
         * @param value the identifier as typed or stored
         * @return the validated identifier, or null
         */
        @JvmStatic
        fun parseOrNull(value: String): BulgariaEdinenGrazhdanskiNomer? = if (isValid(value)) BulgariaEdinenGrazhdanskiNomer(compactUnchecked(value)) else null

        // -------------------------------------------------------------------------------------
        // The validator. It receives the compact form and applies the scheme's rules in order,
        // returning the first rule broken, or null when every rule passes. It returns exactly
        // what the Rust crate's validator returns for the same input.

        private fun validateCompact(s: String): ErrorKind? {
            // Only digits (else CHARACTERS), exactly ten (else LENGTH).
            checkDigits(s, 10)?.let { return it }
            // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
            val d = digitsOf(s)
            // Positions 1-2 are the year within the century.
            val yy = field(s.substring(0, 2))
            // Positions 3-4 are the month plus a century offset.
            val monthField = field(s.substring(2, 4))
            // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
            // offset gives the real month; out-of-range values are caught by the date check below.
            val century: Int
            val month: Int
            if (monthField > 40) {
                century = 2000
                month = monthField - 40
            } else if (monthField > 20) {
                century = 1800
                month = monthField - 20
            } else {
                century = 1900
                month = monthField
            }
            // Positions 5-6 are the day; the full date must exist in that year (else DATE).
            if (!isCalendarDate(century + yy, month, field(s.substring(4, 6)))) {
                return ErrorKind.DATE
            }
            // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
            // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
            // written as 0 (the extra modulo 10 does exactly that).
            val check = weightedSum(d, intArrayOf(2, 4, 8, 5, 10, 9, 7, 3, 6)) % 11 % 10
            // The tenth digit must match; otherwise CHECKSUM.
            return if (check == d[9]) null else ErrorKind.CHECKSUM
        }

        /** Separators removed; see [compact]. */
        private fun compactUnchecked(value: String): String = stripSeparators(value)
    }
}

// ---------------------------------------------------------------------------------------------
// Private helpers. Each identifier package carries its own copy of the helpers it uses, so the
// packages share no code and have no dependencies beyond the Kotlin standard library.

/** The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched. */
private fun stripSeparators(value: String): String =
    value.filter { it != ' ' && it != '.' && it != '-' && it != '/' }

/** True when [s] is non-empty and every character is an ASCII digit. */
private fun isDigits(s: String): Boolean = s.isNotEmpty() && s.all { it in '0'..'9' }

/**
 * Every character a digit (else [ErrorKind.CHARACTERS]), and one of the allowed [lengths] (else
 * [ErrorKind.LENGTH]); null when both hold.
 */
private fun checkDigits(s: String, vararg lengths: Int): ErrorKind? = when {
    !isDigits(s) -> ErrorKind.CHARACTERS
    s.length in lengths -> null
    else -> ErrorKind.LENGTH
}

/** The value of each character of an all-digit string. */
private fun digitsOf(s: String): IntArray = IntArray(s.length) { s[it] - '0' }

/** The decimal value of an all-digit string; a value too large for a Long saturates. */
private fun number(s: String): Long {
    var n = 0L
    for (c in s) {
        val d = (c.code - '0'.code) and 0xFFFF
        n = if (n > (Long.MAX_VALUE - d) / 10) Long.MAX_VALUE else n * 10 + d
    }
    return n
}

/** The decimal value of a short all-digit field (a day, a month, a year). */
private fun field(s: String): Int = minOf(number(s), Int.MAX_VALUE.toLong()).toInt()

/** The sum of each digit times its weight, over as many digits as both lists have. */
private fun weightedSum(digits: IntArray, weights: IntArray): Int {
    var sum = 0
    for (i in 0 until minOf(digits.size, weights.size)) {
        sum += digits[i] * weights[i]
    }
    return sum
}

/** True when [year], [month] (1 to 12) and [day] name a real calendar day; the year is a full year. */
private fun isCalendarDate(year: Int, month: Int, day: Int): Boolean {
    val leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    val last = when (month) {
        1, 3, 5, 7, 8, 10, 12 -> 31
        4, 6, 9, 11 -> 30
        2 -> if (leap) 29 else 28
        else -> 0
    }
    return day in 1..last
}
