# Director Orchestrator（Antigravity 主控多 Agent 协作插件）

一套面向技术管理者与研发负责人的轻量多 Agent 编排插件：**日常只和 Antigravity 一个主控对话**，由它按任务性质在后台调度 Claude（独立方案顾问）与 Codex（隔离 worktree 写模块 + 自动代码审查），适配自建 GitLab、Gitee 与 GitHub。

## 目录结构

```text
director-orchestrator/
├── plugin.json                                     # Antigravity 插件清单
├── rules/
│   └── AGENTS.md                                   # 主控行为规则（汇报风格、先问清单、改全与核实）
├── skills/
│   └── multi-agent-orchestrator/
│       ├── SKILL.md                                # 派活与审查编排指南
│       └── scripts/
│           ├── claude-ask                          # Claude 只读顾问封装（第二意见 / 交互文案审稿）
│           ├── codex-worker                        # Codex 沙箱派活封装（配合 git worktree）
│           └── codex-review                        # Codex 通用代码审查封装（GitLab / Gitee / GitHub）
├── install.sh                                      # 一键安装 / 体检 / 卸载脚本
└── README.md
```

## 快速安装（1 分钟复刻）

```bash
chmod +x install.sh
./install.sh
```

脚本会自动完成三件事：
1. 将本插件软链到 `~/.gemini/config/plugins/director-orchestrator`（Antigravity 自动发现并启用）。
2. 将 `claude-ask`、`codex-worker`、`codex-review` 软链到 `~/.local/bin/`。
3. 运行环境体检，检查 `claude`、`codex`、`git` 是否就绪（缺少某个 CLI 时会自动降级，不影响主控运行）。

## 日常怎么用

安装完成后，**不需要记忆或手动敲任何命令**，照常在 Antigravity 对话即可：
- **聊重大方案 / 架构选型**：Antigravity 自动并发找 Claude 独立出第二套方案，对比合并后只给你看结论与分歧点。
- **派发独立后端 / 算法 / GIS 模块**：Antigravity 定好接口和验收标准，建隔离 `git worktree` 派给 Codex 后台写，写完后自己读 diff 跑测试。
- **合并到 GitLab / Gitee 主分支前**：自动跑最多 2 轮 `codex-review` 并修复缺陷。
- **红线兜底**：碰到「先问清单」（删数据、停服、花钱、对外发消息、改方向、改密钥/权限）自动停下请示，其余直接推进到底。

## 个性化修改

直接编辑 `rules/AGENTS.md` 即可自定义：
- 调整「先问清单」红线（例如增加“合并主分支前必须确认”）。
- 调整汇报口吻或团队约定的分支/测试规范。

由于采用软链安装，修改本仓库内容后**立即生效**，无需重装。

## 分享给同事或朋友

1. **团队持续同步（推荐）**：把本目录推到自建 GitLab / Gitee，同事 `git clone` 后执行 `./install.sh`；后续更新只需 `git pull`。
2. **项目级零配置共享**：直接将本文件夹放进业务代码仓库的 `.agents/plugins/director-orchestrator/` 提交，团队成员打开 Antigravity 自动生效。
3. **发给外部朋友**：直接打包成 zip 发送，对方解压后运行 `./install.sh` 即可。

## 卸载或临时停用

- **临时停用**：在 Antigravity 设置的插件列表中关闭 `director-orchestrator`。
- **彻底卸载软链**：运行 `./install.sh --uninstall`。
