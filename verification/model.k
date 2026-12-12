import std;
import async_local from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for mask in 256 {
        var c = async_local::Context { .. }; var keys: i64[4] = [0; 4]; var vals: i64[4] = [0; 4]; var ids: i64[4] = [0; 4]; var n = 0; var ok = true; var actual = false; var want = false;
        for j in 4 {
            let op = (mask >> (2 * j)) & 3;
            if op < 2 { want = true; let ticket = async_local::push_local(c, op, j + 1); actual = ticket != 0; keys[n] = op; vals[n] = j + 1; ids[n] = ticket; n += 1; }
            else {
                want = op == 2 && n > 0; let ticket = if want { ids[n - 1] } else { 0 }; actual = async_local::pop_local(c, ticket) == 0; if want { n -= 1; }
            }
            if actual != want || c.depth != n { ok = false; }
            for key in 2 { var expected = -1; for i in n { if keys[i] == key { expected = vals[i]; } }
                var v = -1; let rc = async_local::get_local(c, key, v); if (rc == 0) != (expected != -1) || v != expected { ok = false; } }
        }
        law(mask, want, actual, ok);
    }
}
