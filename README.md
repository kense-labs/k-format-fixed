# k-format-fixed

K0343 · 固定列宽记录 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按字节或 Unicode 码点宽度解析固定列，支持零宽列、空行、无末尾换行以及混合 CR、LF、CRLF。返回原始字段和行尾范围，数据错误给出一基行号和字节列，配置错误标出列序号。未计算字形簇或终端显示宽度。

## 架构与安装

根门面 [`format_fixed.k`](format_fixed.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import format_fixed;`：

```sh
k add kense-labs/k-format-fixed --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](format_fixed.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两列各 0–3 单位、中间零宽列、第二行长度 0–6 与三种换行，核对字段偏移、空列、行尾、错误位置和失败保留。另测 UTF-8、非法字节、特殊字符、混合行尾逐字节复原及重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
