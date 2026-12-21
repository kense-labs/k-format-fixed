import std;
import format_fixed from "..";
fn main() {
    let src = "茶, \r\nx\t \ny; \rz| "; let widths = [1, 0, 2]; var line = 0; var col = 0; var fields: format_fixed::Column[>..] = [];
    assert(format_fixed::read_columns(src, widths, true, fields, line, col) == 0 && fields.len == 12 && format_fixed::slice(src, fields[0]) == "茶");
    assert(format_fixed::trimmed(src, fields[2]) == ",");
    let tw, tw_ok = format_fixed::total_width(widths); assert(tw_ok && tw == 3);
    let _, tw_bad = format_fixed::total_width([1, -1]); assert(!tw_bad);
    var fmt_out: u8[>..] = [];
    assert(format_fixed::format_field("42", 5, '0', true, fmt_out) && format_fixed::format_field("hi", 4, ' ', false, fmt_out));
    assert(fmt_out[..] == "00042hi  ");
    assert(!format_fixed::format_field("toolong", 3, ' ', false, fmt_out));
    var copy = str(""); for f in fields { copy.append(src[f.start..f.next]); } assert(copy[..] == src);
    assert(format_fixed::fixed_diagnostic(format_fixed::read_columns("aaa\nx", widths, true, fields, line, col)) == "short record" && line == 2 && col == 2);
    assert(format_fixed::read_columns("aaa\r\n\xff", widths, true, fields, line, col) == 4 && line == 2 && col == 1);
    assert(format_fixed::read_columns("abc", [1, -1], false, fields, line, col) == 1 && fields.len == 12);
    var again: format_fixed::Column[>..] = []; assert(format_fixed::read_columns(copy, widths, true, again, line, col) == 0 && again[5].next == fields[5].next);
    var f4: format_fixed::Column[>..] = []; assert(format_fixed::read_columns("😀ab", [1, 2], true, f4, line, col) == 0 && f4.len == 2);
    print("E2E OK");
}
