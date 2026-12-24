///|
pub(all) struct RecordInventory {
  total : Int32
  by_type : Map[String, Int32]
  by_source : Map[String, Int32]
  missing_type : Int32
  missing_source : Int32
}

///|
fn increment(counter : Map[String, Int32], key : String) -> Unit {
  counter[key] = match counter.get(key) {
    Some(value) => value + 1
    None => 1
  }
}

///|
/// Summarize record availability without interpreting health measurements or
/// combining unrelated units. Missing fields are reported separately.
pub fn record_inventory(records : Array[HealthRecord]) -> RecordInventory {
  let by_type : Map[String, Int32] = Map([])
  let by_source : Map[String, Int32] = Map([])
  let mut missing_type = 0
  let mut missing_source = 0
  for r in records {
    match r.record_type {
      Some(key) => increment(by_type, key)
      None => missing_type += 1
    }
    match r.source_name {
      Some(key) => increment(by_source, key)
      None => missing_source += 1
    }
  }
  { total: records.length(), by_type, by_source, missing_type, missing_source, }
}
