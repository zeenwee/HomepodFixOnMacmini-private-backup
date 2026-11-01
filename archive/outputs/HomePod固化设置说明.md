# HomePod 网络配置

当前模式：开机恢复一次，不做定时检查。用户察觉异常时再手动检查。

- 保留网线 IPv4 上网、Wi-Fi 本地 IPv6 与 HomePod 通信的配置。
- LaunchDaemon：`/Library/LaunchDaemons/local.codex.homepod-network.plist`。
- 恢复脚本：`/Library/PrivilegedHelperTools/local.codex.homepod-network.zsh`。
- 仅保留 `RunAtLoad`，已移除 `StartInterval`。启动时最多等待 60 秒让网络接口就绪，执行一次后退出，不再持续运行。
- 没有设置网络变化、唤醒或周期性检查触发器。需要时由代理手动检查或运行恢复脚本。

## 恢复方式

完全撤销 HomePod 专用配置：运行同目录的 `恢复原网络设置.command`。

本次修改前的定时版本备份位于：

`/Library/Application Support/CodexHomePodNetwork/backup-before-boot-only/`

如确需恢复旧版定时检查，可用管理员权限依次执行：

```bash
sudo launchctl bootout system/local.codex.homepod-network
sudo cp -p '/Library/Application Support/CodexHomePodNetwork/backup-before-boot-only/local.codex.homepod-network.zsh' /Library/PrivilegedHelperTools/local.codex.homepod-network.zsh
sudo cp -p '/Library/Application Support/CodexHomePodNetwork/backup-before-boot-only/local.codex.homepod-network.plist' /Library/LaunchDaemons/local.codex.homepod-network.plist
sudo launchctl bootstrap system /Library/LaunchDaemons/local.codex.homepod-network.plist
```

已核对任务无定时间隔、首次运行退出码为 0，当前测试的公网路由走 en0、HomePod 路由走 en1。未通过实际重启测试。
