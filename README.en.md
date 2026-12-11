# Video Localization Skills for Bilibili

Four agent skills that turn Japanese / Korean / English music-production, arrangement, Vocaloid and K-pop breakdown videos into Chinese content — from downloading the source to writing the submission copy.

Each skill is a standard Agent Skill directory (`SKILL.md` + `references/`). Drop it into any client that supports skills (Claude Code, Cursor, OpenClaw, Dify, LangChain, …) and it gets triggered automatically, or just paste `SKILL.md` into a conversation and treat it as a complete operating manual.

## The four skills

| skill | what it does | when it fires |
| --- | --- | --- |
| [`youtube-download`](skills/youtube-download/) | Batch-download YouTube videos into a fixed layout: highest-quality mp4 plus cover image | "download these YouTube videos", "grab them with the thumbnail" |
| [`cover-localization`](skills/cover-localization/) | Replace Japanese/Korean/English text on a thumbnail with Simplified Chinese, leaving every other visual element untouched | "localize this thumbnail", "translate the text on the cover" |
| [`subtitle-localization`](skills/subtitle-localization/) | Proofread ASR subtitles into Chinese, fix homophone errors, then package them as a zip | "translate this srt to Chinese", "package the subtitles" |
| [`video-metadata-localization`](skills/video-metadata-localization/) | Produce a Bilibili submission kit: titles, tags, chapter timeline, category — plus a risk check for K-pop videos | "how should I post this on Bilibili", "write me a title and tags", "is this video safe to reupload" |

Recommended end-to-end flow:

```
youtube-download  →  cover-localization  →  subtitle-localization  →  video-metadata-localization
    download source      Chinese cover        Chinese subtitles         write the copy
```

## One-shot prompt

Don't want to work out the install yourself? Copy this block into your local agent:

```
I want to localize overseas music videos (YouTube, Japanese/Korean/English) into Chinese:
download the source, localize the thumbnail, translate the subtitles, and write the Bilibili
title and tags.

The skills live at https://github.com/Hrina0-0/bilibili-video-localization-skills — please install them:

1. Download the latest bilibili-video-localization-skills-v*.zip from Releases (or git clone the repo above)
2. Copy the skill directories you need out of skills/ into your skills directory
   (Claude Code commonly uses ~/.claude/skills/; for other clients follow their own docs — use the one you actually have)
3. Check that each SKILL.md frontmatter parses

Tell me which skills you installed, then ask me which step I want: download / thumbnail / subtitles / metadata.
```

Two shorter variants ("already installed, get to work" and "download only") are in [PROMPT.md](PROMPT.md) (English: [PROMPT.en.md](PROMPT.en.md)).

## Install

### Option 1: download the packaged zip

Grab the latest `bilibili-video-localization-skills-v*.zip` from the Releases page (the version number follows the release — take the newest one), unzip it, and copy the directories under `skills/` into your client's skills folder.

### Option 2: clone

```bash
git clone https://github.com/Hrina0-0/bilibili-video-localization-skills.git
```

Then copy the skills you want:

```bash
# Linux / macOS
cp -r bilibili-video-localization-skills/skills/<skill-name> ~/.claude/skills/

# Windows PowerShell
Copy-Item -Recurse bilibili-video-localization-skills\skills\<skill-name> $env:USERPROFILE\.claude\skills\
```

### Common skills directories

| client | common skills directory (check your client's docs) |
| --- | --- |
| Claude Code | `~/.claude/skills/` (project-local `.claude/skills/`) |
| Cursor | `~/.cursor/skills/` or project-local `.cursor/skills/` |
| OpenClaw / Dify / LangChain | whatever their skill / prompt import directory is |

Clients do not agree on one standard path — the table above lists common conventions, not guarantees. Check the docs of the client you actually use. The exact path does not matter much: as long as the agent can read `SKILL.md`, it works.

## Usage

Once installed, just talk to your agent — no manual skill picking needed:

- "Download these YouTube videos, batch folder 1206"
- "Replace the Japanese text on this thumbnail with Chinese"
- "Translate this srt into Chinese subtitles and package it"
- "What title and tags should I use for this one on Bilibili?"

The agent picks the right skill from the `description` in each `SKILL.md`.

You can also skip the skill mechanism entirely: paste the contents of `skills/<skill-name>/SKILL.md` into the conversation and it works as a standalone instruction sheet.

## Layout

```
bilibili-video-localization-skills/
├── README.md
├── README.en.md
├── PROMPT.md              # copy-paste prompts
├── PROMPT.en.md
├── LICENSE
└── skills/
    ├── cover-localization/
    │   ├── SKILL.md
    │   └── references/
    │       ├── terminology.md      # term table, keep/replace rules, naming
    │       └── image-prompt.md     # image-edit prompt elements and style words
    ├── video-metadata-localization/
    │   ├── SKILL.md
    │   └── references/
    │       ├── terminology.md      # title styles, tag funnel, localization
    │       └── kpop-rating.md      # four risk categories and reupload rating
    ├── subtitle-localization/
    │   ├── SKILL.md
    │   └── references/
    │       ├── terminology.md      # music theory and production terms
    │       └── asr-corrections.md  # ASR homophone correction table
    └── youtube-download/
        ├── SKILL.md
        ├── scripts/
        │   └── dl.sh               # batch download script
        └── references/
            ├── audio-track.md      # audio track choice, muxing, stream-md5 check
            ├── proxy.md            # proxy and blocked egress IP
            ├── submission.md       # Bilibili submission copy rules
            └── troubleshooting.md  # acceptance checklist and error table
```

`SKILL.md` holds only the execution contract (what to collect, what steps to run, what the output looks like, what to do on failure). Long tables, templates and scripts live in `references/` and `scripts/` so they load only when needed.

## Requirements

Only `youtube-download` needs external tools: `yt-dlp` (a recent version) and `ffmpeg` / `ffprobe`. The other three rely on the agent's normal abilities (image reading, web search, text processing).

On Windows, `scripts/dl.sh` needs Git Bash or WSL, and `export PYTHONUTF8=1` beforehand.

## License

MIT — see [LICENSE](LICENSE).
