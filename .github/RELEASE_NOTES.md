Sugarlight ZMODEM v0.1.0：在 SSH 终端中上传和下载文件，支持 AMD64 与 ARM64。

- 使用 `slrz` 上传、`slsz` 下载，也可沿用 `rz`、`sz` 命令。
- 静态编译的 RPM，安装后即可使用，无需额外安装运行库。
- 修复终端清理时丢弃结束确认字节、导致约 30 秒结束重试的问题。
- 同时提供便携压缩包、源码包、SRPM 和 `SHA256SUMS`。
- RPM 与现有 lrzsz 声明冲突，请先按 README 迁移。

安装匹配架构的 RPM：

```sh
uname -m
sudo rpm -Uvh sugarlight-zmodem-0.1.0-1.x86_64.rpm
# ARM64 使用 sugarlight-zmodem-0.1.0-1.aarch64.rpm
```

AMD64、ARM64 均已通过原生 CI 验证，覆盖 Rocky Linux 8 安装、卸载、
文件校验，以及与发行版 lrzsz 的双向传输。

SSH 客户端必须支持 ZMODEM，具体客户端的拖拽界面仍待人工验证。
RPM 适用于 RPM 系发行版；其他 Linux 使用便携压缩包。文件接近或超过
4 GiB 的场景尚未验证。当前 RPM 未签名，SHA256SUMS 用于完整性校验。
