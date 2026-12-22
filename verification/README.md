# 有限域契约验证

- 实现提交 `d261dc94f0123dc781c900fafcd851b2c04ab0c7`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为1/2/4/8 字节小端与大端无符号整数编解码，严格校验宽度与缓冲剩余长度，保证写入后读回值完全一致。
- [独立判据及枚举](model.k) 生成 179 个观察值，期望为真的有 48 个，为假的有 131 个。
- 输入边界为宽度 0..9、缓冲长度 0..8、偏移 0..4，验证合法宽度与越界判定及 LE/BE 编码解码可逆性。
- 契约文件 SHA-256 为 `f91ed51c55f3edc4fca6da2cac8266b38d85cce6c2852152a571da2c22315a91`。

## 结果

```text
states: 357 generated, 179 distinct, 0 left on queue, depth 2
actions (times enabled): Done=178 Evaluate=178
VERDICT: PASS
states: 359 generated, 180 distinct, 0 left on queue, depth 2
actions (times enabled): Done=179 Evaluate=179
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if width != 1 && width != 2 && width != 4 && width != 8` 改为 `if width != 1 && width != 2 && width != 4` 后，第 153 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
