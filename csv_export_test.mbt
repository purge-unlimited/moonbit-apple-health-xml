///|
test "CSV escapes commas and quotes, and distinguishes absent from empty" {
  guard @apple-health-xml.parse_records(
      "<HealthData><Record type='steps' sourceName='a,&quot;b&quot;' value=''/><Record value='1'/></HealthData>",
    )
    is Ok(records) else {
    fail("parse")
  }
  inspect(
    @apple-health-xml.records_to_csv(records),
    content="type,sourceName,unit,value,startDate,endDate\r\n\"steps\",\"a,\"\"b\"\"\",,\"\",,\r\n,,,\"1\",,\r\n",
  )
  inspect(
    @apple-health-xml.records_to_csv([]),
    content="type,sourceName,unit,value,startDate,endDate\r\n",
  )
}
