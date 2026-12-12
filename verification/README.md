# 有限域契约验证

- 实现提交 `ae5c9be135ffcb01639ce1f34fc19cd20271cb32`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按字节或 Unicode 码点宽度解析固定列，支持零宽列、空行、无末尾换行以及混合 CR、LF、CRLF。返回原始字段和行尾范围，数据错误给出一基行号和字节列，配置错误标出列序号。未计算字形簇或终端显示宽度。
- [独立判据及枚举](model.k) 生成 336 个观察值，期望为真的有 48 个，为假的有 288 个。
- 输入边界为两列各 0–3 单位、中间零宽列、第二行长度 0–6 与三种换行，核对字段偏移、空列、行尾、错误位置和失败保留。另测 UTF-8、非法字节、特殊字符、混合行尾逐字节复原及重放。
- 契约文件 SHA-256 为 `2e5d2f7c1ce6ad24da78d043d845980db6a41f52f1e373d73509e5057f240a58`。

## 结果

```text
states: 671 generated, 336 distinct, 0 left on queue, depth 2
actions (times enabled): Done=335 Evaluate=335
VERDICT: PASS
states: 673 generated, 337 distinct, 0 left on queue, depth 2
actions (times enabled): Done=336 Evaluate=336
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `i + 1 == widths.len` 改为 `i == widths.len` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
