///|
test "filter by type and source with exact matching and wildcard" {
  let input = "<HealthData><Record type='steps' sourceName='Watch' value='1'/><Record type='steps' sourceName='Phone' value='2'/><Record type='heart' sourceName='Watch'/><Record/></HealthData>"
  guard @apple-health-xml.parse_records(input) is Ok(records) else {
    fail("parse")
  }
  assert_eq(
    @apple-health-xml.select_records(records, Some("steps"), None).length(),
    2,
  )
  assert_eq(
    @apple-health-xml.select_records(records, None, Some("Watch")).length(),
    2,
  )
  let selected = @apple-health-xml.select_records(
    records,
    Some("steps"),
    Some("Phone"),
  )
  assert_eq(selected.length(), 1)
  assert_eq(selected[0].value, Some("2"))
  assert_eq(@apple-health-xml.select_records(records, None, None).length(), 4)
  assert_eq(
    @apple-health-xml.select_records(records, Some("STEPS"), None).length(),
    0,
  )
}
