///|
fn decimal_at(chars : Array[Char], start : Int32, count : Int32) -> Int32? {
  let mut value = 0
  for i = start; i < start + count; i = i + 1 {
    let digit = chars[i].to_int() - 48
    if digit < 0 || digit > 9 {
      return None
    }
    value = value * 10 + digit
  }
  Some(value)
}

///|
fn leap(year : Int32) -> Bool {
  year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
}

///|
fn month_days(year : Int32, month : Int32) -> Int32 {
  match month {
    2 => if leap(year) { 29 } else { 28 }
    4 | 6 | 9 | 11 => 30
    _ => 31
  }
}

///|
/// Parse Apple's YYYY-MM-DD HH:MM:SS ±HHMM into UTC seconds since 1970-01-01.
/// Reject incomplete, invalid-calendar and unsupported zone representations.
pub fn apple_timestamp_utc(text : String) -> Int64? {
  let c = text.to_array()
  if c.length() != 25 ||
    c[4] != '-' ||
    c[7] != '-' ||
    c[10] != ' ' ||
    c[13] != ':' ||
    c[16] != ':' ||
    c[19] != ' ' ||
    (c[20] != '+' && c[20] != '-') {
    return None
  }
  guard decimal_at(c, 0, 4) is Some(year) else { return None }
  guard decimal_at(c, 5, 2) is Some(month) else { return None }
  guard decimal_at(c, 8, 2) is Some(day) else { return None }
  guard decimal_at(c, 11, 2) is Some(hour) else { return None }
  guard decimal_at(c, 14, 2) is Some(minute) else { return None }
  guard decimal_at(c, 17, 2) is Some(second) else { return None }
  guard decimal_at(c, 21, 2) is Some(zone_hour) else { return None }
  guard decimal_at(c, 23, 2) is Some(zone_minute) else { return None }
  if year < 1 ||
    month < 1 ||
    month > 12 ||
    day < 1 ||
    day > month_days(year, month) ||
    hour > 23 ||
    minute > 59 ||
    second > 59 ||
    zone_hour > 14 ||
    zone_minute > 59 ||
    (zone_hour == 14 && zone_minute != 0) {
    return None
  }
  let y = year - 1
  let mut days = y * 365 + y / 4 - y / 100 + y / 400 + day - 1
  for m = 1; m < month; m = m + 1 {
    days += month_days(year, m)
  }
  let offset = (zone_hour * 60 + zone_minute) *
    (if c[20] == '+' { 1 } else { -1 })
  Some(
    (days.to_int64() - 719162L) * 86400L +
    (hour * 3600 + minute * 60 + second - offset * 60).to_int64(),
  )
}
