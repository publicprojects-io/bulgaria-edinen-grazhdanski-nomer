// ==== bulgaria-edinen-grazhdanski-nomer
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Only digits (else Characters), exactly ten (else Length).
    if let e = checkDigits(s, 10) {
        return e
    }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    let d = digitsOf(s)
    // Positions 1-2 are the year within the century.
    let yy = field(s[0..<2])
    // Positions 3-4 are the month plus a century offset.
    let monthField = field(s[2..<4])
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    let century: Int
    let month: Int
    if monthField > 40 {
        (century, month) = (2000, monthField - 40)
    } else if monthField > 20 {
        (century, month) = (1800, monthField - 20)
    } else {
        (century, month) = (1900, monthField)
    }
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if !isCalendarDate(century + yy, month, field(s[4..<6])) {
        return .date
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    let check = weightedSum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10
    // The tenth digit must match; otherwise Checksum.
    return check == d[9] ? nil : .checksum
}
// TESTS
func testChecksCenturyMonthsAndRemainderTen() {
    expect("9921010012", nil)
    expect("0042290016", nil)
    expect("7501010010", nil)
    expect("0022290016", .date)
    expect("7523169264", .checksum)
}
