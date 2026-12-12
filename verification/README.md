# 有限域契约验证

- 实现提交 `74cd01f15a3a6a1ad031f928228bde3476438e73`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为显式传给异步任务的上下文值快照，最多 32 层 i64 键值，支持同键遮蔽、后进先出恢复和作用域回调。票据只在所属上下文内有意义。未使用运行时隐式任务编号，不提供跨线程共享写入或自动传播。
- [独立判据及枚举](model.k) 生成 256 个观察值，期望为真的有 174 个，为假的有 82 个。
- 输入边界为四步各选两个键之一入栈、按序恢复或无效恢复，全部 256 条轨迹，逐步对照朴素正序扫描和深度。端到端另测三任务跨挂起隔离、任务超时、回调恢复、缺失读取及容量边界。
- 契约文件 SHA-256 为 `ab9a956cac8eceb661045af03a60baa81fc8161dbcd9ab65c2ded0472d69b383`。

## 结果

```text
states: 511 generated, 256 distinct, 0 left on queue, depth 2
actions (times enabled): Done=255 Evaluate=255
VERDICT: PASS
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `.ticket != ticket` 改为 `.ticket == ticket` 后，第 8 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
