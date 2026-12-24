# MoonBit Apple Health XML

A local-first MoonBit library for parsing a **small, DTD-free subset** of Apple Health XML.
It extracts immediate `Record` children; missing fields stay absent and numerical values
and units are not converted. No real health data is included or required by this repository.

## Run the synthetic example

Install the [MoonBit toolchain](https://www.moonbitlang.com/download/) and run:

```sh
moon test --target wasm
moon build --target wasm
moon run examples/report --target wasm
```

The executable demonstrates selecting two invented step records from three input records,
reporting the count and serializing only the selected records to JSON and CSV.

## Library workflow

- `parse_records` extracts raw records; `parse_records_bounded` configures input-character,
  record-count and element-depth limits. Invalid or over-limit input returns an error.
- `select_records` filters by exact type and/or source; `None` means no filter.
- `apple_timestamp_utc` validates Apple-style timestamps and converts them to UTC epoch seconds.
- `select_by_start` uses a half-open UTC interval and reports missing or invalid start dates.
- `record_inventory` counts categories and sources without aggregating medical measurements.
- `records_to_json` preserves raw string values; missing fields are null.
- `records_to_csv` quotes fields, doubles embedded quotes and emits CRLF rows.
  For spreadsheets, import columns as text; do not execute formula-like field values.

See `examples/report/main.mbt` for a complete synthetic workflow.

## Current limitations

Apple's full exports can contain DTDs and very large payloads; DTDs are rejected rather than
expanded. Full ZIP/DTD exports, streaming, workouts, activity summaries, real-device data,
and medical interpretation are not implemented or validated. This is a library development
checkpoint, not a medical product or certified converter. Use JSON for lossless absent-versus-empty
semantics when a CSV consumer may conflate them.

## Dependency and license

- [Milky2018/xml 0.6.1](https://mooncakes.io/docs/Milky2018/xml@0.6.1), Apache-2.0.
- This project is Apache-2.0; see LICENSE.
- Development and tests use AI coding assistance.
