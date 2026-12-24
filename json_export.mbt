///|
fn raw_json(value : String?) -> Json {
  match value {
    Some(text) => Json(text)
    None => @json.null
  }
}

///|
/// Raw string values avoid precision and unit loss. Missing values are JSON null.
pub fn records_to_json(records : Array[HealthRecord]) -> String {
  let values : Array[Json] = records.map(fn(r) {
    {
      "type": raw_json(r.record_type),
      "sourceName": raw_json(r.source_name),
      "unit": raw_json(r.unit),
      "value": raw_json(r.value),
      "startDate": raw_json(r.start_date),
      "endDate": raw_json(r.end_date),
    }
  })
  Json(values).stringify()
}
