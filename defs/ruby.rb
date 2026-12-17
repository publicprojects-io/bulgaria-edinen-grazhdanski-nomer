# ==== bulgaria-edinen-grazhdanski-nomer
def validate_compact(s)
  # Only digits (else Characters), exactly ten (else Length).
  shape = check_digits(s, 10)
  return shape if shape

  # Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
  d = digits_of(s)
  # Positions 1-2 are the year within the century.
  yy = field(s[0...2])
  # Positions 3-4 are the month plus a century offset.
  month_field = field(s[2...4])
  # 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
  # offset gives the real month; out-of-range values are caught by the date check below.
  century, month =
    if month_field > 40
      [2000, month_field - 40]
    elsif month_field > 20
      [1800, month_field - 20]
    else
      [1900, month_field]
    end
  # Positions 5-6 are the day; the full date must exist in that year (else Date).
  return :date unless is_calendar_date(century + yy, month, field(s[4...6]))

  # Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
  # modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
  # written as 0 (the extra modulo 10 does exactly that).
  check = weighted_sum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10
  # The tenth digit must match; otherwise Checksum.
  check == d[9] ? nil : :checksum
end
# TESTS
def test_checks_century_months_and_remainder_ten
  assert_kind "9921010012", nil
  assert_kind "0042290016", nil
  assert_kind "7501010010", nil
  assert_kind "0022290016", :date
  assert_kind "7523169264", :checksum
end
