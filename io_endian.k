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

inline fn swap_bytes(val: u64, width: i64, out: u64&) -> i64 {
    out = 0;
    if width == 1 {
        out = val & 255;
        return 0;
    }
    if width == 2 {
        let v = val & 0xFFFF;
        out = ((v & 0x00FF) << 8) | ((v >> 8) & 0x00FF);
        return 0;
    }
    if width == 4 {
        let v = val & 0xFFFFFFFF;
        out = ((v & 0x000000FF) << 24) | ((v & 0x0000FF00) << 8) | ((v >> 8) & 0x0000FF00) | ((v >> 24) & 0x000000FF);
        return 0;
    }
    if width == 8 {
        var acc: u64 = 0;
        for i in 8 {
            acc = (acc << 8) | ((val >> ((i * 8) as u64)) & 255);
        }
        out = acc;
        return 0;
    }
    return 1;
}

inline fn write_le_at(dst: u8[:], offset: i64, val: u64, width: i64) -> i64 {
    if !io_endian_core::valid_width(width) { return 1; }
    if offset < 0 || offset > dst.len || width > dst.len - offset { return 2; }
    let s = dst[offset..offset + width];
    for i in width {
        s[i] = ((val >> ((i * 8) as u64)) & 255) as u8;
    }
    return 0;
}

inline fn write_be_at(dst: u8[:], offset: i64, val: u64, width: i64) -> i64 {
    if !io_endian_core::valid_width(width) { return 1; }
    if offset < 0 || offset > dst.len || width > dst.len - offset { return 2; }
    let s = dst[offset..offset + width];
    for i in width {
        s[i] = ((val >> (((width - 1 - i) * 8) as u64)) & 255) as u8;
    }
    return 0;
}

inline fn read_with(buf: const u8[:], offset: i64, hdr: EndianHeader, out: u64&) -> i64 {
    return if hdr.little { read_le(buf, offset, hdr.width, out) } else { read_be(buf, offset, hdr.width, out) };
}

inline fn write_with(val: u64, hdr: EndianHeader, out: u8[>..]&) -> i64 {
    return if hdr.little { write_le(val, hdr.width, out) } else { write_be(val, hdr.width, out) };
}
