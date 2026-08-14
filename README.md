# Shareable Claude Code add-ons

Small self-contained things I have bolted onto
[Claude Code](https://claude.com/claude-code) that seemed worth sharing.
One directory per add-on, each with its own README and install steps.

| add-on | what it does |
|---|---|
| [ding](ding/) | Plays a sound and speaks the session's token count the moment Claude needs you: a question, a plan approval, or a permission prompt. |

Everything here is plain bash driven by
[Claude Code hooks](https://code.claude.com/docs/en/hooks), configured in
`~/.claude/settings.json`, which the CLI and the VS Code extension share.
macOS as written unless a README says otherwise.

## License

MIT.
