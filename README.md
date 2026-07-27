# Mechrevo Xingyao 14 Performance Mode OSD (机械革命 星耀14 性能模式通知)

> Linux OSD notification for Fn+X hotkey | 基于 Huawei WMI (华为) 驱动 | ODM: Longcheer 龙旗科技

**[English](#english) | [中文](#中文)**

---

<a name="english"></a>
## English

On-Screen Display (OSD) notification for Fn+X performance mode switching on Mechrevo Xingyao 14 (机械革命 星耀14) laptop running Linux. Based on Huawei WMI driver, manufactured by Longcheer (龙旗科技).

### Features

- Shows OSD notification when switching between **Balanced** and **Performance** modes via Fn+X
- When supported, synchronizes the Linux power profile: `0x0041` selects `balanced`, and `0x0042` selects `performance`
- Automatic startup via systemd user service
- Desktop-independent: works with KDE, GNOME, Cinnamon, and other notification servers implementing the Freedesktop notification interface

### Compatibility

| Item | Details |
|------|---------|
| Model | Mechrevo Xingyao 14 (机械革命 星耀14) |
| Board | P916F-STX (Strix Point) |
| CPU | AMD Ryzen AI 9 H 365 / Ryzen 7 H 255 |
| Tested OS | Fedora 43 (Kernel 6.18+) |

#### Linux requirements

This tool is distribution- and desktop-independent, but it does not support every Linux configuration. Linux power profile synchronization requires:

- systemd and journald, including permission for the user service to read kernel logs
- `power-profiles-daemon` with the `powerprofilesctl` command
- Both `balanced` and `performance` profiles exposed by the hardware and daemon
- `notify-send` and a Freedesktop-compatible notification server
- The `huawei-wmi` kernel module and Fn+X events using scancodes `0x0041`/`0x0042`

The installer checks `powerprofilesctl`, daemon communication, and the required profiles. If all checks pass, it installs OSD notifications with Linux profile synchronization. Otherwise, it installs OSD notifications only and reports why synchronization is unavailable. Systems using only TLP, auto-cpufreq, TuneD, or another power manager without `power-profiles-daemon` can therefore use the OSD, but not the synchronization feature.

#### May also work on

Other Mechrevo/Tongfang laptops that use the `huawei-wmi` driver. Check with:
```bash
lsmod | grep huawei_wmi
```

### Background & Technical Details

#### Hardware Origins

During reverse engineering, the following was discovered:

| Finding | Details |
|---------|---------|
| **ODM** | Shanghai Longcheer Technology Co., Ltd (上海龙旗科技) |
| **WMI GUID** | `ABBC0F5B-8EA1-11D1-A000-C90629100000` / `ABBC0F5C-8EA1-11D1-A000-C90629100000` |
| **Driver** | `huawei-wmi` (auto-loaded by kernel) |

The Xingyao 14 shares the **same WMI interface as Huawei MateBook laptops**, indicating a common ODM/EC firmware origin. The `huawei-wmi` driver is automatically loaded by the Linux kernel due to matching WMI GUIDs.

#### How Fn+X Works

1. **Fn+X** is handled directly by the Embedded Controller (EC)
2. EC switches performance mode independently (no OS involvement required)
3. EC sends WMI event to notify OS of the mode change
4. The `huawei-wmi` driver receives the event but doesn't recognize the scancode
5. Kernel logs: `input inputXX: Unknown key pressed, code: 0x0041/0x0042`
6. When supported, this tool maps the event to the matching `power-profiles-daemon` profile
7. It displays an OSD notification

#### Scancode Mapping

| Scancode | Mode |
|----------|------|
| `0x0041` | Balanced |
| `0x0042` | Performance |

### Installation

#### Prerequisites

- `huawei-wmi` kernel module (usually auto-loaded)
- `libnotify` (provides `notify-send`)
- Optional for Linux profile synchronization: `power-profiles-daemon` (provides `powerprofilesctl`)

```bash
# Fedora
sudo dnf install libnotify power-profiles-daemon

# Ubuntu/Debian
sudo apt install libnotify-bin power-profiles-daemon

# Arch
sudo pacman -S libnotify power-profiles-daemon

# openSUSE
sudo zypper install libnotify-tools power-profiles-daemon
```

#### Install (Script)

```bash
git clone https://github.com/Rannk2085/Mechrevo-Xingyao-14-Performance-Mode-OSD-14-.git
cd mechrevo-xingyao-osd
chmod +x install.sh
./install.sh
```

#### Install (Manual)

```bash
# 1. Create directories
mkdir -p ~/.local/bin ~/.config/systemd/user

# 2. Copy files
cp scripts/mechrevo-hotkey-monitor.sh ~/.local/bin/
cp systemd/mechrevo-hotkey-osd.service ~/.config/systemd/user/

# 3. Add execute permission
chmod +x ~/.local/bin/mechrevo-hotkey-monitor.sh

# 4. Enable and start service
systemctl --user daemon-reload
systemctl --user enable --now mechrevo-hotkey-osd.service
```

#### Uninstall

```bash
# Using script
./uninstall.sh

# Or manually
systemctl --user disable --now mechrevo-hotkey-osd.service
rm -f ~/.local/bin/mechrevo-hotkey-monitor.sh
rm -f ~/.config/systemd/user/mechrevo-hotkey-osd.service
systemctl --user daemon-reload
```

### Usage

Simply press **Fn+X** to switch performance modes. When synchronization is supported, the matching Linux power profile is selected. An OSD notification appears in either case:

- **Balanced** - Balance between performance and power
- **Performance** - Maximum performance

Check the synchronized Linux profile with:

```bash
powerprofilesctl get
```

#### Manual Commands

```bash
# Check service status
systemctl --user status mechrevo-hotkey-osd.service

# Restart service
systemctl --user restart mechrevo-hotkey-osd.service

# Stop service
systemctl --user stop mechrevo-hotkey-osd.service

# Disable autostart
systemctl --user disable mechrevo-hotkey-osd.service
```

### File Locations

| File | Path |
|------|------|
| Script | `~/.local/bin/mechrevo-hotkey-monitor.sh` |
| Service | `~/.config/systemd/user/mechrevo-hotkey-osd.service` |
| Runtime | `/tmp/mechrevo-osd-notify-id` (auto-created) |

### Troubleshooting

#### No OSD appears when pressing Fn+X

1. Check if `huawei-wmi` is loaded:
   ```bash
   lsmod | grep huawei_wmi
   ```

2. Check if kernel receives the key events:
   ```bash
   journalctl -f -k | grep "Unknown key"
   ```
   Press Fn+X and see if `code: 0x0041` or `code: 0x0042` appears.

3. Check service status:
   ```bash
   systemctl --user status mechrevo-hotkey-osd.service
   ```

#### Different scancodes on your device

If your device shows different scancodes, edit `~/.local/bin/mechrevo-hotkey-monitor.sh` and modify the `get_mode_info()` function.

### Contributing

Issues and pull requests are welcome. If you have a similar Mechrevo/Tongfang laptop and want to add support, please share:

- Output of `cat /sys/class/dmi/id/product_name`
- Output of `cat /sys/class/dmi/id/board_name`
- Scancodes shown when pressing Fn+X (from `journalctl -f -k | grep "Unknown key"`)

### License

MIT License

---

<a name="中文"></a>
## 中文

在 Linux 系统上为机械革命 星耀14 笔记本提供 Fn+X 性能模式切换的 OSD 通知显示。基于华为 (Huawei) WMI 驱动，由龙旗科技 (Longcheer) 代工。

### 功能特性

- 通过 Fn+X 切换 **平衡模式** 和 **性能模式** 时显示 OSD 通知
- 系统支持时同步 Linux 电源档位：`0x0041` 设置为 `balanced`，`0x0042` 设置为 `performance`
- 通过 systemd 用户服务实现开机自启
- 不依赖特定桌面环境：兼容 KDE、GNOME、Cinnamon 及其他实现 Freedesktop 通知接口的通知服务

### 兼容性

| 项目 | 详情 |
|------|------|
| 型号 | 机械革命 星耀14 (Mechrevo Xingyao 14) |
| 主板 | P916F-STX (Strix Point 平台) |
| 处理器 | AMD Ryzen AI 9 H 365 / Ryzen 7 H 255 |
| 测试系统 | Fedora 43 (内核 6.18+) |

#### Linux 环境要求

本工具不绑定特定发行版或桌面环境，但并非适用于所有 Linux 配置。Linux 电源档位联动要求：

- 使用 systemd 和 journald，且用户服务有权限读取内核日志
- 安装并运行 `power-profiles-daemon`，提供 `powerprofilesctl`
- 硬件和守护进程同时提供 `balanced`、`performance` 档位
- 安装 `notify-send`，并运行兼容 Freedesktop 接口的通知服务
- 加载 `huawei-wmi` 内核模块，Fn+X 产生 `0x0041`/`0x0042` 扫描码

安装脚本会检查 `powerprofilesctl`、守护进程通信和所需档位。全部通过时安装 OSD 通知和 Linux 档位联动；否则说明不适用的原因，但仍然安装 OSD 通知。仅使用 TLP、auto-cpufreq、TuneD 或其他电源管理工具、且没有运行 `power-profiles-daemon` 的系统可以使用 OSD，但不能使用联动功能。

#### 可能兼容的设备

其他使用 `huawei-wmi` 驱动的机械革命/同方笔记本。检查方法：
```bash
lsmod | grep huawei_wmi
```

### 背景与技术细节

#### 硬件溯源

通过逆向分析发现以下信息：

| 发现 | 详情 |
|------|------|
| **ODM 代工厂** | 上海龙旗科技有限公司 (Shanghai Longcheer Technology) |
| **WMI GUID** | `ABBC0F5B-8EA1-11D1-A000-C90629100000` / `ABBC0F5C-8EA1-11D1-A000-C90629100000` |
| **驱动** | `huawei-wmi` (内核自动加载) |

星耀14 与 **华为 MateBook 系列笔记本使用相同的 WMI 接口**，表明它们共享相同的 ODM 代工厂和 EC 固件架构。Linux 内核因检测到匹配的 WMI GUID 而自动加载 `huawei-wmi` 驱动。

#### Fn+X 工作原理

1. **Fn+X** 按键由嵌入式控制器 (EC) 直接处理
2. EC 独立完成性能模式切换（无需操作系统参与）
3. EC 发送 WMI 事件通知操作系统模式已切换
4. `huawei-wmi` 驱动接收到事件但不识别该扫描码
5. 内核日志显示：`input inputXX: Unknown key pressed, code: 0x0041/0x0042`
6. 系统支持时，本工具将事件映射到对应的 `power-profiles-daemon` 档位
7. 显示 OSD 通知

#### 扫描码映射

| 扫描码 | 模式 |
|--------|------|
| `0x0041` | 平衡模式 (Balanced) |
| `0x0042` | 性能模式 (Performance) |

### 安装

#### 前置条件

- `huawei-wmi` 内核模块（通常自动加载）
- `libnotify`（提供 `notify-send` 命令）
- Linux 档位联动的可选依赖：`power-profiles-daemon`（提供 `powerprofilesctl` 命令）

```bash
# Fedora
sudo dnf install libnotify power-profiles-daemon

# Ubuntu/Debian
sudo apt install libnotify-bin power-profiles-daemon

# Arch
sudo pacman -S libnotify power-profiles-daemon

# openSUSE
sudo zypper install libnotify-tools power-profiles-daemon
```

#### 安装（脚本）

```bash
git clone https://github.com/Rannk2085/Mechrevo-Xingyao-14-Performance-Mode-OSD-14-.git
cd mechrevo-xingyao-osd
chmod +x install.sh
./install.sh
```

#### 安装（手动）

```bash
# 1. 创建目录
mkdir -p ~/.local/bin ~/.config/systemd/user

# 2. 复制文件
cp scripts/mechrevo-hotkey-monitor.sh ~/.local/bin/
cp systemd/mechrevo-hotkey-osd.service ~/.config/systemd/user/

# 3. 添加执行权限
chmod +x ~/.local/bin/mechrevo-hotkey-monitor.sh

# 4. 启用并启动服务
systemctl --user daemon-reload
systemctl --user enable --now mechrevo-hotkey-osd.service
```

#### 卸载

```bash
# 使用脚本
./uninstall.sh

# 或手动卸载
systemctl --user disable --now mechrevo-hotkey-osd.service
rm -f ~/.local/bin/mechrevo-hotkey-monitor.sh
rm -f ~/.config/systemd/user/mechrevo-hotkey-osd.service
systemctl --user daemon-reload
```

### 使用方法

按 **Fn+X** 切换性能模式时，如果系统支持联动，脚本会选择对应的 Linux 电源档位；无论是否支持联动，都会显示 OSD 通知：

- **Balanced** - 性能与功耗平衡
- **Performance** - 最高性能

可用以下命令检查联动后的 Linux 档位：

```bash
powerprofilesctl get
```

#### 手动命令

```bash
# 查看服务状态
systemctl --user status mechrevo-hotkey-osd.service

# 重启服务
systemctl --user restart mechrevo-hotkey-osd.service

# 停止服务
systemctl --user stop mechrevo-hotkey-osd.service

# 禁用开机自启
systemctl --user disable mechrevo-hotkey-osd.service
```

### 文件位置

| 文件 | 路径 |
|------|------|
| 脚本 | `~/.local/bin/mechrevo-hotkey-monitor.sh` |
| 服务 | `~/.config/systemd/user/mechrevo-hotkey-osd.service` |
| 运行时文件 | `/tmp/mechrevo-osd-notify-id` (自动创建) |

### 故障排除

#### 按 Fn+X 没有 OSD 弹出

1. 检查 `huawei-wmi` 是否已加载：
   ```bash
   lsmod | grep huawei_wmi
   ```

2. 检查内核是否收到按键事件：
   ```bash
   journalctl -f -k | grep "Unknown key"
   ```
   按 Fn+X 查看是否出现 `code: 0x0041` 或 `code: 0x0042`。

3. 检查服务状态：
   ```bash
   systemctl --user status mechrevo-hotkey-osd.service
   ```

#### 设备扫描码不同

如果你的设备显示不同的扫描码，请编辑 `~/.local/bin/mechrevo-hotkey-monitor.sh` 文件，修改 `get_mode_info()` 函数中的扫描码映射。

### 贡献

欢迎提交 Issue 和 Pull Request。如果你有类似的机械革命/同方笔记本并想添加支持，请分享以下信息：

- `cat /sys/class/dmi/id/product_name` 的输出
- `cat /sys/class/dmi/id/board_name` 的输出
- 按 Fn+X 时显示的扫描码（通过 `journalctl -f -k | grep "Unknown key"` 查看）

### 许可证

MIT License

### 致谢

- 基于机械革命 Windows OSD 驱动的逆向分析
- `huawei-wmi` 内核驱动作者 Ayman Bagabas
