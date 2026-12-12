namespace format_fixed;
import std;
import .internal.text_utf8;
struct Column { line: i64, index: i64, start: i64, stop: i64, next: i64 }
fn fixed_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid widths"; } if rc == 2 { return "short record"; } if rc == 3 { return "long record"; } return "invalid UTF-8"; }
// Each row ends in CR, LF, CRLF or EOF. The last field's stop..next stores its original ending.
fn read_columns(s: const u8[:], widths: const i64[:], unicode: bool, out: Column[>..]&, line: i64&, col: i64&) -> i64 {
    line = 1; col = 1; if widths.len == 0 { return 1; }
    for n, i in widths { if n < 0 { col = i + 1; return 1; } }
    var pending: Column[>..] = []; var p = 0;
    while p < s.len {
        let begin = p; while p < s.len && s[p] != 10 && s[p] != 13 { p += 1; }
        let end = p; if p < s.len { let c = s[p]; p += 1; if c == 13 && p < s.len && s[p] == 10 { p += 1; } }
        if unicode {
            var decoder = text_utf8::Decoder { .. };
            if !text_utf8::feed(decoder, s[begin..end]) || !text_utf8::finish(decoder) { col = text_utf8::offset(decoder) + 1; return 4; }
        }
        var at = begin;
        for n, i in widths {
            let start = at;
            if !unicode {
                if n > end - at { col = end - begin + 1; return 2; } at += n;
            } else {
                for j in n { if at == end { col = end - begin + 1; return 2; } at += 1; while at < end && (s[at] & 192) == 128 { at += 1; } }
            }
            pending.push(Column { line: line, index: i + 1, start: start, stop: at, next: if i + 1 == widths.len { p } else { at } });
        }
        if at != end { col = at - begin + 1; return 3; } line += 1;
    }
    out.append(pending); return 0;
}
