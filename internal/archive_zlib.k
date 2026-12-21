namespace archive_zlib;
import std;
import .archive_deflate;
inline fn zlib_diagnostic(rc: i64) -> const u8[:] {
    let desc = ["ok", "invalid header", "dictionary unsupported", "invalid DEFLATE", "output limit", "checksum mismatch", "invalid path"];
    if rc < 0 || rc >= desc.len { return "unknown"; } return desc[rc];
}
fn adler(data: const u8[:]) -> i64 {
    var a: u64 = 1; var b: u64 = 0; var i = 0; let n = data.len;
    while i < n {
        let step = min(5552, n - i);
        for k in step { a += data[i + k] as u64; b += a; }
        a %= 65521; b %= 65521; i += step;
    }
    return ((b << 16) | a) as i64;
}
inline fn unpack_stream(s: const u8[:], budget: i64, out: u8[>..]&) -> i64 {
    if s.len < 8 { return 1; }
    let first: i64 = s[0]; let second: i64 = s[1];
    if (first & 15) != 8 || first >= 128 || ((first << 8) + second) % 31 != 0 { return 1; }
    if (second & 32) != 0 { return 2; }
    let end = s.len - 4;
    var data = str(""); let rc = archive_deflate::decode_window(s[2..end], 1 << (8 + (first >> 4)), budget, data);
    if rc == 2 { return 4; } if rc != 0 { return 3; }
    let tail = s[end..end + 4];
    let expected = ((tail[0] as i64) << 24) | ((tail[1] as i64) << 16) | ((tail[2] as i64) << 8) | (tail[3] as i64);
    if adler(data) != expected { return 5; }
    out.append(data); return 0;
}
inline fn unpack_named(path: const u8[:], s: const u8[:], budget: i64, out: u8[>..]&) -> i64 {
    if contains(path, 0) || contains(path, 92) || contains(path, 58) { return 6; }
    for part in split(path, 47) { if part.len == 0 || part == "." || part == ".." { return 6; } }
    return unpack_stream(s, budget, out);
}
