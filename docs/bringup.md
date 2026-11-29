# SM7150 (EEBBK S6 / H130) bring-up 记录

## 1. 保留内存地址错位（最关键）

从设备提取的 DTB 里 reserved-memory 与厂商实际布局不一致，导致：

- ADSP：`qcom_scm_pas_mem_setup -22`、`failed to authenticate image`
- Modem：启动 40s 后 `DOG detects stalled initialization`

Android 实际布局（从运行中的 Android `/proc/device-tree` 读取）：

| 区域 | 地址 | 大小 |
|---|---|---|
| modem | 0x8b000000 | 0x3400000 |
| adsp | 0x95700000 | 0x1e00000 |
| cdsp | 0x93900000 | 0x1e00000 |
| wlan_msa | 0x97500000 | 0x180000 |

修正 DTB 后 ADSP 一次启动成功，Modem 不再报 auth 错误。

## 2. Modem / EFS

- 节点：`remoteproc@4080000`，compatible `qcom,sm7150-mpss-pas`
- 驱动需在 `qcom_q6v5_pas.c` 增加 `qcom,sm7150-mpss-pas` → `mpss_resource_init`
- 固件名从 `modem.mbn` 改为 `modem.mdt`（分段镜像）
- 固件从 vendor 分区 `/dev/sde4` 提取：`modem.mdt` + `modem.bXX` + `modemuw.jsn`
- 必须运行 `rmtfs`（EFS：modemst1/2、fsc、fsg），否则 40s 崩溃
- SMS/GPS 等需要真实 EFS；本仓库用分区副本 `/var/lib/rmtfs/`

## 3. WCN3990 WiFi（ath10k）

Modem 内部有一个 WLAN PD（`msm/modem/wlan_pd`）。链路依赖四个服务：

1. `rmtfs`：EFS
2. `tqftpserv`：Modem 通过内部 TFTP 取 `wlanmdsp.mbn`、写 `server_check.txt`
3. `pd-mapper`（内核 `CONFIG_QCOM_PD_MAPPER=m`）：回答 `kernel/elf_loader` 查询
4. PDR 监听：本仓库 `wlanpd_pdr.ko` 注册 `wlan/fw` → `msm/modem/wlan_pd`，让 mainline 回 ACK

四个都就绪后再启动 Modem，WLFW service 69 才出现：

```
qrtr-lookup
69 1 0 0 31 ATH10k WLAN firmware service
```

之后 `ath10k_snoc` 下载固件，`wld0` 出现。若开机时 ath10k 先 probe 失败，由
`wifi-reload.service` 在 Modem 就绪后重新加载。

已知小问题：`chan info: invalid frequency 0 (idx 41 out of bounds)` 周期性出现，
扫描/连接不受影响，疑与 BDF/regdb 缺失有关。

## 4. 触摸与旋转

- 面板原生 1600x2176 竖屏；目标固定横屏（GNOME `rotation=left`，即 270°）
- fbcon：`fbcon=rotate:3`
- 触摸：udev `LIBINPUT_CALIBRATION_MATRIX="0 1 0 -1 0 1"`（必须重启 GDM 才生效）
- `monitors.xml` 需要同时放到 `/home/<user>/.config`、`/root/.config`、`/var/lib/gdm/.config`

## 5. 仍未完成

- **GPU/显示**：`display-subsystem@ae00000` 仍 disabled；需要本机 panel 驱动与
  mdss/dsi 节点，参考 sm7150-mainline v7.2 与 `firmware-adreno-gpu`
- **电池/充电**：PM6150 的 SMB5/QGauge 无 mainline 驱动；已加载 SPMI ADC5 提供
  电压遥测；充电为 PMIC 硬件默认行为
- **蓝牙**：WCN3990 BT 未验证
- **传感器**：ADSP sensor PD 固件缺失
