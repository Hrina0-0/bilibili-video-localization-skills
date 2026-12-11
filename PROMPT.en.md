# One-shot prompts

Copy any block below **in full** into your local agent (Claude Code, Cursor, OpenClaw, Dify, LangChain, …). It will install the skills itself and get to work.

## A. First time: install the skills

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

## B. Already installed: get to work

```
Use the skills in bilibili-video-localization-skills to handle this:

- YouTube link: <paste the link>
- Video file: <local path, optional>
- What I want: download the source / Chinese thumbnail / Chinese subtitles / Bilibili title and tags
  (pick any combination)

Follow the matching skill's steps, report back after each step, and finish with something usable:
the file paths plus a short explanation.
```

## C. Download only

```
Use the youtube-download skill to download this YouTube video as the highest-quality mp4 and put the
cover image next to it:

<paste the link>

I'll tell you the output directory. When it's done, report the file path, resolution and duration.
```

---

## Notes

- All three prompts are **self-contained**: the agent does not need an explanation of what the skills are.
- The repo URL and the zip filename in block A never need editing; the Releases page always has the
  newest `bilibili-video-localization-skills-v*.zip`.
- Block A gives you a working setup as long as your agent can search the web and read images. Only
  `youtube-download` needs extra tooling (`yt-dlp` and `ffmpeg`).
- You can skip installing entirely: paste the contents of `skills/<skill-name>/SKILL.md` into the
  conversation and it works as a standalone instruction sheet.
