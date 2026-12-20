import std;
import format_fixed from "..";
fn main() {
    let src = "茶, \r\nx\t \ny; \rz| "; let widths = [1, 0, 2]; var line = 0; var col = 0; var fields: format_fixed::Column[>..] = [];
    assert(format_fixed::read_columns(src, widths, true, fields, line, col) == 0 && fields.len == 12 && src[fields[0].start..fields[0].stop] == "茶");
    var copy = str(""); for f in fields { copy.append(src[f.start..f.next]); } assert(copy[..] == src);
    assert(format_fixed::fixed_diagnostic(format_fixed::read_columns("aaa\nx", widths, true, fields, line, col)) == "short record" && line == 2 && col == 2);
    assert(format_fixed::read_columns("aaa\r\n\xff", widths, true, fields, line, col) == 4 && line == 2 && col == 1);
    assert(format_fixed::read_columns("abc", [1, -1], false, fields, line, col) == 1 && fields.len == 12);
    var again: format_fixed::Column[>..] = []; assert(format_fixed::read_columns(copy, widths, true, again, line, col) == 0 && again[5].next == fields[5].next);
    var f4:    format_fixed::Column[>..] = []; assert(format_fixed::read_columns("😀ab", [1, 2], true, f4, line, col) == 0 && f4.len == 2);
    print("E2E OK");
}
