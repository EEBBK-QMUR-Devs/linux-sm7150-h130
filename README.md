# linux-sm7150-h130

EEBBK S6 / H130 (Qualcomm SM7150, SDMMAGPIE) 的 mainline Linux 移植记录。

设备：1600x2176、UFS、A-only、EEBBK S6
内核：7.3.6-ARCH（自建，非发行版内核）
用户态：Arch Linux ARM + GNOME (Wayland)

## 目录

- `device/` 设备上实际部署的配置（systemd 单元、udev 规则、modules-load、monitors.xml、启动项）
- `dtb/` 各阶段 DTB 与反编译 DTS（最终可用的是 `05-mapfix.dts`）
- `modules/` 自写内核模块（`wlanpd_pdr`：PDR 监听；`msa_assign`：实验性 MSA 移交）
- `docs/bringup.md` 完整 bring-up 记录与踩坑
- `scripts/` 构建与部署脚本

## 当前状态

| 功能 | 状态 |
|---|---|
| UFS / 根分区 | 正常 |
| 显示（simpledrm） | 正常，无 GPU 加速 |
| 触摸 | 正常（横屏校准） |
| ADSP | 正常（PAS） |
| Modem | 正常（PAS + rmtfs EFS） |
| 内置 WCN3990 WiFi | 正常（ath10k + tqftpserv + pd-mapper + PDR 监听） |
| 内置蓝牙 | 未验证 |
| GPU / Adreno 618 | 未完成（需 panel + mdss 启用） |
| 电池 / 充电 | 硬件可充，Linux 无 SMB5/QGauge 驱动 |
| 加速计/传感器 | 未完成 |

## 快速恢复（重装系统后）

1. 部署 `device/etc/` 到 `/etc/`
2. 部署 DTB：`dtb/05-mapfix.dtb` → ESP `/sm7150-uki.dtb`
3. 安装 `linux-sm7150-tools` 里的 `rmtfs/tqftpserv/pd-mapper` 与 systemd 单元
4. 安装 `wlanpd_pdr.ko`（见 `scripts/build-modules.sh`）
5. 重启，Modem/WiFi 应自动就绪
