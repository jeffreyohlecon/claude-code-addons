# ding

Plays a sound and speaks the session's token count whenever Claude Code
is waiting on you.

I run Claude Code in several background tabs and kept leaving sessions
stalled, waiting on a permission prompt I never saw. Two problems, really:
sessions sat blocked without me noticing, and separately I would let a
session's context get long without realizing. So it dings when it wants
me, and says the token count while it is at it.

Two sounds, because the two cases have different urgency:

| sound | when | you |
|---|---|---|
| Glass | Claude is blocked: a permission prompt, a question, or a plan approval | have to answer before anything continues |
| Submarine | the turn finished and nothing is still running | can look whenever |

Both speak the session's token count after the sound.

The finished-turn sound deliberately stays silent in the two cases where
a turn ending is not a handback to you: when `background_tasks` is
non-empty, meaning work is still in flight and the session will wake
itself when it lands, and when `stop_hook_active` is true, meaning Claude
is already carrying on by itself. Without those checks the finished-turn
sound cries wolf and you learn to ignore it.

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

The count is the last main-loop request: fresh input, both cache legs,
and the reply. The docs note the transcript may not yet hold the final
message when `Stop` fires, so the finished-turn count can lag by one
turn. It will be a little stale, never wrong.

## Options

`DING_SILENT=1` keeps the sound and drops the speech.

For sound only on permission and questions, and never on a finished turn,
leave the `Stop` entry out of the snippet.
