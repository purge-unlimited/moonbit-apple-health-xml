///|
fn csv_field(value : String?) -> String {
  match value {
    None => ""
    Some(text) => "\"" + text.replace_all(old="\"", new="\"\"") + "\""
  }
}

///|
/// RFC-style CSV escaping for machine consumption. Missing and empty fields have
/// distinct encodings, though some CSV readers may conflate them. For spreadsheet
/// viewing, import columns as text; do not execute formula-like field values.
pub fn records_to_csv(records : Array[HealthRecord]) -> String {
  let builder = StringBuilder()
  builder.write_string("type,sourceName,unit,value,startDate,endDate\r\n")
  for r in records {
    builder.write_string(
      [
        csv_field(r.record_type),
        csv_field(r.source_name),
        csv_field(r.unit),
        csv_field(r.value),
        csv_field(r.start_date),
        csv_field(r.end_date),
      ].join(","),
    )
    builder.write_string("\r\n")
  }
  builder.to_string()
}
