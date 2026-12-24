///|
test "Apple timestamps normalize equivalent instants through UTC offsets" {
  assert_eq(
    @apple-health-xml.apple_timestamp_utc("1970-01-01 00:00:00 +0000"),
    Some(0L),
  )
  assert_eq(
    @apple-health-xml.apple_timestamp_utc("1970-01-01 08:00:00 +0800"),
    Some(0L),
  )
  assert_eq(
    @apple-health-xml.apple_timestamp_utc("1969-12-31 19:00:00 -0500"),
    Some(0L),
  )
  assert_eq(
    @apple-health-xml.apple_timestamp_utc("1969-12-31 23:59:59 +0000"),
    Some(-1L),
  )
  assert_eq(
    @apple-health-xml.apple_timestamp_utc("2000-02-29 00:00:00 +0000"),
    Some(951782400L),
  )
}

///|
test "timestamp parser rejects impossible dates and malformed offsets" {
  for
    s in [
      "1900-02-29 00:00:00 +0000", "2026-02-30 00:00:00 +0000", "2026-01-01 24:00:00 +0000",
      "2026-01-01 00:00:00 +1410", "2026-01-01 00:00:00", "2026-aa-01 00:00:00 +0000",
    ] {
    assert_eq(@apple-health-xml.apple_timestamp_utc(s), None)
  }
}
