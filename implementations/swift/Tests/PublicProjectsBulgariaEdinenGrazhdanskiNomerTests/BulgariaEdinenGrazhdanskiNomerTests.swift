import Foundation
import XCTest
import PublicProjectsBulgariaEdinenGrazhdanskiNomer

final class BulgariaEdinenGrazhdanskiNomerTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("7523169263", nil),
        ("8032056031", nil),
        ("8032056032", .checksum),
        ("8013326031", .date),
        ("803205603", .length),
        ("803205603x", .characters),
        ("9921010012", nil),
        ("0042290016", nil),
        ("7501010010", nil),
        ("0022290016", .date),
        ("7523169264", .checksum),
        ("§523169263", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(BulgariaEdinenGrazhdanskiNomer.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("7523169263", nil)
        XCTAssertTrue(BulgariaEdinenGrazhdanskiNomer.isValid("7523169263"))
        let id = try BulgariaEdinenGrazhdanskiNomer.parse("7523169263")
        sameBytes(id.value, BulgariaEdinenGrazhdanskiNomer.compact("7523169263"))
        sameBytes(id.value, "7523169263")
        sameBytes(id.description, id.value)
        XCTAssertEqual(BulgariaEdinenGrazhdanskiNomer("7523169263"), id)
        XCTAssertEqual(BulgariaEdinenGrazhdanskiNomer(id.description), id)
        XCTAssertEqual(try BulgariaEdinenGrazhdanskiNomer.parse(BulgariaEdinenGrazhdanskiNomer.compact("7523169263")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try BulgariaEdinenGrazhdanskiNomer.parse(BulgariaEdinenGrazhdanskiNomer.compact("7523169263"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"7523169263\"]")
        XCTAssertEqual(try JSONDecoder().decode([BulgariaEdinenGrazhdanskiNomer].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([BulgariaEdinenGrazhdanskiNomer].self, from: Data("[\"§523169263\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(BulgariaEdinenGrazhdanskiNomer.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(BulgariaEdinenGrazhdanskiNomer(value) == nil, want != nil)
            do {
                let id = try BulgariaEdinenGrazhdanskiNomer.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, BulgariaEdinenGrazhdanskiNomer.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = BulgariaEdinenGrazhdanskiNomer.compact(value)
            sameBytes(BulgariaEdinenGrazhdanskiNomer.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("7523169263".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = BulgariaEdinenGrazhdanskiNomer.validate(value)
                _ = BulgariaEdinenGrazhdanskiNomer.compact(value)
                _ = BulgariaEdinenGrazhdanskiNomer(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = BulgariaEdinenGrazhdanskiNomer.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = BulgariaEdinenGrazhdanskiNomer.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = BulgariaEdinenGrazhdanskiNomer.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = BulgariaEdinenGrazhdanskiNomer.validate("§523169263")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksCenturyMonthsAndRemainderTen() {
        expect("9921010012", nil)
        expect("0042290016", nil)
        expect("7501010010", nil)
        expect("0022290016", .date)
        expect("7523169264", .checksum)
    }
}
