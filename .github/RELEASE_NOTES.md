首个 Sugarlight ZMODEM 开发版本，基于 lrzsz 0.13.1。

- 主命令 `slrz`、`slsz`；提供兼容入口 `rz`、`sz`。
- x86_64（AMD64）和 aarch64（ARM64）静态 musl RPM，无额外运行库依赖。
- 修复终端清理时丢弃结束确认字节、导致约 30 秒结束重试的问题。
- 提供便携二进制压缩包、完整源码、SRPM 和 `SHA256SUMS`。
- RPM 与现有 lrzsz 声明冲突，请先按 README 迁移。

安装匹配架构的 RPM：

```sh
uname -m
sudo rpm -Uvh sugarlight-zmodem-0.1.0-1.x86_64.rpm
# ARM64 使用 sugarlight-zmodem-0.1.0-1.aarch64.rpm
```

本地已验证两种架构的 Rocky Linux 8 安装、卸载、文件校验及与发行版
lrzsz 的双向传输；AMD64 本地测试使用 CPU 仿真。发布流水线使用两种架构的
原生 runner 再构建和验证。

SSH 客户端必须支持 ZMODEM，具体客户端的拖拽界面仍待人工验证。
RPM 适用于 RPM 系发行版；其他 Linux 使用便携压缩包。文件接近或超过
4 GiB 的场景尚未验证。当前 RPM 未签名，SHA256SUMS 用于完整性校验。
