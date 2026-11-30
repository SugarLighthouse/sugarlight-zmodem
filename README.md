# Sugarlight ZMODEM

Sugarlight ZMODEM 是一款用于 SSH 终端的 Linux 文件传输工具，支持上传、下载和批量传输。
提供 AMD64 和 ARM64 安装包，静态编译，无需额外安装运行库。

配合支持 ZMODEM 的 SSH 客户端，可以在终端会话中传输文件。
沿用熟悉的 `rz`、`sz` 用法，也可以使用 `slrz`、`slsz`。

| 操作 | 命令 |
| --- | --- |
| 上传文件到服务器 | `slrz` 或 `rz` |
| 下载文件到本地 | `slsz 文件` 或 `sz 文件` |

## 安装

从 [Releases](https://github.com/SugarLighthouse/sugarlight-zmodem/releases) 下载与服务器架构对应的 RPM：

```sh
uname -m
# AMD64 / Intel 64：x86_64；ARM64：aarch64
sudo rpm -Uvh sugarlight-zmodem-0.1.0-1.x86_64.rpm
# ARM64 使用 sugarlight-zmodem-0.1.0-1.aarch64.rpm
slrz --version
slsz --version
```

RPM 适用于主流 64 位 RPM 系 Linux，已在 Rocky Linux 8 上完成安装和传输验证。
Debian/Ubuntu 等系统使用对应 `linux-x86_64.tar.gz` / `linux-aarch64.tar.gz`
压缩包，解压后将 `usr/bin/` 中四个文件一起复制到 `/usr/local/bin/`。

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
程序的 stdout 用于传输协议数据，额外的提示文字和日志应写入 stderr。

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

## 参与维护

欢迎通过 Issue 反馈问题，或提交 Pull Request 改进项目。
开发和发布流程见 [贡献指南](CONTRIBUTING.md)、[发布指南](docs/RELEASING.md)和[变更记录](CHANGELOG.md)。
安全问题请参阅[安全策略](SECURITY.md)。

本项目基于 [lrzsz 0.13.1](https://www.ohse.de/uwe/software/lrzsz.html) 开发，
采用 [GNU GPL v2 或更新版本](LICENSE)。第三方组件的来源和授权信息见 [THIRD_PARTY.md](THIRD_PARTY.md)。
