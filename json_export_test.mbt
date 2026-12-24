///|
test "JSON keeps lossless raw values and differentiates empty and absent" {
  guard @apple-health-xml.parse_records(
      "<HealthData><Record type='steps' value='9007199254740993' sourceName='a&amp;b'/><Record value=''/></HealthData>",
    )
    is Ok(records) else {
    fail("parse")
  }
  inspect(
    @apple-health-xml.records_to_json(records),
    content="[{\"type\":\"steps\",\"sourceName\":\"a&b\",\"unit\":null,\"value\":\"9007199254740993\",\"startDate\":null,\"endDate\":null},{\"type\":null,\"sourceName\":null,\"unit\":null,\"value\":\"\",\"startDate\":null,\"endDate\":null}]",
  )
  inspect(@apple-health-xml.records_to_json([]), content="[]")
}
