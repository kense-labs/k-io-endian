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
    print("E2E OK");
}
