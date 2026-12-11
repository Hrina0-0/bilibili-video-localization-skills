#!/usr/bin/env bash
# dl.sh — 批量下载 YouTube 视频到统一目录结构
#
# 用法:
#   bash scripts/dl.sh <批次目录> <url或BV号...>
#
# 环境变量（都可省略）:
#   DL_ROOT     视频根目录，默认当前目录下的 videos/
#   DL_PROXY    HTTP 代理，例如 http://127.0.0.1:7890；留空则直连
#   DL_SORT     画质排序，默认 res,tbr
#
# 目录结构:
#   <DL_ROOT>/<批次目录>/<视频原标题>/<视频原标题>.mp4
#   <DL_ROOT>/<批次目录>/<视频原标题>/封面.jpg
#
# 需要: yt-dlp（较新版本）、ffmpeg / ffprobe、bash、awk、sed
# Windows 用户请用 Git Bash 或 WSL 运行，并先 export PYTHONUTF8=1

export PYTHONUTF8=1

DL_ROOT="${DL_ROOT:-$PWD/videos}"
DL_SORT="${DL_SORT:-res,tbr}"
PROXY="${DL_PROXY:-}"

ROOT="${1:?用法: dl.sh <批次目录> <url...>}"; shift
mkdir -p "$DL_ROOT"
cd "$DL_ROOT" || exit 1

# yt-dlp 公共参数：缺 deno 时会提示 n challenge solving failed，
# 通常不影响最高画质档获取，但要知道有这个限制。
YTDLP_COMMON=(--remote-components ejs:github --js-runtimes node --retries 20 --fragment-retries 20)
if [ -n "$PROXY" ]; then
  YTDLP_COMMON+=(--proxy "$PROXY")
fi

# 选【原始配音轨】：m4a > webm/opus，同编码取最高码率，排除 DRC
pick_audio() {
  yt-dlp "${YTDLP_COMMON[@]}" -F --no-warnings "https://www.youtube.com/watch?v=$1" 2>/dev/null \
    | awk '/audio only/ && /original/ && !/DRC/ { id=$1; ext=$2;
        if (id ~ /^[0-9]+(-[0-9]+)?$/) {
          t=0; for (i=1;i<=NF;i++) if ($i ~ /^[0-9]+(\.[0-9]+)?k$/) { t=$i+0; break }
          pri=2; if (ext=="m4a") pri=0; else if (ext=="webm") pri=1;
          print pri "\t" t "\t" id } }' \
    | sort -k1,1n -k2,2rn | head -1 | cut -f3
}

sanitize() { echo "$1" | sed -e 's/[\/\\:*?"<>|]/_/g' -e 's/[[:space:]]\+/ /g' -e 's/^ *//' -e 's/ *$//'; }

get_title() {
  local v="$1" t=""
  for i in 1 2 3 4 5; do
    t=$(yt-dlp "${YTDLP_COMMON[@]}" --print "%(title)s" --skip-download \
          "https://www.youtube.com/watch?v=$v" 2>/dev/null | head -1)
    [ -n "$t" ] && { echo "$t"; return 0; }
    sleep 3
  done
  echo ""
}

IDS=""
for u in "$@"; do
  if echo "$u" | grep -qE '^[A-Za-z0-9_-]{11}$'; then id="$u"; else
    id=$(echo "$u" | grep -oE '(v=|youtu\.be/|shorts/|/embed/|/live/)[A-Za-z0-9_-]{11}' | grep -oE '[A-Za-z0-9_-]{11}$')
  fi
  [ -z "$id" ] && { echo "跳过(无法解析ID): $u"; continue; }
  case " $IDS " in *" $id "*) echo "跳过重复: $id"; continue;; esac
  IDS="$IDS $id"
done

