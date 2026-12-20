namespace io_endian_core;
import std;

fn valid_width(w: i64) -> bool {
    return w == 1 || w == 2 || w == 4 || w == 8;
}

fn decode_le(buf: const u8[:], off: i64, width: i64) -> u64 {
    var acc: u64 = 0;
    for i in width {
        acc |= (buf[off + i] as u64) << ((i * 8) as u64);
    }
    return acc;
}

fn decode_be(buf: const u8[:], off: i64, width: i64) -> u64 {
    var acc: u64 = 0;
    for i in width {
        acc = (acc << 8) | (buf[off + i] as u64);
    }
    return acc;
}

fn encode_le(val: u64, width: i64, out: u8[>..]&) {
    for i in width {
        out.push(((val >> ((i * 8) as u64)) & 255) as u8);
    }
}

fn encode_be(val: u64, width: i64, out: u8[>..]&) {
    for i in width {
        let shift = ((width - 1 - i) * 8) as u64;
        out.push(((val >> shift) & 255) as u8);
    }
}
