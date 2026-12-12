import std;
import async_local from "..";
import tasks;
import os;
async fn child(parent: async_local::Context, n: i64, ms: i64) -> i64 {
    var local = parent; let token = async_local::push_local(local, 5, n); let _ = await delay_ms(ms);
    var value = 0; assert(async_local::get_local(local, 5, value) == 0 && value == n && async_local::pop_local(local, token) == 0);
    var prior = 0; assert(async_local::get_local(local, 5, prior) == 0 && prior == 99); return value;
}
fn check_scope(snapshot: async_local::Context) { var c = snapshot; var v = 0; assert(async_local::get_local(c, 5, v) == 0 && v == 88); }
async fn main() {
    var ctx = async_local::Context { .. }; let id = async_local::push_local(ctx, 5, 99);
    assert(async_local::with_local(ctx, 5, 88, check_scope) == 0 && ctx.depth == 1);
    let x, y, z = await tasks::join3(child(ctx, 10, 0), child(ctx, 20, 3), child(ctx, 30, 5));
    assert(x == 10 && y == 20 && z == 30);
    let val, ok = await tasks::timeout(child(ctx, 44, 1000), 2); var prior = 0;
    assert(!ok && async_local::get_local(ctx, 5, prior) == 0 && prior == 99 && async_local::pop_local(ctx, id) == 0);
    assert(async_local::local_diagnostic(async_local::get_local(ctx, 5, prior)) == "missing" && prior == 99);
    for i in 32 { assert(async_local::push_local(ctx, i, i) != 0); }
    assert(async_local::push_local(ctx, 32, 32) == 0 && ctx.depth == 32);
    print("E2E OK");
}
