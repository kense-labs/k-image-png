namespace image_png;
import std;
import .internal.archive_zlib;
import .internal.archive_zip;
struct Info { width: i64 = 0, height: i64 = 0, channels: i64 = 0, srgb: i64 = -1, gamma: i64 = 0, }
inline fn png_diagnostic(rc: i64) -> const u8[:] {
    let msg = ["ok", "invalid PNG", "unsupported color or encoding", "invalid dimensions", "output limit", "invalid checksum", "invalid compressed data", "unknown filter"];
    if rc < 0 || rc >= msg.len { return "unknown"; } return msg[rc];
}
inline fn word(s: const u8[:], at: i64) -> i64 {
    if at < 0 || at > s.len - 4 { return -1; }
    let w = s[at..at + 4];
    return ((w[0] as i64) << 24) | ((w[1] as i64) << 16) | ((w[2] as i64) << 8) | (w[3] as i64);
}
inline fn header(h: const u8[:], limit: i64, out: Info&) -> i64 {
    if h.len != 13 { return 1; }
    let w = word(h, 0); let height = word(h, 4);
    if w < 1 || height < 1 || w > 65535 || height > 65535 { return 3; }
    if h[8] != 8 || h[10] != 0 || h[11] != 0 || h[12] != 0 { return 2; }
    let color = h[9]; var channels = 0;
    if color == 0 { channels = 1; } else if color == 2 { channels = 3; } else if color == 4 { channels = 2; } else if color == 6 { channels = 4; } else { return 2; }
    let n = w * height * channels;
    if n > limit || n + height > 67108864 { return 4; }
    out = Info { width: w, height: height, channels: channels, .. }; return 0;
}
inline fn magnitude(x: i64) -> i64 { return if x < 0 { -x } else { x }; }
inline fn paeth(a: i64, b: i64, c: i64) -> i64 {
    let p = a + b - c; let x = magnitude(p - a); let y = magnitude(p - b); let z = magnitude(p - c);
    return if x <= y && x <= z { a } else if y <= z { b } else { c };
}
fn decode_png(src: const u8[:], budget: i64, info: Info&, out: u8[>..]&) -> i64 {
    if src.len < 33 || src.len > 67108864 || src[0..8] != "\x89PNG\r\n\x1a\n" { return 1; }
    var pos = 8; var meta = Info { .. }; var z = str(""); var closed = false; var ended = false; var started = false;
    while pos <= src.len - 12 {
        let n = word(src, pos); let body_start = pos + 8; let end = body_start + n;
        if n < 0 || end > src.len - 4 { return 1; }
        let chunk = src[pos + 4..end];
        let tag = chunk[0..4]; let body = chunk[4..];
        if archive_zip::checksum(chunk) != word(src, end) { return 5; }
        if pos == 8 { if tag != "IHDR" { return 1; } let rc = header(body, budget, meta); if rc != 0 { return rc; } }
        else if tag == "IDAT" { if closed { return 1; } started = true; z.append(body); }
        else if tag == "IEND" { if n != 0 || end + 4 != src.len || !started { return 1; } ended = true; break; }
        else {
            if started { closed = true; }
            if tag == "sRGB" { if n != 1 || started || meta.srgb >= 0 || body[0] > 3 { return 1; } meta.srgb = body[0]; }
            else if tag == "gAMA" { if n != 4 || started || meta.gamma != 0 || word(body, 0) == 0 { return 1; } meta.gamma = word(body, 0); }
            else if tag == "tRNS" || tag == "iCCP" || tag == "acTL" || tag[0] < 97 { return 2; }
        }
        pos = end + 4;
    }
    if !ended { return 1; }
    let stride = meta.width * meta.channels; let row_step = stride + 1; let size = meta.height * row_step; var raw = str("");
    if archive_zlib::unpack_stream(z, size, raw) != 0 || raw.len != size { return 6; }
    let ch = meta.channels;
    for y in meta.height {
        let start = y * row_step;
        let line = raw[start..start + row_step];
        let filter = line[0]; if filter > 4 { return 7; }
        let row = line[1..];
        if filter == 1 {
            var x = ch; while x < stride { row[x] = ((row[x] as i64 + row[x - ch] as i64) & 255) as u8; x += 1; }
        } else if filter == 2 {
            if y > 0 { let prev = raw[start - stride..start]; for x in stride { row[x] = ((row[x] as i64 + prev[x] as i64) & 255) as u8; } }
        } else if filter == 3 {
            if y == 0 { var x = ch; while x < stride { row[x] = ((row[x] as i64 + ((row[x - ch] as i64) >> 1)) & 255) as u8; x += 1; } }
            else { let prev = raw[start - stride..start]; for x in stride { let a = if x >= ch { row[x - ch] as i64 } else { 0 }; row[x] = ((row[x] as i64 + ((a + prev[x] as i64) >> 1)) & 255) as u8; } }
        } else if filter == 4 {
            if y == 0 { var x = ch; while x < stride { row[x] = ((row[x] as i64 + row[x - ch] as i64) & 255) as u8; x += 1; } }
            else { let prev = raw[start - stride..start]; for x in stride { let a = if x >= ch { row[x - ch] as i64 } else { 0 }; let c = if x >= ch { prev[x - ch] as i64 } else { 0 }; row[x] = ((row[x] as i64 + paeth(a, prev[x] as i64, c)) & 255) as u8; } }
        }
    }
    for y in meta.height { let start = y * row_step + 1; out.append(raw[start..start + stride]); }
    info = meta; return 0;
}
