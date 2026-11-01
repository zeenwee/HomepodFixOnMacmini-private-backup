# 操作与恢复

## 当前安装位置

- 任务：`/Library/LaunchDaemons/local.codex.homepod-network.plist`
- 脚本：`/Library/PrivilegedHelperTools/local.codex.homepod-network.zsh`
- HomePod 地址状态：`/var/db/local.codex.homepod-network/homepod-ip`
- 输出与错误日志：`/var/log/local.codex.homepod-network.log`

任务仅使用 `RunAtLoad`。启动时最多等 60 秒，让 en0/en1 获得 IPv4 地址，然后执行一次路由恢复并退出。没有 `StartInterval`、KeepAlive、网络变化或唤醒触发器。若启动时网络尚未准备好，需要用户之后手动恢复。

## 安装前

先备份并记录 `networksetup -getinfo Ethernet`、`networksetup -getinfo Wi-Fi`、`networksetup -listnetworkserviceorder` 和当前路由表。确认接口、网络服务名称、网关、HomePod 主机名都符合本机实际情况。安装脚本为本机首次安装脚本，已有任务时需先检查，而非反复执行。

本项目的回退脚本恢复的是本机原始基线：Ethernet 优先、两个服务自动 IPv6。它不是通用的任意网络配置备份恢复工具。

## 持久化设置

安装执行 Ethernet IPv6 Off、Wi-Fi IPv6 Link-local only 及 Wi-Fi 优先级设置。这些设置由 macOS 保留。公网 IPv4 两条 `/1` 路由及 HomePod 主机路由不跨重启保留，故由开机任务恢复。

HomePod 主机名由 Bonjour 查询，避免仅硬编码当时的 IP。仅当解析地址位于 Wi-Fi 当前 IPv4 子网时才创建主机路由。脚本没有持续监视地址变化；异常时按需手动处理。

脚本不改变系统代理，不创建 sudo 免密规则，不保存管理员密码，不会定时重启音频服务。

## 手动恢复和验证

```bash
sudo /bin/zsh /Library/PrivilegedHelperTools/local.codex.homepod-network.zsh
launchctl print system/local.codex.homepod-network
route -n get 223.5.5.5
route -n get 192.168.1.27
```

路由应分别显示 en0 和 en1。任务执行完成后的 `state = not running` 正常，检查 `last exit code = 0`。路由检查不能替代实际试听。

本机代理测试：

```bash
curl --proxy http://127.0.0.1:7899 --noproxy '' \
  --connect-timeout 5 --max-time 15 -sS -o /dev/null \
  -w 'HTTP status: %{http_code}\n' https://www.apple.com
```

## 完全恢复原网络配置

```bash
sudo /bin/zsh scripts/uninstall-homepod-network.zsh
```

该脚本卸载开机任务、删除本方案 IPv4 路由、将 Ethernet/Wi-Fi 恢复自动 IPv6，并恢复 Ethernet 优先的服务顺序。它不删除其他应用的代理、VPN 或 Tailscale 设置。

## 本次移除定时检查的备份

本机保留旧版文件于 `/Library/Application Support/CodexHomePodNetwork/backup-before-boot-only/`。这只是恢复历史版本的备份；当前最终方案不需要也不会执行 30 秒定时检查。

## 限制

- 未实际重启验证完整启动流程。
- 网络名称、接口编号、服务列表或设备主机名改变后需要手动调整。
- 关闭公网 IPv6 会影响 IPv6-only 访问。
- 公网路由以普通系统选路为准；应用显式绑定接口、VPN/TUN 或后续新路由可能改变实际路径。
- 断开网线或 Wi-Fi 后没有自动切换修复任务；察觉异常时手动检查。
