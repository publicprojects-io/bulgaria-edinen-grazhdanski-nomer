// ==== bulgaria-edinen-grazhdanski-nomer
private static function validateCompact(string $s): ?ErrorKind
{
    // Only digits (else Characters), exactly ten (else Length).
    $e = self::checkDigits($s, [10]);
    if ($e !== null) {
        return $e;
    }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    $d = self::digitsOf($s);
    // Positions 1-2 are the year within the century.
    $yy = self::field(substr($s, 0, 2));
    // Positions 3-4 are the month plus a century offset.
    $monthField = self::field(substr($s, 2, 2));
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    if ($monthField > 40) {
        $century = 2000;
        $month = $monthField - 40;
    } elseif ($monthField > 20) {
        $century = 1800;
        $month = $monthField - 20;
    } else {
        $century = 1900;
        $month = $monthField;
    }
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!self::isCalendarDate($century + $yy, $month, self::field(substr($s, 4, 2)))) {
        return ErrorKind::Date;
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    $check = self::weightedSum($d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10;
    // The tenth digit must match; otherwise Checksum.
    return $check === $d[9] ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksCenturyMonthsAndRemainderTen(): void
{
    $this->expect('9921010012', null);
    $this->expect('0042290016', null);
    $this->expect('7501010010', null);
    $this->expect('0022290016', ErrorKind::Date);
    $this->expect('7523169264', ErrorKind::Checksum);
}
