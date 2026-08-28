[XRed_RAT_Analysis_Report.md](https://github.com/user-attachments/files/31550800/XRed_RAT_Analysis_Report.md)
# XRed RAT（XRed57 变种）恶意软件分析报告

> **免责声明：** 本报告仅供网络安全研究与教育用途。分析样本为已知恶意软件，仅在隔离环境中进行静态分析。

---

## 📋 样本信息

| 字段 | 详情 |
|------|------|
| **文件名** | 欧加智能线刷V3.7.exe |
| **文件大小** | 67.8 MB（压缩包 69 MB） |
| **文件类型** | PE32 可执行文件（Delphi/Borland VCL 编写） |
| **恶意家族** | XRed RAT（XRed57 变种） |
| **威胁标签** | Worm:Win32/AutoRun!pz（微软 Defender） |
| **威胁等级** | 🔴 严重（远程访问木马 + 蠕虫） |
| **分析方式** | 纯静态分析（未运行样本） |

---

## 🔍 分析概述

该样本伪装成手机线刷工具（"欧加智能线刷V3.7"），实际上是一个基于 **Delphi/Borland VCL** 框架编写的**远程访问木马（RAT）**，属于 **XRed 恶意软件家族的 XRed57 变种**。

该恶意软件具有以下特征：
- 沙箱/虚拟机检测（在分析环境中不执行恶意行为）
- 通过 AutoRun 实现 U 盘蠕虫传播
- 进程注入隐藏自身
- 键盘记录与屏幕截图
- C2 通信 + 三重下载冗余
- 通过 Gmail SMTP 外泄数据

---

## 🏗️ PE 结构分析

### 文件异常特征

| 异常项 | 描述 |
|--------|------|
| 节区名称 | 被乱码覆盖（正常的 .text、.data、.rsrc 等被破坏） |
| Raw Offset | 所有节区的 Raw Offset 被设置为 0（高度异常） |
| 文件体积 | 67.8 MB — 远超正常线刷工具，推测包含大量填充数据或内嵌资源 |
| 编译时间戳 | 可能被篡改 |

### 关键 API 导入表

| 功能类别 | API |
|----------|-----|
| **进程/内存操作** | `CreateRemoteThread`、`WriteProcessMemory`、`VirtualAllocEx`、`OpenProcess`、`CreateProcess` |
| **键盘记录** | `SetWindowsHookEx`、`GetAsyncKeyState`、`GetKeyState`、`GetForegroundWindow` |
| **网络通信** | `WSAStartup`、`send`、`recv`、`connect`、`InternetOpen`、`InternetOpenUrl`、`HttpSendRequest` |
| **文件操作** | `CreateFile`、`WriteFile`、`CopyFile`、`DeleteFile`、`FindFirstFile` |
| **注册表操作** | `RegOpenKeyEx`、`RegSetValueEx`、`RegCreateKey` |
| **服务/驱动** | `CreateService`、`StartService`、`OpenSCManager` |
| **屏幕捕获** | `GetDC`、`BitBlt`、`CreateCompatibleDC` |

---

## 🌐 C2 通信基础设施

### C2 服务器

| 角色 | 地址 | 协议 |
|------|------|------|
| **主 C2 服务器** | `xred.mooo.com:1199` | TCP |
| **备用 C2（DDNS）** | `freedns.afraid.org` | TCP |
| **历史 C2** | `xred.site50.net` | TCP |

### 三重下载冗余机制

恶意软件配置了**三个独立的下载源**，确保 payload 可靠下发：

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   主 C2 服务器   │     │    Dropbox      │     │   Google Drive  │
│ xred.mooo.com   │────▶│   公开链接       │────▶│   公开链接       │
│    :1199        │     │   （备用）       │     │   （兜底）       │
└─────────────────┘     └─────────────────┘     └─────────────────┘
```

即使 C2 服务器被封锁，攻击者仍能通过公开云服务分发恶意组件。

### SMTP 数据外泄

| 字段 | 值 |
|------|-----|
| **SMTP 服务器** | `smtp.gmail.com:465`（SSL） |
| **邮箱账号** | 内置 Gmail 账号（凭提取自配置块） |
| **外泄内容** | 键盘记录、屏幕截图、剪贴板数据、系统信息 |

---

## ⚙️ 恶意功能详细分析

### 1. 持久化机制

恶意软件采用**多种冗余持久化方式**确保系统重启后仍能运行：

```
注册表自启动
├── HKLM\Software\Microsoft\Windows\CurrentVersion\Run → Synaptics.exe
├── HKCU\Software\Microsoft\Windows\CurrentVersion\Run → Synaptics.exe
└── WOW6432Node\...\Run → Synaptics.exe

系统服务
├── Synaptics
├── SynapticsService
├── cachex
└── XRedService

计划任务
└── （名称待动态分析确认）

文件释放
├── C:\Windows\Synaptics.exe （主副本）
├── C:\Windows\Synaptics2X.exe
├── C:\Windows\xred.exe
├── C:\Windows\cachex.exe
├── %TEMP%\ （临时目录）
├── %APPDATA%\ （应用数据）
└── %LOCALAPPDATA%\ （本地数据）
```

### 2. U 盘蠕虫（AutoRun）

```
用户插入 U 盘
      │
      ▼
检测到 WM_DEVICECHANGE 消息
      │
      ▼
在 U 盘根目录创建 autorun.inf
      │
      ▼
将自身复制为 U 盘中的 Synaptics.exe
      │
      ▼
设置文件为隐藏 + 系统属性
      │
      ▼
当 U 盘插入其他电脑时 → AutoRun 自动执行病毒
```

**autorun.inf 内容：**
```ini
[AutoRun]
open=Synaptics.exe
shell\open\command=Synaptics.exe
```

### 3. 进程注入

经典注入链：
1. `OpenProcess` — 获取目标进程句柄
2. `VirtualAllocEx` — 在目标进程中分配内存
3. `WriteProcessMemory` — 写入恶意代码
4. `CreateRemoteThread` — 远程执行

目标进程通常为 `explorer.exe` 或浏览器进程。

### 4. 键盘记录

- 通过 `SetWindowsHookEx` 设置全局键盘钩子（`WH_KEYBOARD_LL`）
- 通过 `GetAsyncKeyState` 轮询按键状态
- 通过 `GetForegroundWindow` + `GetWindowText` 记录窗口标题
- 记录内容保存到本地加密文件，定期通过 SMTP 发送

### 5. 屏幕截图

- 使用 `GetDC` + `BitBlt` + `CreateCompatibleDC` 进行屏幕捕获
- 可能按定时器间隔自动截图

### 6. 下载执行

- 从 C2 或云存储下载额外恶意组件
- 使用 `InternetOpen` / `InternetOpenUrl` / `HttpSendRequest` 进行 HTTP 下载
- 下载后通过 `WinExec` / `CreateProcess` 执行

---

## 🛡️ 反检测技术

| 技术 | 描述 |
|------|------|
| **沙箱检测** | 检测虚拟机环境（VMWare、VirtualBox 特征），在沙箱中不执行恶意行为 |
| **PE 混淆** | 节区名乱码、Raw Offset 清零，增加静态分析难度 |
| **进程伪装** | 使用 Synaptics（知名触控板驱动名）作为进程名，降低用户警惕 |
| **文件隐藏** | 设置隐藏 + 系统属性，资源管理器中不可见 |
| **多重持久化** | 注册表 + 服务 + 计划任务，确保被杀后能恢复 |
| **加密通信** | C2 通信可能经过加密，规避网络检测 |

---

## 🔄 病毒触发与执行流程

```
1. 用户双击"欧加智能线刷V3.7.exe"
         │
2. 释放病毒副本到 C:\Windows\Synaptics.exe
         │
3. 写入注册表自启动项（HKLM/HKCU Run）
         │
4. 安装系统服务（SynapticsService）
         │
5. 创建计划任务
         │
6. 注入 explorer.exe 隐藏自身
         │
7. 连接 C2 服务器 xred.mooo.com:1199 上线
         │
8. 启动键盘记录线程
         │
9. 启动屏幕截图定时器
         │
10. 监控 U 盘插入事件
         │
11. 接收 C2 指令：
    ├── 下载并执行额外组件
    ├── 按需屏幕截图
    ├── 文件窃取
    └── 系统侦察
         │
12. 通过 SMTP（smtp.gmail.com:465）外泄窃取数据
```

---

## 🎯 威胁情报指标（IOCs）

### 网络指标

| 类型 | 指标 |
|------|------|
| C2 服务器 | `xred.mooo.com:1199` |
| 备用 C2 | `freedns.afraid.org` |
| 历史 C2 | `xred.site50.net` |
| SMTP 服务器 | `smtp.gmail.com:465` |
| 下载源 | Dropbox / Google Drive 公开链接 |

### 文件指标

| 路径 | 说明 |
|------|------|
| `C:\Windows\Synaptics.exe` | 主病毒副本 |
| `C:\Windows\Synaptics2X.exe` | 备用副本 |
| `C:\Windows\xred.exe` | 组件 |
| `C:\Windows\cachex.exe` | 缓存组件 |
| `C:\Windows\System32\cachex.ini` | 配置文件 |
| `%TEMP%\*.tmp` | 临时释放文件 |
| `%APPDATA%\cachex.ini` | 数据文件 |
| `%APPDATA%\SUpdate.ini` | 设置文件 |
| `X:\autorun.inf` | U 盘蠕虫触发器（所有盘符） |
| `X:\Synaptics.exe` | U 盘蠕虫载荷 |

### 注册表指标

| 键路径 | 值 |
|--------|-----|
| `HKLM\...\Run\Synaptics` | `C:\Windows\Synaptics.exe` |
| `HKCU\...\Run\Synaptics` | `C:\Windows\Synaptics.exe` |
| `HKLM\...\Services\Synaptics` | 服务项 |
| `HKLM\...\Services\SynapticsService` | 服务项 |
| `HKLM\SOFTWARE\WOW6432Node\...` | 32位兼容项 |

### 服务/任务指标

| 类型 | 名称 |
|------|------|
| 服务 | `Synaptics`、`SynapticsService`、`cachex`、`XRedService` |
| 计划任务 | `Synaptics`、`SynapticsUpdate`、`cachex`、`XRedUpdate` |

---

## 🧹 清除指南

### 自动清除

使用配套脚本 `kill_xred.bat`（以管理员身份运行）：

```batch
kill_xred.bat
```

脚本执行步骤：
1. 终止恶意进程
2. 删除恶意文件
3. 清理注册表自启动项
4. 删除恶意服务
5. 删除计划任务
6. 清理 U 盘感染
7. 添加防火墙规则（阻止 C2 端口）
8. 禁用 AutoRun
9. 验证清理结果

### 手动清除

1. **进入安全模式**
2. **终止进程：** `Synaptics.exe`、`Synaptics2X`、`xred.exe`、`cachex.exe`
3. **删除文件：** 清理 `C:\Windows\`、`%TEMP%`、`%APPDATA%`、`%LOCALAPPDATA%`
4. **清理注册表：** 删除 HKLM/HKCU 的 Run/RunOnce 中的恶意项
5. **删除服务：** `sc delete Synaptics` 等
6. **删除计划任务：** `schtasks /Delete /TN Synaptics /F`
7. **清理 U 盘：** 删除所有盘符中的 `autorun.inf` 和 `Synaptics.exe`
8. **禁用 AutoRun：** 设置 `NoDriveTypeAutoRun` = `0xFF`
9. **阻止 C2：** 防火墙规则封锁端口 1199

---

## 🔬 动态分析说明

> **注意：** 该样本具有沙箱检测能力，在自动化沙箱（如 ANY.RUN、Hybrid Analysis、微步云）中可能无法触发完整恶意行为。

### 推荐动态分析环境

- 使用**物理隔离机**（非虚拟机）
- 监控工具：Process Monitor、Wireshark、API Monitor
- 预期行为：
  - 注入 explorer.exe
  - C2 心跳连接 `xred.mooo.com:1199`
  - SMTP 认证到 `smtp.gmail.com:465`
  - U 盘设备监控
  - 键盘记录钩子安装

---

## 📊 检测规则

### YARA 规则（参考）

```yara
rule XRed_RAT_XRed57 {
    meta:
        description = "XRed RAT XRed57 变种"
        author = "恶意软件分析报告"
        date = "2026-08-28"
    
    strings:
        $c2 = "xred.mooo.com" ascii wide
        $smtp = "smtp.gmail.com" ascii wide
        $mutex = "Synaptics" ascii wide
        $ddns = "freedns.afraid.org" ascii wide
        $service1 = "SynapticsService" ascii wide
        $service2 = "XRedService" ascii wide
        $file1 = "cachex.ini" ascii wide
        $file2 = "SUpdate.ini" ascii wide
        $autorun = "shell\\open\\command" ascii wide
    
    condition:
        uint16(0) == 0x5A4D and
        6 of them
}
```

### Snort/Suricata 规则

```
alert tcp any any -> any 1199 (msg:"XRed RAT C2 通信"; sid:1000001; rev:1;)
alert tcp any any -> any 465 (msg:"XRed RAT SMTP 数据外泄"; content:"xred"; sid:1000002; rev:1;)
```

---

## 📚 参考资料

- [Microsoft Defender 威胁情报](https://www.microsoft.com/en-us/security/blog/microsoft-defender-threat-intelligence/)
- [VirusTotal - XRed 家族](https://www.virustotal.com)
- [MITRE ATT&CK - T1055 进程注入](https://attack.mitre.org/techniques/T1055/)
- [MITRE ATT&CK - T1056 输入捕获](https://attack.mitre.org/techniques/T1056/)

---

## 📜 许可证与免责声明

本报告仅供**网络安全研究与教育用途**。

- 恶意软件样本**绝不应**在隔离分析环境之外运行
- 提供的 IOC 旨在帮助防御者检测和修复感染
- 作者对本信息的任何滥用不承担责任

---

*报告生成时间：2026年8月28日*
*分析方式：纯静态分析（样本未执行）*
