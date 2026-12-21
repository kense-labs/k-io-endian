import std;
import io_endian from "..";

fn main() {
    // 01: LE and BE roundtrip for 2, 4, 8 bytes
    var le_buf: u8[>..] = [];
    assert(io_endian::write_le(0x0102030405060708, 8, le_buf) == 0);
    var v: u64 = 0;
    assert(io_endian::read_le(le_buf[..], 0, 8, v) == 0 && v == 0x0102030405060708);
    assert(io_endian::read_be(le_buf[..], 0, 8, v) == 0 && v == 0x0807060504030201);

    // 02: unsupported width & truncated buffer diagnostics
    let rc_w = io_endian::read_le(le_buf[..], 0, 3, v);
    assert(rc_w == 1 && io_endian::endian_diagnostic(rc_w) == "unsupported integer width");
    let rc_s = io_endian::read_le(le_buf[..], 5, 4, v);
    assert(rc_s == 2 && io_endian::endian_diagnostic(rc_s) == "buffer too short");

    // 03: BE write + LE read byte swap verification
    var be_buf: u8[>..] = [];
    assert(io_endian::write_be(0x1234, 2, be_buf) == 0);
    assert(io_endian::read_be(be_buf[..], 0, 2, v) == 0 && v == 0x1234);
    assert(io_endian::read_le(be_buf[..], 0, 2, v) == 0 && v == 0x3412);

    // 04: read_be error paths & ok diagnostic
    assert(io_endian::read_be(be_buf[..], 0, 3, v) == 1);
    assert(io_endian::read_be(be_buf[..], 1, 4, v) == 2);
    assert(io_endian::endian_diagnostic(0) == "ok");

    // 05: swap_bytes, write_le_at, write_be_at, read_with, write_with
    var sw: u64 = 0;
    assert(io_endian::swap_bytes(0x12345678, 4, sw) == 0 && sw == 0x78563412);
    assert(io_endian::swap_bytes(0x0102030405060708, 8, sw) == 0 && sw == 0x0807060504030201);
    assert(io_endian::swap_bytes(0, 3, sw) == 1);
    var fixed: u8[8] = [0; 8];
    assert(io_endian::write_le_at(fixed[..], 2, 0xAABBCCDD, 4) == 0);
    assert(io_endian::read_le(fixed[..], 2, 4, v) == 0 && v == 0xAABBCCDD);
    assert(io_endian::write_be_at(fixed[..], 0, 0x1122, 2) == 0);
    let hdr = io_endian::EndianHeader { width: 2, little: false };
    assert(io_endian::read_with(fixed[..], 0, hdr, v) == 0 && v == 0x1122);
    var wbuf: u8[>..] = [];
    assert(io_endian::write_with(0x1122, hdr, wbuf) == 0 && wbuf[..] == fixed[0..2]);
    print("E2E OK");
}
