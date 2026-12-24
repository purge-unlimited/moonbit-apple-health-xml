///|
test "end to end synthetic export pipeline scopes data before serialization" {
  let input = "<HealthData><Record type='steps' sourceName='Demo Watch' value='12' startDate='2026-01-01 08:00:00 +0800'/><Record type='heart' sourceName='Demo Watch' value='72' startDate='2026-01-01 08:02:00 +0800'/><Record type='steps' sourceName='Demo Phone' value='8' startDate='2025-12-31 08:00:00 +0800'/></HealthData>"
  guard @apple-health-xml.parse_records(input) is Ok(records) else {
    fail("parse")
  }
  let steps = @apple-health-xml.select_records(records, Some("steps"), None)
  guard @apple-health-xml.apple_timestamp_utc("2026-01-01 00:00:00 +0000")
    is Some(start) else {
    fail("start")
  }
  guard @apple-health-xml.select_by_start(steps, start, start + 86400L)
    is Ok(report) else {
    fail("range")
  }
  assert_eq(@apple-health-xml.record_inventory(report.matched).total, 1)
  assert_true(
    @apple-health-xml.records_to_json(report.matched).contains("Demo Watch"),
  )
  assert_false(
    @apple-health-xml.records_to_json(report.matched).contains("heart"),
  )
  assert_false(
    @apple-health-xml.records_to_csv(report.matched).contains("Demo Phone"),
  )
}
