# k-async-local

K0152 · 任务局部存储 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

显式传给异步任务的上下文值快照，最多 32 层 i64 键值，支持同键遮蔽、后进先出恢复和作用域回调。票据只在所属上下文内有意义。未使用运行时隐式任务编号，不提供跨线程共享写入或自动传播。

## 使用与验证

在消费项目运行 `k add kense-labs/k-async-local` 和 `k lock`，然后在源码中使用 `import async_local;`。

[实现](async_local.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四步各选两个键之一入栈、按序恢复或无效恢复，全部 256 条轨迹，逐步对照朴素正序扫描和深度。端到端另测三任务跨挂起隔离、任务超时、回调恢复、缺失读取及容量边界。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
