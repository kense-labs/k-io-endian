namespace io_endian;
import std;
import .internal.io_endian_core;

struct EndianHeader {
    width:  i64  = 4,
    little: bool = true,
}

inline fn endian_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported integer width"; }
    return "buffer too short";
}

inline fn read_le(buf: const u8[:], offset: i64, width: i64, out: u64&) -> i64 {
    out = 0;
    if width != 1 && width != 2 && width != 4 && width != 8 {
        return 1;
    }
    if offset < 0 || offset > buf.len || width > buf.len - offset {
        return 2;
    }
    out = io_endian_core::decode_le(buf, offset, width);
    return 0;
}

inline fn read_be(buf: const u8[:], offset: i64, width: i64, out: u64&) -> i64 {
    out = 0;
    if !io_endian_core::valid_width(width) {
        return 1;
    }
    if offset < 0 || offset > buf.len || width > buf.len - offset {
        return 2;
    }
    out = io_endian_core::decode_be(buf, offset, width);
    return 0;
}

inline fn write_le(val: u64, width: i64, out: u8[>..]&) -> i64 {
    if !io_endian_core::valid_width(width) { return 1; }
    io_endian_core::encode_le(val, width, out);
    return 0;
}

inline fn write_be(val: u64, width: i64, out: u8[>..]&) -> i64 {
    if !io_endian_core::valid_width(width) { return 1; }
    io_endian_core::encode_be(val, width, out);
    return 0;
}
