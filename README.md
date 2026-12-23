# MoonBit Apple Health XML

Early-stage local XML record extraction library, with only synthetic fixtures. The initial development checkpoint exposes `parse_records`, which extracts raw values, units, timestamps, and source names from immediate `Record` children of `HealthData`. Missing fields remain absent; values, timestamps, and units are not converted.

This checkpoint is not a finished Apple Health export converter. It accepts only small DTD-free XML documents; Apple's full exports can contain a DTD and be very large. Workouts, activity summaries, ZIP archives, streaming, output formats, and real export compatibility are not yet implemented or validated. No health interpretation is provided.

## Test

Use the [MoonBit toolchain](https://www.moonbitlang.com/download/), then run:

```sh
moon test --target wasm
moon build --target wasm
```

The tests use invented XML and never read private health records.

## Dependency and license

- [Milky2018/xml 0.6.1](https://mooncakes.io/docs/Milky2018/xml@0.6.1), Apache-2.0, is the general-purpose parser used by this module. This project adds only the HealthData-specific extraction layer.
- Apache-2.0; see LICENSE.
- Initial implementation and tests were developed with AI coding assistance. This repository is a development checkpoint, not a submitted competition application.