for v in $IDS; do
  TITLE=$(get_title "$v")
  if [ -z "$TITLE" ]; then
    echo "!! 取标题失败 $v（多半是出口 IP 被限流，换节点重试）"; continue
  fi
  NAME=$(sanitize "$TITLE")
  DIR="$ROOT/$NAME"
  mkdir -p "$DIR"
  if ls "$DIR"/*.mp4 >/dev/null 2>&1; then
    echo "--- $v 已存在,跳过: $NAME"
    [ -f "$DIR/封面.jpg" ] || yt-dlp "${YTDLP_COMMON[@]}" \
      --write-thumbnail --skip-download --convert-thumbnails jpg --no-warnings \
      -o "$DIR/封面.%(ext)s" "https://www.youtube.com/watch?v=$v" 2>&1 | grep -E "ERROR"
    continue
  fi
  echo "=== $v -> $DIR  ($(date +%T)) ==="

  AID=$(pick_audio "$v")
  if [ -n "$AID" ]; then echo "--- 原始配音音轨: $AID"; ASEL="$AID"; else
    echo "--- 单音轨，默认选择"; ASEL="ba[ext=m4a]"; fi

  # 短路径临时目录：避免长标题 + 长路径触发 Windows 路径长度问题
  TMP="$DL_ROOT/_dl/$v"; mkdir -p "$TMP"
  ls "$TMP"/*.part "$TMP"/*.ytdl >/dev/null 2>&1 || rm -f "$TMP"/*.mp4 "$TMP"/*.webm "$TMP"/*.mkv "$TMP"/audio.*

  # 1) 视频：最高分辨率 + 最高码率（不带音频）
  yt-dlp "${YTDLP_COMMON[@]}" \
    -f "bv*" --format-sort "$DL_SORT" --newline \
    --progress-template "dl:%(progress._percent_str)s" --no-warnings \
    -o "$TMP/%(title)s.%(ext)s" "https://www.youtube.com/watch?v=$v" 2>&1 | grep -E "^dl:|ERROR"

  # 2) 音频：原始配音轨（单独下，避免合并时混入自动配音）
  yt-dlp "${YTDLP_COMMON[@]}" \
    -f "$ASEL" --no-warnings \
    -o "$TMP/audio.%(ext)s" "https://www.youtube.com/watch?v=$v" 2>&1 | grep -E "ERROR"

  V=$(ls "$TMP"/*.mp4 "$TMP"/*.webm "$TMP"/*.mkv 2>/dev/null | grep -v audio | head -1)
  A=$(ls "$TMP"/audio.* 2>/dev/null | head -1)
  if [ -z "$V" ] || [ -z "$A" ]; then
    echo "!! 下载失败(缺视频或音频): $v"; rm -rf "$TMP"; continue
  fi
  BASE=$(basename "$V"); BASE="${BASE%.*}"

  # 3) ffmpeg 手动合并（输出名不能与输入视频同名）
  ffmpeg -v error -y -i "$V" -i "$A" -map 0:v:0 -map 1:a:0 -c copy -movflags +faststart \
    "$TMP/merged.mp4" 2>&1 | grep -iE "error" | head -3

  # 4) 校验：码流 md5 必须一致（不要用解码 PCM 比，opus preskip 会误报）
  H1=$(ffmpeg -v error -i "$TMP/merged.mp4" -map 0:a:0 -c copy -f md5 - 2>/dev/null | cut -d' ' -f1)
  H2=$(ffmpeg -v error -i "$A" -map 0:a:0 -c copy -f md5 - 2>/dev/null | cut -d' ' -f1)
  if [ -n "$H1" ] && [ "$H1" = "$H2" ]; then
    echo "--- 音轨校验通过 (码流 $H1) = 原始配音"
    mv -f "$TMP/merged.mp4" "$DIR/$BASE.mp4" && echo "移动完成 -> $DIR"
  else
    echo "!! 音轨校验失败 成片=$H1 原始轨=$H2"; echo "!! 保留现场: $TMP"
  fi
  rm -rf "$TMP"

  # 5) 封面
  yt-dlp "${YTDLP_COMMON[@]}" \
    --write-thumbnail --skip-download --convert-thumbnails jpg --no-warnings \
    -o "$DIR/封面.%(ext)s" "https://www.youtube.com/watch?v=$v" 2>&1 | grep -E "ERROR|Downloading thumbnail|already"

  echo "=== $v done ($(date +%T)) ==="
done
echo "=== ALL DONE $(date +%T) ==="
