# HomepodFixOnMacmini

Mac mini 通过有线网络上网，同时通过 Wi-Fi 向 HomePod mini 播放系统音频的排查记录与本机修复配置。

## 问题与最终结果

iPhone 可以正常播放，Mac 在控制中心选择 HomePod 后，播放进度前进但无声，或只响约 2 秒，随后自动切回内置扬声器。Mac 单独使用 Wi-Fi 时正常。

本机实际验证有效的组合是：

- Ethernet 关闭 IPv6，保留 IPv4 上网。
- Wi-Fi 的 IPv6 设为 Link-local only，保留 AirPlay 的本地 IPv6 通信。
- 网络服务顺序为 Wi-Fi、Ethernet、Thunderbolt Bridge、Tailscale。
- 用 IPv4 的两条 `/1` 路由让普通公网流量走有线接口；HomePod IPv4 主机路由走 Wi-Fi。
- 开机执行一次恢复脚本；不设置定时、唤醒或网络变化检查。发生异常时再手动排查。

用户已确认播放恢复正常；本地 FlClash 系统代理经实际 HTTPS 请求测试返回 HTTP 200。开机任务已安装并成功执行，尚未进行实际重启验证。

> 这是针对本机网络的经验方案，并非所有 HomePod 断音问题的通用修复。普通路由检查不能证明应用没有显式绑定其他接口，也不等于验证了整条 AirPlay 音频链路。

## 网络环境

```text
光猫 ── 网线 ── Mac mini Ethernet (en0)
  └── 无线路由器（AP 模式）── Wi-Fi ── Mac mini (en1)、HomePod mini
```

本机有线地址 `192.168.1.10`，Wi-Fi 地址 `192.168.1.24`，网关 `192.168.1.1`；HomePod 当时地址 `192.168.1.27`，主机名 `youxishi-40EDCF682EA0.local.`。地址仅作为案例记录；运行脚本会查询有线 DHCP 网关和 HomePod 主机名。

## 文件

| 路径 | 内容 |
| --- | --- |
| `docs/TROUBLESHOOTING.md` | 排查顺序、日志证据、有效与无效尝试、代理影响 |
| `docs/OPERATIONS.md` | 安装、手动检查、启动机制和恢复方法 |
| `docs/ARCHIVE.md` | 当前项目原始资料与归档对应关系 |
| `scripts/` | 当前版本的恢复脚本、LaunchDaemon、安装与卸载脚本 |
| `archive/` | 原项目资料，历史脚本仅供回顾 |

## 使用

脚本固定使用本机接口 `en0/en1`、服务名和 HomePod 主机名。其他机器需要先核对并修改，不能直接套用。

```bash
networksetup -listnetworkserviceorder
sudo /bin/zsh scripts/install-homepod-network.zsh
```

安装会改变 IPv6、网络优先级并安装系统级开机任务。已有同名任务时不要重复安装；参见 [操作与恢复](docs/OPERATIONS.md)。

需要完全撤销时：

```bash
sudo /bin/zsh scripts/uninstall-homepod-network.zsh
```

仓库不包含管理员密码、GitHub 凭据、全局 AGENTS.md、完整会话或原始系统日志。不要把这些内容加入后续提交。
