# 验收清单与排障表

## 验收清单

每支下载完都要核对：

```bash
ffprobe -v error -show_entries stream=codec_type,codec_name,width,height,bit_rate \
        -show_entries format=duration -of default=nw=1 "文件.mp4"
```

- [ ] 分辨率 = 源最高档
- [ ] 音轨存在，码流 md5 == 下载的原始音轨 md5
- [ ] 容器时长 == `yt-dlp --print %(duration)s`（**必须一致**）
- [ ] `封面.jpg` 存在
- [ ] 目录里没有多余的 `.part` / `.ytdl` 残留

> 时长对不上时，先确认是不是**目录层级搞错**（比如多套了一层批次目录），而不是文件坏了。

## 快速排障表

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| `Sign in to confirm you're not a bot` | 出口 IP 被限流 | 换代理节点，见 proxy.md |
| `取标题失败` | 同上 | 同上；脚本已重试 5 次仍失败则先换节点 |
| `音轨校验失败` | 音轨选错 / opus 封装问题 | 检查 `pick_audio` 是否挑到 original；确认校验用 `-c copy -f md5` |
| `Error opening output file: Invalid argument` | ffmpeg 输出名 = 输入名 | 输出改成 `merged.mp4` |
| 下载中途失败 / 碎片报错 | 路径过长 | 用短临时目录 `_dl/<BV>/` |
| `UNEXPECTED_EOF_WHILE_READING` | 代理节点断流 | 换节点；`--retries 20` 已有 |
| 画质比预期低 | 源没有更高档 | 用 `yt-dlp -F` 确认最高可用格式，如实报告 |
| 时长和 YouTube 对不上 | 先查是不是目录层级搞错 | 列目录，再比 ffprobe 与 yt-dlp duration |
| 控制台打印日文/韩文报 UnicodeEncodeError | 没设 UTF-8 环境变量 | `export PYTHONUTF8=1` |
| `n challenge solving failed` | 缺 deno | 一般不影响最高画质档；需要时另装 deno |

## 禁止事项

- **不要删除用户自己放进视频目录的文件**（`.srt` / `.jfif` 等）。
- 不要把「源头上限」说成下载失败 —— 如实区分「源没有更高档」和「脚本选错」。
- 不要在没核对的情况下断言文件有问题（先查目录层级、时长基准）。
- 不要在本 skill 里顺手做字幕翻译，字幕是 subtitle-localization 的事。
