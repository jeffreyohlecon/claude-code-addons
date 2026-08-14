# ding

Plays a sound and speaks the session's token count the moment Claude Code
needs you.

I run Claude Code in several background tabs and kept leaving sessions
blocked, waiting on a permission prompt I never saw. Two hooks fix it: a
sound the instant Claude needs me, and the session's token count spoken
out loud so I hear how long that session has got without switching to it.

It fires only when Claude stops and needs you: a permission prompt, a
question, or a plan approval. A session that runs for an hour without
ever asking stays silent, so this is not a general context monitor. It
tells you the size of the sessions you are already being interrupted by.

## The gotchas

**Use `PermissionRequest`, not `Notification`.** Both can fire on a
permission prompt, but `Notification`'s `permission_prompt` type only
fires after about six seconds of you not typing, and each keystroke
defers it. That timer assumes you are sitting there. If you have already
switched tabs it is exactly backwards. `PermissionRequest` fires the
instant the prompt appears.

**Filter out subagent records when counting tokens.** Subagents run their
own separate context and their transcript records can carry
`isSidechain: true`. Counting an 88k-token subagent as part of your
session badly overstates the number.

**A `PreToolUse` hook that exits with code 2 refuses the tool.** So a
hook whose only job is to make a noise must exit 0 on every path, or a
failed transcript read can block the very permission prompt it was
supposed to tell you about.

## Install

```bash
mkdir -p ~/.claude/hooks
curl -o ~/.claude/hooks/ding.sh \
  https://raw.githubusercontent.com/jeffreyohlecon/claude-code-addons/main/ding/ding.sh
chmod +x ~/.claude/hooks/ding.sh
```

Then merge [settings-snippet.json](settings-snippet.json) into the
`hooks` object of `~/.claude/settings.json`. If that file already has
hooks, add these entries alongside them rather than replacing the object.
The CLI and the VS Code extension share this file, so it applies to every
project at once.

Validate before you rely on it, since a malformed `settings.json`
silently disables everything in it:

```bash
jq -e . ~/.claude/settings.json
```

`AskUserQuestion` and `ExitPlanMode` are matchable tool names, so the
`PreToolUse` entry covers "Claude asked you a question" and "Claude wants
you to approve a plan". `async: true` keeps the second of audio from
delaying the prompt.

Requires `jq`. macOS as written: `afplay` and `say` are both stock. On
Linux swap in `paplay` and `espeak`.

## What it sounds like

| context | says |
|---|---|
| 45,000 | forty five K |
| 107,000 | one oh seven K |
| 112,000 | one twelve K |
| 640,000 | six forty K |
| 1,000,000 | one million |

House-number style on purpose: "one twelve K" has fewer syllables than
"one hundred twelve thousand", and you hear it a lot.

## Options

`DING_SILENT=1` keeps the sound and drops the speech.

For a sound when a turn merely finishes, add a `Stop` event calling
`ding.sh done`, which uses a different sound. I tried it and took it out:
it fires on short turns and on auto-compaction too, so it cries wolf.
