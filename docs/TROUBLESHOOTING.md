# 排查总结

## 症状和范围

1. iPhone 投放正常，Mac 有线投放失败。
2. Mac 单独使用 Wi-Fi 可以播放。
3. 双连接下，选择 HomePod 后短暂播放约 2 秒，然后自动退回 Mac 内置扬声器。
4. 光猫直接连接 Mac，有线与 AP 无线均处于 `192.168.1.0/24`。

这些现象将重点缩小到 Mac 的双接口通信路径，但不能仅据此断定光猫存在隔离。

## 关键证据

- Bonjour 在 en0、en1 上都能发现 HomePod。
- HomePod 的 TCP 7000 端口可访问。这只能证明控制端口可达，不能证明流媒体和时钟同步完整可用。
- AirPlayXPCHelper 的 APSNetworkClockPTP 日志多次显示 `InterfaceName: en0`，首选地址为 HomePod 的 `fe80::` 链路本地 IPv6 地址。
- 日志出现时钟 ID 不匹配、播放 SetRate 失败等事件（例如 `-71974`）；错误码本身未被独立解释，不应将其当成唯一根因。
- IPv4 和全局 IPv6 主机路由切到 en1 后仍断开，说明这些路由没有覆盖接口绑定的链路本地 IPv6 通信。

## 尝试与结果

| 操作 | 结果 |
| --- | --- |
| 仅连接 Wi-Fi | 用户确认可以播放 |
| 为 HomePod IPv4、全局 IPv6 添加 en1 主机路由 | 仍短暂出声后断开 |
| Wi-Fi 优先，公网 IPv4/IPv6 使用有线分流路由 | 仍断开；时钟同步仍选 en0 |
| 普通 `killall AirPlayXPCHelper` | 当时未实际重启，PID 和启动时间未变化 |
| `sudo killall -9 AirPlayXPCHelper` | 进程确实重启，但仍断开 |
| Ethernet IPv6 Off，Wi-Fi IPv6 Link-local only，然后重启 AirPlay 服务 | 用户确认持续播放正常 |
| 初版每 30 秒恢复路由 | 已依用户要求移除 |
| 最终仅开机恢复一次 | 任务加载及首次执行成功，无周期触发；未实际重启验证 |

有效配置支持“有线 IPv6 接口选择与本次故障相关”的判断，但没有通过抓包证明底层全部因果关系。

## 代理影响

当时 FlClash 的 HTTP、HTTPS、SOCKS 系统代理均为 IPv4 回环地址 `127.0.0.1:7899`。调整后通过该 HTTP 代理访问 HTTPS 网站，实测 HTTP 200。

IPv4 本地代理和支持 IPv4 的节点在该测试中正常；仅支持 IPv6 的代理节点、IPv6 直连目标或强制 IPv6 的规则可能受影响。测试不代表所有代理节点或 TUN 配置均已验证。

## 排查命令

```bash
networksetup -listnetworkserviceorder
scutil --nwi
scutil --proxy
route -n get 223.5.5.5
route -n get 192.168.1.27
dns-sd -B _airplay._tcp local.
```

`dns-sd` 持续运行，使用 Ctrl-C 退出。不要把完整代理配置、原始日志或密码直接提交到仓库。

日志示例：

```bash
/usr/bin/log show --last 3m --style compact --info \
  --predicate 'process == "AirPlayXPCHelper" AND category == "APSNetworkClockPTP"'
```

## 参考

- [Apple：AirPlay 无法正常工作](https://support.apple.com/zh-cn/102587)
- [Apple：使用 AirPlay 流化音频](https://support.apple.com/en-gb/105068)
- [Apple：调整网络服务顺序](https://support.apple.com/guide/mac-help/change-order-network-services-mac-mchlp2711/mac)
- [Apple：修改 TCP/IP 设置](https://support.apple.com/en-ie/guide/mac-help/mh14129/mac)
