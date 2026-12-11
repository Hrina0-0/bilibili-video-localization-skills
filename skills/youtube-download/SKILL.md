---
name: youtube-download
description: |
  用 yt-dlp + ffmpeg 把 YouTube 视频批量下载成「每支一个文件夹、原标题命名、含最高画质 mp4 与 封面.jpg」的结构，并确保音轨是【原始配音轨】而不是自动配音：分轨下载、手工 ffmpeg 合并、码流 md5 校验通过才入库。
  Use this skill when the user asks 下载 YouTube 视频 / 批量下视频 / 下载并带封面 / 选哪条音轨 / 音轨校验失败怎么办 / 提示 Sign in to confirm you're not a bot.
  不要用它做字幕翻译（用 subtitle-localization）、封面重绘（用 cover-localization）或写投稿标题标签（用 video-metadata-localization）。
descriptions:
  zh-Hans: "YouTube 批量下载"
---

# YouTube 批量下载

目录结构、画质、音轨、校验，全部按固定规则走。

## Inputs to collect

| 输入 | 必需 | 缺失时怎么办 |
| --- | --- | --- |
| 视频 URL 或 BV 号列表 | 是 | 缺列表就问 |
| 批次目录名（例 `1118`、`1206`） | 是 | 用今天的日期做批次号，并告知用户 |
| 输出根目录 | 否 | 默认当前目录下的 `videos/` |
| 代理地址 | 否 | 直连可用就不配；见 references/proxy.md |

## 目录与命名规则

```
videos/<批次号>/<视频原标题>/  ├── <视频原标题>.mp4
                               └── 封面.jpg
```

- 每支视频一个文件夹，文件夹名 = 视频原标题（yt-dlp `%(title)s`）。
- 每支必须同时有 **mp4 + 封面.jpg**（封面固定名，用 `--convert-thumbnails jpg`）。
- 批次号按用途或日期命名。
- Windows 非法字符 `\ / : * ? " < > |` 全部替换成 `_`；连续空格压成一个，去首尾空格。标题里的 `/` yt-dlp 自己会转成 `⧸`，不用管。

## Procedure

1. **解析参数**：从完整 URL / youtu.be / shorts / embed / live 里提取 11 位 ID，纯 ID 直接用；自动去重。
2. **取标题**：失败重试 5 次；仍失败就跳过这支并报告（多半是出口 IP 被限流，见 references/proxy.md）。
3. **建目录**：标题 sanitize 后作为目录名。
4. **跳过已存在**：目录里已有 `.mp4` 就跳过，缺封面时单独补下封面。
5. **选音轨**：查 `-F`，挑标了 `original` 的那条，m4a 优先于 webm，排除 `DRC`。详见 references/audio-track.md。
6. **下到短路径临时目录** `work/_dl/<BV号>/`：视频 `-f "bv*" --format-sort res,tbr`，音频 `-f "<选中的音轨 id>"`；保留 `.part` 碎片以便断点续传。
7. **ffmpeg 手动合并**：`-map 0:v:0 -map 1:a:0 -c copy -movflags +faststart`。
8. **码流 md5 校验**：合并后与原始音轨的 md5 必须一致，通过才 `mv` 进正式目录；不通过就保留现场不移动。
9. **下载封面**：存为 `封面.jpg`。

`scripts/dl.sh` 把以上流程固化成脚本（Git Bash / WSL / macOS / Linux），参数见脚本头部注释。

## Output contract

每支视频完成后给用户：

1. **入库路径**
2. **验收结果**：分辨率、音轨 md5 是否一致、容器时长是否与 `yt-dlp --print %(duration)s` 相等、封面是否存在、有无 `.part` 残留
3. **投稿信息**：标题（中文，保留英文 / 日文关键词）、10 个标签、原始链接、频道 / 时长 / 画质、直译（供简介用）

投稿信息的详细规则见 references/submission.md；验收清单与排障表见 references/troubleshooting.md。

## Failure handling

- **取标题失败**：报告「多半是节点被限流，换节点重试」，不要反复重试同一节点。
- **音轨校验失败**：不要把文件移进正式目录，保留现场目录并报告两个 md5 值。
- **画质比预期低**：用 `yt-dlp -F` 确认源是否根本没有更高档，如实报告「源没有更高档」，不要说成下载失败。
- **时长和 YouTube 对不上**：先查是不是目录层级搞错（多套了一层批次目录），再谈文件损坏。
- **不要删除用户自己放进视频目录的文件**（`.srt` / `.jfif` 等）。
- **不要在本 skill 里顺手做字幕翻译**：字幕是 subtitle-localization 的事。

## Windows (win32) platform notes

- 需要 Git Bash 或 WSL 跑 `scripts/dl.sh`；`yt-dlp` 与 `ffmpeg` 都要在 PATH 里。
- **必须先 `export PYTHONUTF8=1`**，否则控制台打印日文 / 韩文标题会 `UnicodeEncodeError`。
- yt-dlp 建议加 `--remote-components ejs:github --js-runtimes node`；没有 deno 时会报 `n challenge solving failed: Some formats may be missing`，通常不影响最高画质档。
- 长路径容易触发 Windows 路径长度问题，所以先下到 `work/_dl/<BV号>/` 再移进正式目录。
- 在 PowerShell 里调用 bash 脚本：`bash scripts/dl.sh <批次目录> <url...>`；环境变量用 `$env:DL_ROOT = "..."` 设，或在脚本内改默认值。

## Examples

**输入**：`bash scripts/dl.sh 1206 https://www.youtube.com/watch?v=XXXXXXXXXXX`

**期望输出要点**：

- 生成 `videos/1206/<原标题>/<原标题>.mp4` 与 `videos/1206/<原标题>/封面.jpg`
- 日志里出现「音轨校验通过 (码流 <md5>) = 原始配音」
- 验收里容器时长与 `yt-dlp --print %(duration)s` 相等
