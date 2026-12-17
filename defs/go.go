// ==== bulgaria-edinen-grazhdanski-nomer
func validateCompact(s string) ErrorKind {
	// Only digits (else Characters), exactly ten (else Length).
	if e := checkDigits(s, 10); e != none {
		return e
	}
	// Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
	d := digitsOf(s)
	// Positions 1-2 are the year within the century.
	yy := field(s[0:2])
	// Positions 3-4 are the month plus a century offset.
	monthField := field(s[2:4])
	// 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
	// offset gives the real month; out-of-range values are caught by the date check below.
	century, month := 1900, monthField
	if monthField > 40 {
		century, month = 2000, monthField-40
	} else if monthField > 20 {
		century, month = 1800, monthField-20
	}
	// Positions 5-6 are the day; the full date must exist in that year (else Date).
	if !isCalendarDate(century+yy, month, field(s[4:6])) {
		return Date
	}
	// Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
	// modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
	// written as 0 (the extra modulo 10 does exactly that).
	check := weightedSum(d, []int{2, 4, 8, 5, 10, 9, 7, 3, 6}) % 11 % 10
	// The tenth digit must match; otherwise Checksum.
	if check == d[9] {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksCenturyMonthsAndRemainderTen(t *testing.T) {
	expect(t, "9921010012", none)
	expect(t, "0042290016", none)
	expect(t, "7501010010", none)
	expect(t, "0022290016", Date)
	expect(t, "7523169264", Checksum)
}
