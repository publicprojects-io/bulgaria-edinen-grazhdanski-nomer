# ==== bulgaria-edinen-grazhdanski-nomer
defp validate_compact(s) do
  # Only digits (else Characters), exactly ten (else Length).
  with :ok <- check_digits(s, [10]) do
    # Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    d = digits_of(s)
    # Positions 1-2 are the year within the century.
    yy = field(binary_part(s, 0, 2))
    # Positions 3-4 are the month plus a century offset.
    month_field = field(binary_part(s, 2, 2))
    # 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    # offset gives the real month; out-of-range values are caught by the date check below.
    {century, month} =
      cond do
        month_field > 40 -> {2000, month_field - 40}
        month_field > 20 -> {1800, month_field - 20}
        true -> {1900, month_field}
      end

    # Positions 5-6 are the day; the full date must exist in that year (else Date).
    if not is_calendar_date(century + yy, month, field(binary_part(s, 4, 2))) do
      {:error, :date}
    else
      # Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
      # modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
      # written as 0 (the extra modulo 10 does exactly that).
      check = rem(rem(weighted_sum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]), 11), 10)
      # The tenth digit must match; otherwise Checksum.
      if check == Enum.at(d, 9), do: :ok, else: {:error, :checksum}
    end
  end
end
# TESTS
test "checks century months and remainder ten" do
  expect("9921010012", :ok)
  expect("0042290016", :ok)
  expect("7501010010", :ok)
  expect("0022290016", :date)
  expect("7523169264", :checksum)
end
