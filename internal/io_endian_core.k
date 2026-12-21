namespace io_endian_core;
import std;

inline fn valid_width(w: i64) -> bool {
    return w == 1 || w == 2 || w == 4 || w == 8;
}

inline fn decode_le(buf: const u8[:], off: i64, width: i64) -> u64 {
    let lo = if off < 0 { 0 } else if off > buf.len { buf.len } else { off };
    let end = lo + width;
    let hi = if end < lo { lo } else if end > buf.len { buf.len } else { end };
    let s = buf[lo..hi];
    var acc: u64 = 0;
    for i in s.len {
        acc |= (s[i] as u64) << ((i * 8) as u64);
    }
    return acc;
}

inline fn decode_be(buf: const u8[:], off: i64, width: i64) -> u64 {
    let lo = if off < 0 { 0 } else if off > buf.len { buf.len } else { off };
    let end = lo + width;
    let hi = if end < lo { lo } else if end > buf.len { buf.len } else { end };
    let s = buf[lo..hi];
    var acc: u64 = 0;
    for i in s.len {
        acc = (acc << 8) | (s[i] as u64);
    }
    return acc;
}

inline fn encode_le(val: u64, width: i64, out: u8[>..]&) {
    for i in width {
        out.push(((val >> ((i * 8) as u64)) & 255) as u8);
    }
}

inline fn encode_be(val: u64, width: i64, out: u8[>..]&) {
    for i in width {
        let shift = ((width - 1 - i) * 8) as u64;
        out.push(((val >> shift) & 255) as u8);
    }
}
