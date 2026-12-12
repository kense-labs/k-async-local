namespace async_local;
import std;
// Value snapshot passed explicitly when spawning a task. Shadowing ends at the matching scope.
struct Binding { key: i64 = 0, value: i64 = 0, ticket: i64 = 0 }
struct Context { depth: i64 = 0, last: i64 = 0, items: Binding[32] = [default<Binding>(); 32] }
fn local_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "missing"; } if rc == 2 { return "scope limit"; } return "wrong scope"; }
fn push_local(c: Context&, key: i64, value: i64) -> i64 {
    if c.depth >= 32 || c.last == 9223372036854775807 { return 0; }
    c.last += 1; c.items[c.depth] = Binding { key: key, value: value, ticket: c.last }; c.depth += 1; return c.last;
}
fn get_local(c: Context&, key: i64, out: i64&) -> i64 {
    var i = c.depth; while i > 0 { i -= 1; if c.items[i].key == key { out = c.items[i].value; return 0; } } return 1;
}
fn pop_local(c: Context&, ticket: i64) -> i64 {
    if c.depth == 0 || c.items[c.depth - 1].ticket != ticket { return 3; }
    c.depth -= 1; c.items[c.depth] = Binding { .. }; return 0;
}
fn with_local<Body>(c: Context&, key: i64, value: i64) -> i64 {
    let ticket = push_local(c, key, value); if ticket == 0 { return 2; }
    defer { pop_local(c, ticket); } let snapshot = c; Body(snapshot); return 0;
}
