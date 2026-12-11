# 一键提示词

把下面任意一段**完整复制**给你本地的 agent（Claude Code、Cursor、OpenClaw、Dify、LangChain 等），它就会自己把这套 skill 装上并开始干活。

## A. 第一次用：先装 skill

```
我要做海外音乐视频（YouTube，日/韩/英）的中文本地化：下载原片、换中文封面、翻中文字幕、写 B 站投稿标题标签。

这套 skill 在 https://github.com/Hrina0-0/bilibili-video-localization-skills ，请帮我装上：

1. 下载 Releases 里的最新 bilibili-video-localization-skills-v*.zip（或 git clone 上面这个仓库）
2. 把里面 skills/ 下用得到的目录复制进你的技能目录（Claude Code 常见写法是 ~/.claude/skills/，其他客户端按各自的文档，以你实际用的客户端为准）
3. 检查每个 SKILL.md 的 frontmatter 能正常解析

装完告诉我装了哪几个 skill，然后问我这次要做哪一步：下载 / 封面 / 字幕 / 标题标签。
```

## B. 已经装好了：直接开工

```
用 bilibili-video-localization-skills 里的 skill 处理这个：

- YouTube 链接：<把链接贴这里>
- 视频文件：<本地路径，可选>
- 我要做的：下载原片 / 中文封面 / 中文字幕 / B 站标题标签（可多选）

按对应 skill 的步骤做，每一步做完告诉我结果，最后给我能直接用的产出（文件路径 + 说明）。
```

## C. 只想下载

```
用 youtube-download skill 下载这支 YouTube 视频，保存成最高画质的 mp4 并把封面一起放旁边：

<把链接贴这里>

下载目录我自己指定，下载完把文件路径、分辨率、时长报给我。
```

---

## 一点说明

- 三段提示词都是**自足**的：agent 拿到后不需要额外解释「这套 skill 是什么」。
- A 段里的仓库地址和 zip 文件名不用改；Releases 页上永远有最新的 `bilibili-video-localization-skills-v*.zip`。
- 如果你的 agent 已经有联网检索和读图能力，A 段装完就能直接用；只有 `youtube-download` 需要额外装 `yt-dlp` 和 `ffmpeg`。
- 不想装 skill 也行：把 `skills/<skill-name>/SKILL.md` 的内容直接粘进对话，它就是一份完整的执行说明。
