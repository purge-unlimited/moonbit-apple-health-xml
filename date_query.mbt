///|
pub(all) struct DateSelection {
  matched : Array[HealthRecord]
  invalid_or_missing_start : Int32
}

///|
/// Select records whose start instant falls in [from_utc, until_utc).
/// Report malformed or missing timestamps rather than silently treating them as zero.
pub fn select_by_start(
  records : Array[HealthRecord],
  from_utc : Int64,
  until_utc : Int64,
) -> Result[DateSelection, String] {
  if from_utc >= until_utc {
    return Err("Expected increasing UTC range")
  }
  let matched : Array[HealthRecord] = []
  let mut invalid_or_missing_start = 0
  for r in records {
    match r.start_date {
      Some(raw) =>
        match apple_timestamp_utc(raw) {
          Some(value) =>
            if value >= from_utc && value < until_utc {
              matched.push(r)
            }
          None => invalid_or_missing_start += 1
        }
      None => invalid_or_missing_start += 1
    }
  }
  Ok({ matched, invalid_or_missing_start, })
}
