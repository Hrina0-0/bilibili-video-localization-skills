# 海外音乐视频本地化 Skill 套装

把日/韩/英的音乐制作、编曲、Vocaloid、K-pop 扒带类 YouTube 视频做成中文内容，四个 skill 覆盖从下载到投稿包装的整条链路。

每个 skill 是一个标准 Agent Skill 目录（`SKILL.md` + `references/`），放进任何支持 skill 的客户端（Claude Code、Cursor、OpenClaw、Dify、LangChain 等）即可被自动触发，也可以直接把 `SKILL.md` 粘给 agent 当提示词用。

## 四个 skill

| skill | 干什么 | 什么时候会用 |
| --- | --- | --- |
| [`youtube-download`](skills/youtube-download/) | 批量下载 YouTube 视频到统一目录，含最高画质 mp4 与封面 | 「下载这几支 YouTube 视频」「带封面一起下」 |
| [`cover-localization`](skills/cover-localization/) | 把封面上的日/韩/英文字换成简体中文，只动文字不动画面 | 「把这张封面汉化」「封面文字翻译」 |
| [`subtitle-localization`](skills/subtitle-localization/) | 把 ASR 字幕听译成纯中文字幕并打包成 zip | 「这个 srt 翻成中文」「字幕打包」 |
| [`video-metadata-localization`](skills/video-metadata-localization/) | 出 B 站投稿方案：标题、标签、看点时间轴、分区，K-pop 另加舆情核查 | 「这个视频怎么发 B 站」「标题标签怎么起」「搬运有没有风险」 |

推荐的完整流程：

```
youtube-download  →  cover-localization  →  subtitle-localization  →  video-metadata-localization
     下载原片             换中文封面             翻中文字幕               写投稿文案
```

## 一键复制提示词

懒得研究安装步骤？把下面这段完整复制给你本地的 agent 就行：

```
我要做海外音乐视频（YouTube，日/韩/英）的中文本地化：下载原片、换中文封面、翻中文字幕、写 B 站投稿标题标签。

这套 skill 在 https://github.com/Hrina0-0/bilibili-video-localization-skills ，请帮我装上：

1. 下载 Releases 里的最新 bilibili-video-localization-skills-v*.zip（或 git clone 上面这个仓库）
2. 把里面 skills/ 下用得到的目录复制进你的技能目录（Claude Code 常见写法是 ~/.claude/skills/，其他客户端按各自的文档，以你实际用的客户端为准）
3. 检查每个 SKILL.md 的 frontmatter 能正常解析

装完告诉我装了哪几个 skill，然后问我这次要做哪一步：下载 / 封面 / 字幕 / 标题标签。
```

另外还有「已经装好了直接开工」和「只想下载」两个更短的版本，都写在 [PROMPT.md](PROMPT.md)（英文版 [PROMPT.en.md](PROMPT.en.md)）。

## 安装

### 方式一：下载打包好的 zip

Releases 页下载最新的 `bilibili-video-localization-skills-v*.zip`（版本号跟着 Release 走，取最新的那个），解压后把 `skills/` 下的目录放进你的 agent 技能目录。

### 方式二：直接 clone

```bash
git clone https://github.com/Hrina0-0/bilibili-video-localization-skills.git
```

然后复制你要用的 skill 目录：

```bash
# Linux / macOS
cp -r bilibili-video-localization-skills/skills/<skill-name> ~/.claude/skills/

# Windows PowerShell
Copy-Item -Recurse bilibili-video-localization-skills\skills\<skill-name> $env:USERPROFILE\.claude\skills\
```

### 常见客户端的技能目录

| 客户端 | 常见技能目录（以该客户端文档为准） |
| --- | --- |
| Claude Code | `~/.claude/skills/`（项目内 `.claude/skills/`） |
| Cursor | `~/.cursor/skills/` 或项目内 `.cursor/skills/` |
| OpenClaw / Dify / LangChain | 各自的技能 / 提示词导入目录 |

各家客户端的技能目录并不统一，上表是常见写法而不是保证，具体路径以你所用客户端的文档为准。目录名不同也无所谓：只要 agent 能读到 `SKILL.md`，就能用。

## 用法

装好之后直接跟 agent 说话就行，不用手动点选 skill。例如：

- 「帮我下载这几个 YouTube 视频，批次号 1206」
- 「把这张封面上的日文换成中文」
- 「这个 srt 帮我翻成中文字幕并打包」
- 「这个视频的 B 站标题和标签怎么写？」

agent 会根据 `SKILL.md` 里的 description 自动选对应 skill。

也可以完全不用 skill 机制 —— 直接把 `skills/<skill-name>/SKILL.md` 的内容粘进对话，它就是一份完整的执行说明。

## 目录结构

```
bilibili-video-localization-skills/
├── README.md
├── README.en.md
├── PROMPT.md              # 一键复制的提示词
├── PROMPT.en.md
├── LICENSE
└── skills/
    ├── cover-localization/
    │   ├── SKILL.md
    │   └── references/
    │       ├── terminology.md      # 术语对照、保留/替换判定、命名规则
    │       └── image-prompt.md     # 图像编辑指令四要素与样式词库
    ├── video-metadata-localization/
    │   ├── SKILL.md
    │   └── references/
    │       ├── terminology.md      # 标题风格、标签漏斗、术语本土化
    │       └── kpop-rating.md      # 舆情四类风险与搬运指数评级
    ├── subtitle-localization/
    │   ├── SKILL.md
    │   └── references/
    │       ├── terminology.md      # 乐理与制作术语规范表
    │       └── asr-corrections.md  # ASR 同音错字还原表
    └── youtube-download/
        ├── SKILL.md
        ├── scripts/
        │   └── dl.sh               # 批量下载脚本
        └── references/
            ├── audio-track.md      # 音轨选择、合并、码流校验
            ├── proxy.md            # 代理与出口 IP 被限流
            ├── submission.md       # B 站投稿信息规则
            └── troubleshooting.md  # 验收清单与排障表
```

`SKILL.md` 只写执行规约（要收集什么、按什么步骤做、输出什么格式、失败怎么办），术语表、模板、脚本这些长内容都拆到 `references/` 与 `scripts/`，按需加载。

## 依赖

只有 `youtube-download` 需要外部工具：`yt-dlp`（较新版本）、`ffmpeg` / `ffprobe`。其余三个 skill 纯靠 agent 的常规能力（读图、联网检索、文本处理）。

Windows 用户跑 `scripts/dl.sh` 需要 Git Bash 或 WSL，并先 `export PYTHONUTF8=1`。

## 许可

MIT，见 [LICENSE](LICENSE)。
