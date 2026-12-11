# 音轨选择、合并与校验

## 为什么必须挑 original

YouTube 会给同一视频挂多条音轨：

```
233-1  mp4   [ja] 日本語 - original (original)     ← 想要这个
140-1  m4a   [ja] Japanese original (default), medium, m4a_dash
251-1  webm  [ja] Japanese original (default), medium, webm_dash
139-0  m4a   [en-US] English (US), low, m4a_dash   ← 自动配音，不要
```

**坑 1**：按 `--format-sort res,tbr` 排序时，**码率更高的英译轨会赢**（例：英译 opus 150k > 原声 AAC 129k）→ 必须显式挑标了 `original` 的那条。

**坑 2**：即使显式写 `-f "bv*+140-3"`，**yt-dlp 合并时仍会写入 HLS 视频流自带的音轨**（实测成片 = 英译轨）。→ 所以不能让 yt-dlp 负责合并，必须自己合并。

## 选轨优先级

```
m4a/AAC  >  webm/opus  >  其它
```

同编码内取码率最高的；排除 `DRC` 变体（动态范围压缩的降级音轨）。

## 查可用音轨

```bash
yt-dlp -F --no-warnings "https://www.youtube.com/watch?v=<BV号>"
```

输出里 `audio only` 且带 `original` 的行就是候选，格式 id 在第一列。

## 合并

```bash
# 视频、音频分开下载后手动合并
ffmpeg -v error -y -i 视频.mp4 -i audio.m4a \
  -map 0:v:0 -map 1:a:0 -c copy -movflags +faststart merged.mp4
```

- `-map 0:v:0 -map 1:a:0` 明确只取**视频轨**和**指定音轨**。
- **输出名不能与输入视频同名**（同名 → `Error opening output file: Invalid argument`），用 `merged.mp4`。

## 校验：码流 md5，不要解码 PCM

```bash
# 逐字节精确，不受解码器 / preskip 影响
ffmpeg -v error -i merged.mp4 -map 0:a:0 -c copy -f md5 -
ffmpeg -v error -i audio.m4a -map 0:a:0 -c copy -f md5 -
```

> 早先用 `ffmpeg -f s16le | md5sum` 比解码 PCM，opus 封装进 mp4 后有 preskip 差异 → **误报校验失败**。现在统一用 `-c copy -f md5`。

**校验不通过就不许把文件移进正式目录**，保留现场供排查。

## 画质

| 项 | 规则 |
| --- | --- |
| 分辨率 / 码率 | 最高分辨率 + 最高码率 → `--format-sort res,tbr` |
| 视频流 | `bv*`（不限编码，VP9 / AV1 / H264 都可） |
| 音频流 | 优先 m4a/AAC，其次 opus/webm |
| 重试 | `--retries 20 --fragment-retries 20` |

**源头上限要认**：某频道可能只有 506 kbps 的 1080p，或者最高只有 720p —— 这是 YouTube 没提供更高档，**不是脚本选错**，如实报告即可。
