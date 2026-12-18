# Director Orchestrator（Antigravity 主控多 Agent 协作插件）

一套面向技术管理者与研发负责人的三层虚拟研发团队智能编排插件（v3.0）：**日常只在 Antigravity 一个主控窗口丢目标，随时在 Orca 桌面端查看各 Agent 并行进度**；主控自动完成 **L1/L2/L3 需求分级路由**、**OpenCode 开发 → 自动测试 → Codex 强制 Review → 自动打回返工闭环**，以及 **飞书进度 × 本地 Git 真实提交交叉巡检（抓隐性延期 + 1 分钟总监晨报）**，全面适配自建 GitLab、Gitee 与 GitHub。

## 目录结构

```text
director-orchestrator/
├── plugin.json                                     # Antigravity 插件清单
├── rules/
│   └── AGENTS.md                                   # 主控行为规则（汇报风格、先问清单、改全与核实）
├── skills/
│   ├── multi-agent-orchestrator/
│   │   ├── SKILL.md                                # L1/L2/L3 自动分级路由与自动返工编排指南（v3.0）
│   │   └── scripts/
│   │       ├── auto-dev-loop                       # 全自动开发→测试→Codex审查→打回返工闭环引擎
│   │       ├── orca-dispatch                       # Orca 桌面端可视化并行派活封装（支持关联 GitLab MR/Issue）
│   │       ├── opencode-worker                     # OpenCode 常规代码/单测/文档主力执行封装
│   │       ├── codex-worker                        # Codex 沙箱派活封装（核心难点攻坚，配合 git worktree）
│   │       ├── codex-review                        # Codex 通用强制代码审查封装（GitLab / Gitee / GitHub）
│   │       └── claude-ask                          # Claude 只读高阶顾问封装（省额度按需触发）
│   └── feishu-project-sync/
│       ├── SKILL.md                                # 飞书 × Git 隐性延期预警、1 分钟总监晨报与周报技能
│       └── scripts/
│           ├── setup-feishu-mcp                    # 飞书官方 MCP 本机私有配置与 OAuth 登录脚本
│           └── git-pulse                           # 本地多仓库活跃度与隐性延期扫描（仅存本机配置）
├── install.sh                                      # 一键安装 / 体检 / 卸载脚本
├── docs/
│   └── WORKFLOW_GUIDE.md                           # 日常需求设计与开发协作教学手册（含提问模板）
└── README.md
```

## 快速安装（1 分钟复刻）

```bash
chmod +x install.sh
./install.sh
```

脚本会自动完成三件事：
1. 将本插件软链到 `~/.gemini/config/plugins/director-orchestrator`（Antigravity 自动发现并启用）。
2. 将 `auto-dev-loop`、`orca-dispatch`、`opencode-worker`、`codex-worker`、`codex-review`、`claude-ask`、`setup-feishu-mcp`、`git-pulse` 软链到 `~/.local/bin/`。
3. 运行环境体检，检查 `claude`、`codex`、`opencode`、`orca`、`git` 是否就绪（缺少某个 CLI 时会自动降级，不影响主控运行）。

### 可选：一键接入飞书官方 MCP

如果你使用飞书管理多维表格、云文档、知识库、任务或项目群，在飞书开放平台准备好企业自建应用（重定向 URL 配为 `http://localhost:3000/callback`）后，直接在本机终端运行：

```bash
setup-feishu-mcp
```

脚本会交互式引导你输入 `App ID` 与 `App Secret`，将其以 `600` 权限仅写入本机私有文件 `~/.gemini/config/mcp_config.json`（**绝不进入本仓库**），并自动拉起浏览器完成 OAuth 个人授权。后续授权过期时运行 `setup-feishu-mcp --login` 即可刷新。

## 日常怎么用

> 完整上手教程、全景流程图与 5 大高频场景提问模板，请直接阅读：**[日常协作教学手册（docs/WORKFLOW_GUIDE.md）](./docs/WORKFLOW_GUIDE.md)**。

安装完成后，**不需要记忆或手动敲任何命令**，照常在 Antigravity 对话即可：
- **需求自动分级 + 自动返工闭环**：只需给一句业务目标，主控自动分 L1（主控秒掉）/ L2（OpenCode 写 + 自动测试 + Codex Review + 不通过自动返工最多 2 轮）/ L3（先出方案对比拍板再拆活），只把绿灯成品交给你。
- **主动巡检 & 1 分钟总监晨报**：用 `git-pulse --add <本地仓库> [项目名]` 登记你的核心项目后，主控可自动交叉比对飞书多维表格与本地 Git 真实提交，第一时间揪出「表格进行中但代码静默 ≥ 3 天」的隐性延期。
- **Antigravity 指挥 + Orca 看板**：在 Antigravity 说需求与拍板，派出去的并行任务会自动出现在 Orca 桌面端工位里，随时可围观或接管。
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
