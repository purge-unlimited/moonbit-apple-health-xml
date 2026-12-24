///|
/// Raw fields from an immediate Record child; no units or timestamps are interpreted.
pub(all) struct HealthRecord {
  record_type : String?
  source_name : String?
  unit : String?
  value : String?
  start_date : String?
  end_date : String?
}

///|
fn record_from_element(elem : @xml.XmlElement) -> HealthRecord {
  {
    record_type: elem.get("type"),
    source_name: elem.get("sourceName"),
    unit: elem.get("unit"),
    value: elem.get("value"),
    start_date: elem.get("startDate"),
    end_date: elem.get("endDate"),
  }
}

///|
fn parse_impl(
  source : String,
  max_records : Int32,
  max_depth : Int32,
) -> Result[Array[HealthRecord], String] raise @xml.XmlError {
  let reader = @xml.Reader::from_string(source)
  let records : Array[HealthRecord] = []
  let mut depth = 0
  let mut found_root = false
  while true {
    match reader.read_event().kind {
      DocType(_) => return Err("DTD is not supported by this prototype")
      Start(elem) => {
        if depth == 0 {
          if elem.name != "HealthData" || found_root {
            return Err("Expected exactly one HealthData root")
          }
          found_root = true
        } else if depth == 1 && elem.name == "Record" {
          if records.length() >= max_records {
            return Err("Record limit exceeded")
          }
          records.push(record_from_element(elem))
        }
        depth += 1
        if depth > max_depth {
          return Err("XML depth limit exceeded")
        }
      }
      Empty(elem) => {
        if depth + 1 > max_depth {
          return Err("XML depth limit exceeded")
        }
        if depth == 0 {
          if elem.name != "HealthData" || found_root {
            return Err("Expected exactly one HealthData root")
          }
          found_root = true
        } else if depth == 1 && elem.name == "Record" {
          if records.length() >= max_records {
            return Err("Record limit exceeded")
          }
          records.push(record_from_element(elem))
        }
      }
      End(_) => depth -= 1
      Eof => break
      _ => ()
    }
  }
  if !found_root || depth != 0 {
    return Err("Expected a complete HealthData document")
  }
  Ok(records)
}

///|
/// Extract direct Record children from a small, DTD-free XML document.
/// Errors do not return partial records or echo input.
pub fn parse_records(source : String) -> Result[Array[HealthRecord], String] {
  parse_records_bounded(source, 4000000, 100000, 64)
}

///|
/// Fail closed without partial records when caller-selected limits are exceeded.
pub fn parse_records_bounded(
  source : String,
  max_chars : Int32,
  max_records : Int32,
  max_depth : Int32,
) -> Result[Array[HealthRecord], String] {
  if max_chars < 0 || max_records < 0 || max_depth < 1 {
    return Err("Invalid parser limits")
  }
  if source.length() > max_chars {
    return Err("XML exceeds the prototype input limit")
  }
  parse_impl(source, max_records, max_depth) catch {
    _ => Err("Malformed XML")
  }
}
