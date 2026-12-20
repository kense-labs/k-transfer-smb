# 有限域契约验证

- 实现提交 `618ecf1ddf2ea46ae901fc3ba28b6aac7056ca1b`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为SMB2/3 共享目录列举策略校验：强制禁用 SMB1（方言 >= 0x0202）、消息签名要求、安全共享名与分页上限。
- [独立判据及枚举](model.k) 生成 30 个观察值，期望为真的有 9 个，为假的有 21 个。
- 输入边界为SMB 方言版本、签名标志、共享名合法性与单次列举上限组合。
- 契约文件 SHA-256 为 `90b7645a2e72a8e196e21d34f7d84be37540d1fcab9f33a19fa18d555b7993f3`。

## 结果

```text
states: 59 generated, 30 distinct, 0 left on queue, depth 2
actions (times enabled): Done=29 Evaluate=29
VERDICT: PASS
states: 61 generated, 31 distinct, 0 left on queue, depth 2
actions (times enabled): Done=30 Evaluate=30
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `dialect < 0x0202` 改为 `dialect <= 0x0202` 后，第 7 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
