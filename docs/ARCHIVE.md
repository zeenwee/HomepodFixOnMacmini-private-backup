# 当前项目资料归档

该仓库归纳当前工作目录中的全部项目文档及脚本。没有包含全局 AGENTS.md、聊天原文、管理员密码或凭据。

| 原项目资料 | 归档位置 | 说明 |
| --- | --- | --- |
| outputs/HomePod固化设置说明.md | archive/outputs/HomePod固化设置说明.md | 最终只在开机恢复一次的配置说明 |
| outputs/恢复原网络设置.command | archive/outputs/恢复原网络设置.command | 本机完整撤销脚本 |
| outputs/管理员操作偏好.md | archive/outputs/管理员操作偏好.md | 仅保留与本项目相关的执行和恢复偏好，移除全局凭据存储细节 |
| work/homepod-network.zsh | archive/work/homepod-network.zsh | 当前启动恢复脚本 |
| work/local.codex.homepod-network.plist | archive/work/local.codex.homepod-network.plist | 无周期检查的 LaunchDaemon |
| work/install-homepod-network.zsh | archive/work/install-homepod-network.zsh | 本机首次安装脚本 |
| work/set-homepod-boot-only.zsh | archive/work/set-homepod-boot-only.zsh | 从定时版切换为开机一次的历史操作 |
| work/test-homepod-ipv6.zsh | archive/work/test-homepod-ipv6.zsh | 最终有效 IPv6 配置的历史测试脚本 |

`scripts/` 为当前方案的方便使用副本。`archive/` 用于回顾，不表示里面每个历史脚本都应再次执行。

工作偏好：已授权任务中的管理员操作由代理执行，修改前记录原状态并保留可操作的恢复方法；未来异常时按需人工触发检查，不持续轮询。
