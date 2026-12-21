import std;
import format_fixed from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for a in 4 { for b in 4 { for size in 7 { for end in ["\n", "\r", "\r\n"] {
        var s = str("abcdef"[0..a + b]); s.append(end); s.append("123456"[0..size]); s.append(end);
        var line = 0; var col = 0; var out: format_fixed::Column[>..] = []; let rc = format_fixed::read_columns(s, [a, 0, b], false, out, line, col);
        let valid = size == a + b;
        let ok = if valid { out.len == 6 && out[1].start == a && out[1].stop == a && out[2].next == a + b + end.len && out[3].stop == 2 * a + b + end.len && out[5].next == s.len } else { out.len == 0 && line == 2 && col == min(size, a + b) + 1 && rc == (if size < a + b { 2 } else { 3 }) };
        law(k, valid, rc == 0, ok); k += 1;
    } } } }
    let tw, tw_ok = format_fixed::total_width([3, 4]);
    var row: u8[>..] = [];
    let f1 = format_fixed::format_field("7", 3, ' ', true, row);
    let f2 = format_fixed::format_field("ok", 4, ' ', false, row);
    var cols: format_fixed::Column[>..] = []; var l2 = 0; var c2 = 0;
    let rc2 = format_fixed::read_columns(row, [3, 4], false, cols, l2, c2);
    law(k, true, rc2 == 0, tw_ok && tw == 7 && f1 && f2 && cols.len == 2 && format_fixed::trimmed(row, cols[0]) == "7" && format_fixed::slice(row, cols[1]) == "ok  ");
}
