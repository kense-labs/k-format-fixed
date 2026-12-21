# format_fixed API

Import as `format_fixed`.

```k
struct Column { line: i64, index: i64, start: i64, stop: i64, next: i64 }

fn fixed_diagnostic(rc: i64) -> const u8[:]
fn read_columns(s: const u8[:], widths: const i64[:], unicode: bool, out: Column[>..]&, line: i64&, col: i64&) -> i64
fn total_width(widths: const i64[:]) -> i64, bool
fn slice(s: const u8[:], c: Column) -> const u8[:]
fn trimmed(s: const u8[:], c: Column) -> const u8[:]
fn format_field(value: const u8[:], width: i64, fill: u8, right_align: bool, out: u8[>..]&) -> bool
```
