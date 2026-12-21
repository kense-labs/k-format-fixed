namespace format_fixed;
import std;
import .internal.text_utf8;

struct Column { line: i64, index: i64, start: i64, stop: i64, next: i64 }

inline fn fixed_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid widths"; }
    if rc == 2 { return "short record"; }
    if rc == 3 { return "long record"; }
    return "invalid UTF-8";
}

inline fn total_width(widths: const i64[:]) -> i64, bool {
    if widths.len == 0 { return 0, false; }
    var sum: i64 = 0;
    for n in widths {
        if n < 0 { return 0, false; }
        sum += n;
    }
    return sum, true;
}

inline fn slice(s: const u8[:], c: Column) -> const u8[:] {
    return s[c.start..c.stop];
}

inline fn trimmed(s: const u8[:], c: Column) -> const u8[:] {
    var a = c.start;
    var b = c.stop;
    while a < b && s[a] == 32 { a += 1; }
    while b > a && s[b - 1] == 32 { b -= 1; }
    return s[a..b];
}

inline fn format_field(value: const u8[:], width: i64, fill: u8, right_align: bool, out: u8[>..]&) -> bool {
    if width < 0 || value.len > width { return false; }
    let pad_len = width - value.len;
    if right_align {
        for _ in pad_len { out.push(fill); }
        out.append(value);
    } else {
        out.append(value);
        for _ in pad_len { out.push(fill); }
    }
    return true;
}

fn read_columns(s: const u8[:], widths: const i64[:], unicode: bool, out: Column[>..]&, line: i64&, col: i64&) -> i64 {
    line = 1;
    col = 1;
    let wlen = widths.len;
    if wlen == 0 { return 1; }
    var total_w: i64 = 0;
    for n, i in widths {
        if n < 0 { col = i + 1; return 1; }
        total_w += n;
    }
    let saved_len = out.len;
    var p: i64 = 0;
    let slen = s.len;
    while p >= 0 && p < slen {
        let begin = p;
        while p >= 0 && p < slen && s[p] != 10 && s[p] != 13 { p += 1; }
        let end = p;
        if p >= 0 && p < slen {
            let c = s[p];
            p += 1;
            if c == 13 && p < slen && s[p] == 10 { p += 1; }
        }
        if !unicode {
            let rec_len = end - begin;
            if rec_len < total_w {
                while out.len > saved_len { out.pop(); }
                col = rec_len + 1;
                return 2;
            }
            if rec_len > total_w {
                while out.len > saved_len { out.pop(); }
                col = total_w + 1;
                return 3;
            }
            var at = begin;
            for n, i in widths {
                let start = at;
                at += n;
                out.push(Column { line: line, index: i + 1, start: start, stop: at, next: if i + 1 == wlen { p } else { at } });
            }
        } else {
            var decoder = text_utf8::Decoder { .. };
            if !text_utf8::feed(decoder, s[begin..end]) || !text_utf8::finish(decoder) {
                while out.len > saved_len { out.pop(); }
                col = text_utf8::offset(decoder) + 1;
                return 4;
            }
            var at = begin;
            for n, i in widths {
                let start = at;
                for j in n {
                    if at == end {
                        while out.len > saved_len { out.pop(); }
                        col = end - begin + 1;
                        return 2;
                    }
                    at += 1;
                    while at >= 0 && at < end && (s[at] & 192) == 128 { at += 1; }
                }
                out.push(Column { line: line, index: i + 1, start: start, stop: at, next: if i + 1 == wlen { p } else { at } });
            }
            if at != end {
                while out.len > saved_len { out.pop(); }
                col = at - begin + 1;
                return 3;
            }
        }
        line += 1;
    }
    return 0;
}
