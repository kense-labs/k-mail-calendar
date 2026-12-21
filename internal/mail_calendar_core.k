namespace mail_calendar_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn parse_i64(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var v: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 2000000000 { return -1; }
    }
    return v;
}

// Method: 1=REQUEST, 2=CANCEL, 3=REPLY, 0=invalid
inline fn parse_method(m: const u8[:]) -> i64 {
    if m == "REQUEST" { return 1; }
    if m == "CANCEL" { return 2; }
    if m == "REPLY" { return 3; }
    return 0;
}
