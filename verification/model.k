import std;
import io_endian from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k:   i64     = 0;
    var raw: u8[>..] = [];
    for i in 10 { raw.push(((i * 17 + 3) & 255) as u8); }
    let widths: i64[7] = [0, 1, 2, 3, 4, 6, 8];
    for wi in 7 {
        let w = widths[wi];
        for off in 0..5 {
            for blen in 0..10 {
                if blen != 0 && blen != 2 && blen != 4 && blen != 8 && blen != 9 { continue; }
                let valid_w = w == 1 || w == 2 || w == 4 || w == 8;
                let want = valid_w && off <= blen && w <= blen - off;
                var val: u64 = 0;
                let rc = io_endian::read_le(raw[0..blen], off, w, val);
                var ok = true;
                if want {
                    var rt: u8[>..] = [];
                    if rc != 0 || io_endian::write_le(val, w, rt) != 0 { ok = false; }
                    if rt[..] != raw[off..off + w] { ok = false; }
                } else {
                    if rc == 0 || val != 0 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
    let vw: i64[4] = [1, 2, 4, 8];
    for i in 4 {
        let w = vw[i];
        var le_v: u64 = 0;
        var be_v: u64 = 0;
        var sw_v: u64 = 0;
        var dst: u8[8] = [0; 8];
        let r1 = io_endian::read_le(raw[0..8], 0, w, le_v);
        let r2 = io_endian::read_be(raw[0..8], 0, w, be_v);
        let r3 = io_endian::swap_bytes(le_v, w, sw_v);
        let r4 = io_endian::write_le_at(dst[..], 0, le_v, w);
        let r5 = io_endian::write_be_at(dst[..], 0, be_v, w);
        let ok = r1 == 0 && r2 == 0 && r3 == 0 && r4 == 0 && r5 == 0 && sw_v == be_v && dst[0..w] == raw[0..w];
        law(k, true, ok, ok);
        k += 1;
    }
}
