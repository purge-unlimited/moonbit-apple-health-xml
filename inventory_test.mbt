///|
test "inventory counts raw record categories without collapsing missing fields" {
  guard @apple-health-xml.parse_records(
      "<HealthData><Record type='steps' sourceName='Watch'/><Record type='steps' sourceName='Phone'/><Record type='' sourceName='Watch'/><Record/></HealthData>",
    )
    is Ok(records) else {
    fail("parse")
  }
  let report = @apple-health-xml.record_inventory(records)
  assert_eq(report.total, 4)
  assert_eq(report.by_type.get("steps"), Some(2))
  assert_eq(report.by_type.get(""), Some(1))
  assert_eq(report.by_source.get("Watch"), Some(2))
  assert_eq(report.missing_type, 1)
  assert_eq(report.missing_source, 1)
}
