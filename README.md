# Sugarlight ZMODEM

面向 SSH 终端的文件上传下载工具，包名 **sugarlight-zmodem**。
基于官方 lrzsz 0.13.1 维护，保留成熟 ZMODEM 协议实现和 GPL 授权。
这是一个可独立构建和发行的兼容分支，不依赖目标机器安装 lrzsz。

| 用途 | 品牌命令 | 兼容入口 |
| --- | --- | --- |
| 接收本地上传到服务器的文件 | `slrz` | `rz → slrz` |
| 从服务器发送文件到本地 | `slsz 文件` | `sz → slsz` |

品牌命令是 ELF 原生二进制；兼容入口是相对软链接。RPM 自己管理这四个路径。

## 安装

从 GitHub Releases 下载匹配服务器架构的 RPM：

```sh
uname -m
# AMD64 / Intel 64：x86_64；ARM64：aarch64
sudo rpm -Uvh sugarlight-zmodem-0.1.0-1.x86_64.rpm
# ARM64 使用 sugarlight-zmodem-0.1.0-1.aarch64.rpm
slrz --version
slsz --version
```

RPM 使用静态 musl 链接，没有额外运行库、解释器或安装脚本依赖。
面向主流 64 位 RPM 系 Linux；最低系统版本仍需目标环境实测，不承诺所有 Linux。
Debian/Ubuntu 等系统使用对应 `linux-x86_64.tar.gz` / `linux-aarch64.tar.gz`
压缩包，解压后将 `usr/bin/` 中四个文件一起复制到 `/usr/local/bin/`。
不要在 Debian 系统强行使用 RPM。

已有 `lrzsz` 时先确认迁移，再用 `dnf swap lrzsz ./sugarlight-zmodem-*.rpm`
（只选择当前架构的一个包），或先卸载 lrzsz 再安装。本包声明冲突，避免争用 `/usr/bin/rz`、`/usr/bin/sz`；不会静默覆盖。
检查其他手动安装的 rz/sz：`type -a rz sz`。`/usr/local/bin` 中的旧版本可能优先被调用。

## 使用

```sh
cd /path/to/upload-directory
rz                  # 或 slrz；客户端弹出上传选择框
sz report.zip       # 或 slsz report.zip；客户端下载
sz first.txt second.txt
```

拖拽行为由 SSH 客户端实现；客户端必须支持 ZMODEM，并配置触发 `rz`。
安装服务器工具不能为不支持 ZMODEM 的客户端增加拖拽能力。
SSH 使用交互 PTY；普通管道、某些跳板机和 tmux/screen 可能改变协议数据流，需单独验证。
默认保留上游的接收路径限制和同名文件保护；显式 `rz -y` 才覆盖。
程序的 stdout 用于协议数据，不要在其上添加品牌 banner 或日志。

## 开发与打包

本地功能构建：C99 编译器、make、patch、Python 3；不需要网络下载上游源码。

```sh
make
make test
```

发布包通过容器内 musl 静态构建，Docker 只用于构建，不是安装依赖：

```sh
docker build -f packaging/Containerfile -t sugarlight-builder .
docker run --rm -v "$PWD:/work" sugarlight-builder
# 产物：dist/*.rpm、源码 tar.gz、SRPM、可移植二进制 tar.gz、SHA256SUMS-架构
```

本机默认构建当前架构。交叉构建见 [发布指南](docs/RELEASING.md)。
GitHub Actions 使用两种原生 runner，构建后执行实际协议传输和 RPM 安装测试。
客户端人工兼容验证尚未完成，见 [兼容矩阵](docs/COMPATIBILITY.md)。

## 维护与授权

- [贡献指南](CONTRIBUTING.md) · [安全策略](SECURITY.md) · [变更记录](CHANGELOG.md)
- [上游来源与校验和](THIRD_PARTY.md) · [GPL 许可证](LICENSE)
- 提供完整源代码、构建脚本、源码包和 SRPM，保留上游版权声明。
- Sugarlight 是发行品牌；[GitHub 工程](https://github.com/SugarLighthouse/sugarlight-zmodem)。网站域名待配置。
