///|
/// Preserve source order and raw records; None is a wildcard, Some is exact.
pub fn select_records(
  records : Array[HealthRecord],
  record_type : String?,
  source_name : String?,
) -> Array[HealthRecord] {
  records.filter(fn(record) {
    (record_type is None || record.record_type == record_type) &&
    (source_name is None || record.source_name == source_name)
  })
}
