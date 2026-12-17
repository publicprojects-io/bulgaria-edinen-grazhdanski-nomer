package io.publicprojects.bulgaria_edinen_grazhdanski_nomer

import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer.Companion.compact
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer.Companion.isValid
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer.Companion.parse
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer.Companion.parseOrNull
import io.publicprojects.bulgaria_edinen_grazhdanski_nomer.BulgariaEdinenGrazhdanskiNomer.Companion.validate
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class BulgariaEdinenGrazhdanskiNomerTest {
    /** Every worked example in spec/index.md, with its documented result (null when valid). */
    private val worked: List<Pair<String, ErrorKind?>> = listOf(
            "7523169263" to null,
            "8032056031" to null,
            "8032056032" to ErrorKind.CHECKSUM,
            "8013326031" to ErrorKind.DATE,
            "803205603" to ErrorKind.LENGTH,
            "803205603x" to ErrorKind.CHARACTERS,
            "9921010012" to null,
            "0042290016" to null,
            "7501010010" to null,
            "0022290016" to ErrorKind.DATE,
            "7523169264" to ErrorKind.CHECKSUM,
            "\u00a7523169263" to ErrorKind.CHARACTERS,
    )

    /** Asserts the result of validate for one value; a null expected kind means valid. */
    private fun expect(value: String, expected: ErrorKind?) {
        assertEquals(expected, validate(value), value)
    }

    @Test
    fun exampleIsValidAndEveryConstructorAgrees() {
        expect("7523169263", null)
        assertTrue(isValid("7523169263"))
        val id = parse("7523169263")
        assertEquals(compact("7523169263"), id.value)
        assertEquals("7523169263", id.value)
        assertEquals(id.value, id.toString())
        assertEquals(id, parseOrNull("7523169263"))
        assertEquals(id.hashCode(), assertNotNull(parseOrNull("7523169263")).hashCode())
        assertEquals(0, id.compareTo(parse("7523169263")))
    }

    @Test
    fun workedExamples() {
        for ((value, expected) in worked) {
            expect(value, expected)
            assertEquals(expected == null, isValid(value), value)
            if (expected == null) {
                assertEquals(compact(value), parse(value).value, value)
            } else {
                val thrown = assertFailsWith<IdentifierException>(value) { parse(value) }
                assertEquals(expected, thrown.kind, value)
                assertNull(parseOrNull(value), value)
            }
        }
    }

    @Test
    fun compactIsIdempotent() {
        for ((value, expected) in worked) {
            val once = compact(value)
            assertEquals(once, compact(once), value)
            expect(once, expected)
        }
    }

    @Test
    fun validationIsTotal() {
        val chars = "7523169263".codePoints().toArray().map { String(Character.toChars(it)) }
        for (i in chars.indices) {
            for (replacement in listOf("\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " ")) {
                val value = chars.toMutableList().also { it[i] = replacement }.joinToString("")
                validate(value)
                compact(value)
            }
        }
        for (i in 0 until chars.size - 1) {
            for (replacement in listOf("\u00e9", "\u00df", "\u00d1", "\ud835\udfd8")) {
                val value = chars.subList(0, i).joinToString("") + replacement +
                    chars.subList(i + 2, chars.size).joinToString("")
                validate(value)
            }
        }
        for (n in 0 until 40) {
            for (c in listOf("0", "9", "A", "\u00e9", "\u20ac", "\u00a7")) {
                validate(c.repeat(n))
            }
        }
    }

    @Test
    fun errorsNameTheRuleAndNeverEchoTheInput() {
        expect("\u00a7523169263", ErrorKind.CHARACTERS)
        val thrown = assertFailsWith<IdentifierException> { parse("\u00a7523169263") }
        assertEquals(ErrorKind.CHARACTERS, thrown.kind)
        assertEquals(ErrorKind.CHARACTERS.description, thrown.message)
        assertFalse(assertNotNull(thrown.message).contains("\u00a7"))
        assertEquals("the check digit or check letter does not match", ErrorKind.CHECKSUM.description)
        assertEquals(
            listOf(ErrorKind.CHARACTERS, ErrorKind.LENGTH, ErrorKind.CHECKSUM, ErrorKind.DATE, ErrorKind.STRUCTURE),
            ErrorKind.entries.toList(),
        )
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    @Test
    fun checksCenturyMonthsAndRemainderTen() {
        expect("9921010012", null)
        expect("0042290016", null)
        expect("7501010010", null)
        expect("0022290016", ErrorKind.DATE)
        expect("7523169264", ErrorKind.CHECKSUM)
    }
}
