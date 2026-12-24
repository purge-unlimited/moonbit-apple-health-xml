///|
test "date query counts invalid timestamps and uses a half-open UTC interval" {
  guard @apple-health-xml.parse_records(
      "<HealthData><Record startDate='1970-01-01 08:00:00 +0800' value='first'/><Record startDate='1970-01-01 00:00:01 +0000' value='last'/><Record startDate='1970-01-01 00:00:02 +0000'/><Record startDate='bad'/><Record/></HealthData>",
    )
    is Ok(records) else {
    fail("parse")
  }
  guard @apple-health-xml.select_by_start(records, 0L, 2L) is Ok(result) else {
    fail("range")
  }
  assert_eq(result.matched.length(), 2)
  assert_eq(result.matched[0].value, Some("first"))
  assert_eq(result.matched[1].value, Some("last"))
  assert_eq(result.invalid_or_missing_start, 2)
  assert_true(@apple-health-xml.select_by_start(records, 2L, 2L) is Err(_))
}
