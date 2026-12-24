///|
fn main {
  // Invented measurements only; no network access or personal file reads.
  let input = "<HealthData><Record type='HKQuantityTypeIdentifierStepCount' sourceName='Demo Watch' unit='count' value='12' startDate='2026-01-01 08:00:00 +0800'/><Record type='HKQuantityTypeIdentifierStepCount' sourceName='Demo Phone' unit='count' value='7' startDate='2026-01-01 08:01:00 +0800'/><Record type='HKQuantityTypeIdentifierHeartRate' sourceName='Demo Watch' unit='count/min' value='72' startDate='2026-01-01 08:02:00 +0800'/></HealthData>"
  guard @health.parse_records(input) is Ok(records) else {
    abort("parse failed")
  }
  let steps = @health.select_records(
    records,
    Some("HKQuantityTypeIdentifierStepCount"),
    None,
  )
  let inventory = @health.record_inventory(steps)
  println("selected records: " + inventory.total.to_string())
  println(@health.records_to_json(steps))
  println(@health.records_to_csv(steps))
}
