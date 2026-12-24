///|
test "preserve raw units, values, dates and source" {
  let input = "<HealthData><Record type='HKQuantityTypeIdentifierStepCount' unit='count' value='12' sourceName='demo &amp; test' startDate='2026-01-01 08:00:00 +0800' endDate='2026-01-01 08:01:00 +0800'/></HealthData>"
  guard @apple-health-xml.parse_records(input) is Ok(records) else {
    fail("expected records")
  }
  assert_eq(records.length(), 1)
  assert_eq(records[0].record_type, Some("HKQuantityTypeIdentifierStepCount"))
  assert_eq(records[0].source_name, Some("demo & test"))
  assert_eq(records[0].unit, Some("count"))
  assert_eq(records[0].value, Some("12"))
  assert_eq(records[0].start_date, Some("2026-01-01 08:00:00 +0800"))
  assert_eq(records[0].end_date, Some("2026-01-01 08:01:00 +0800"))
}

///|
test "absent value distinct from empty value and nested records excluded" {
  let input = "<HealthData><Record type='synthetic'><MetadataEntry key='demo' value='a&amp;b'/></Record><Workout><Record value='not a direct child'/></Workout><Record value=''/></HealthData>"
  guard @apple-health-xml.parse_records(input) is Ok(records) else {
    fail("expected records")
  }
  assert_eq(records.length(), 2)
  assert_eq(records[0].value, None)
  assert_eq(records[1].value, Some(""))
}

///|
test "truncated input returns error not partial data" {
  assert_true(
    @apple-health-xml.parse_records("<HealthData><Record/>") is Err(_),
  )
}

///|
test "unexpected root and DTD are not accepted" {
  assert_true(
    @apple-health-xml.parse_records("<Wrong><Record/></Wrong>") is Err(_),
  )
  assert_true(
    @apple-health-xml.parse_records("<!DOCTYPE HealthData><HealthData/>")
    is Err(_),
  )
}

///|
test "empty HealthData is a valid document" {
  guard @apple-health-xml.parse_records("<HealthData/>") is Ok(records) else {
    fail("expected empty records")
  }
  assert_eq(records.length(), 0)
}

///|
test "bounded parsing rejects input length, record count and depth" {
  let input = "<HealthData><Record/><Record/></HealthData>"
  assert_true(
    @apple-health-xml.parse_records_bounded(input, 100, 1, 5) is Err(_),
  )
  assert_true(@apple-health-xml.parse_records_bounded(input, 5, 9, 5) is Err(_))
  assert_true(
    @apple-health-xml.parse_records_bounded(input, 100, 9, 1) is Err(_),
  )
  assert_true(
    @apple-health-xml.parse_records_bounded(input, 100, 2, 2) is Ok(_),
  )
  assert_true(
    @apple-health-xml.parse_records_bounded(input, 100, -1, 2) is Err(_),
  )
}
