# QEMU ARM64 Web Panel 操作手册（openEuler WSL）

本手册只包含复现步骤，不做项目背景介绍。

## 1. 运行环境

- 系统：openEuler（WSL）
- 终端：WSL Shell
- 浏览器：Windows 本机浏览器（访问 `127.0.0.1:端口`）

## 2. 依赖安装（openEuler）

先安装基础工具：

```bash
sudo dnf install -y qemu-system-aarch64 qemu-img make gcc git cpio findutils
```

安装 ARM64 交叉编译器（如需重编内核时使用）：

```bash
sudo dnf install -y gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu
```

说明：不同 openEuler 版本包名可能略有差异，可用 `dnf search aarch64 gcc` 查询。

## 3. 项目关键目录

```text
embedded/
├── src/
│   ├── linux-5.10/              # Linux 内核源码
│   ├── rootfs/                  # 根文件系统源目录
│   │   ├── init
│   │   ├── etc/init.d/rcS
│   │   ├── etc/httpd.conf
│   │   └── www/
│   │       ├── index.html
│   │       └── cgi-bin/*.sh
│   └── initramfs.cpio           # 打包后的根文件系统
└── toolchain/                   # 交叉工具链（可选）
```

## 4. 每次修改网页/脚本后的打包

如果你改了 `src/rootfs` 中任意文件（HTML、CGI、rcS 等），都要重新打包：

```bash
cd /home/huancheng/embedded/src/rootfs
find . -print0 | cpio --null -ov --format=newc > /home/huancheng/embedded/src/initramfs.cpio
```

## 5. 启动 QEMU

进入内核目录启动：

```bash
cd /home/huancheng/embedded/src/linux-5.10
qemu-system-aarch64 -M virt -cpu cortex-a53 -nographic \
-kernel arch/arm64/boot/Image \
-initrd ../initramfs.cpio \
-append "console=ttyAMA0 root=/dev/ram rdinit=/init" \
-netdev user,id=n1,hostfwd=tcp:127.0.0.1:38080-10.0.2.15:8080 \
-device virtio-net-pci,netdev=n1
```

说明：
- 该命令将 QEMU 内部 `10.0.2.15:8080` 映射到本机 `127.0.0.1:38080`。
- 若你希望用别的端口，把 `38080` 改成其它未占用端口。

## 6. 浏览器访问

在 Windows 浏览器打开：

```text
http://127.0.0.1:38080
```

可用功能：
- 系统信息
- 受控终端（白名单命令）
- 文件浏览（只读）

## 7. 关闭 QEMU

在 QEMU 终端中：
- `Ctrl + a`，然后按 `x`

## 8. 常见问题

### 8.1 浏览器打不开（Connection refused）

先看 QEMU 是否仍在运行；再检查是否端口冲突。

- 现象：QEMU 启动报错
  `Could not set up host forwarding rule ...`
- 原因：本机端口被占用
- 处理：把启动命令中的 `38080` 换成其它端口（如 `48080`）

### 8.2 改了网页但刷新没变化

原因：忘记重打包 `initramfs.cpio`。

处理：执行第 4 节打包命令后，重启 QEMU。

### 8.3 终端命令被拒绝

“受控终端”仅允许白名单命令，非白名单会被拒绝（预期行为）。

## 9. 最短复现流程（给下载者）

```bash
# 1) 进入项目
cd /home/huancheng/embedded

# 2) 启动
cd src/linux-5.10
qemu-system-aarch64 -M virt -cpu cortex-a53 -nographic \
-kernel arch/arm64/boot/Image \
-initrd ../initramfs.cpio \
-append "console=ttyAMA0 root=/dev/ram rdinit=/init" \
-netdev user,id=n1,hostfwd=tcp:127.0.0.1:38080-10.0.2.15:8080 \
-device virtio-net-pci,netdev=n1

# 3) 浏览器访问
# http://127.0.0.1:38080
```
