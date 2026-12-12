# k-format-fixed

K0343 · 固定列宽记录 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按字节或 Unicode 码点宽度解析固定列，支持零宽列、空行、无末尾换行以及混合 CR、LF、CRLF。返回原始字段和行尾范围，数据错误给出一基行号和字节列，配置错误标出列序号。未计算字形簇或终端显示宽度。

## 使用与验证

在消费项目运行 `k add kense-labs/k-format-fixed` 和 `k lock`，然后在源码中使用 `import format_fixed;`。

[实现](format_fixed.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两列各 0–3 单位、中间零宽列、第二行长度 0–6 与三种换行，核对字段偏移、空列、行尾、错误位置和失败保留。另测 UTF-8、非法字节、特殊字符、混合行尾逐字节复原及重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
