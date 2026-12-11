# 17 — Phone access with T3 Code

[T3 Code](https://github.com/pingdotgg/t3code) (MIT) runs a small server on
the P53 and lets a phone app start, watch and steer the agents installed
there: pi, OpenCode and Claude Code. Local models are slow, so this is for
handing off a task and checking in, and for watching benchmark runs.

It adds no data science features and no better model results. At the desk,
agent-shell in Emacs does the same job ([docs/15](15-emacs-agent-shell.md)).

Tested on 2026-12-08 with T3 Code 0.1.15, pi 1.7.0, OpenCode 1.19.6 and the
Android app, paired directly over Tailscale with no T3 account.

## Set up

Needs Tailscale on both the P53 and the phone, pi 0.84.3+ and Node 22.19+.

```bash
./install/opencode.sh     # optional: OpenCode on the host, pointed at Ollama
./install/t3code.sh       # t3 command, checksum verified; enables Pi and OpenCode
./install/t3-service.sh   # server as a systemd user service, on the Tailscale address only
t3 project add --title agentic-ds-workbench "$PWD"
t3 pair --ttl 15m --label phone
```

`t3 pair` prints a QR code and a pairing URL. In the phone app, tap **Add
environment** and scan the code or paste the URL. The token works once and
expires; whoever holds it can control the machine, so don't share it.

The phone app's Providers screen can't switch on Pi or OpenCode, which are
off by default. `install/t3code.sh` enables them in
`~/.t3/userdata/settings.json`. On the web or desktop app the same switch
is under **Settings → Providers → Add provider → Show more**.

## Which models to pick

| Provider | Pick | Avoid |
|---|---|---|
| Pi | the entries marked "via OLLAMA": Qwen3.6 (everyday), Qwen4 (hard tasks), Nemotron. "Pi default" is Qwen3.6. | `local-llamacpp` entries whose servers aren't running |
| OpenCode | the three marked "Ollama (local)" | entries labelled only "OpenCode": these are hosted cloud models |
| Claude | any | private data: Claude models run in Anthropic's cloud |

Set **Runtime** to **Supervised** so each command and edit asks for
approval on the phone. The default seen in testing was **Full access**.

## Watch benchmark runs

Open the project's terminal in the app and run:

```bash
bench/status.sh
```

It prints the active run and passed/done counts per run. Don't start a
thread on a local model while a benchmark is running; it skews the result.
The terminal doesn't.

## Sessions and Emacs

T3 Code's Pi provider uses pi's own session files, and so does agent-shell
through pi-acp: both read and write `~/.pi/agent/sessions/`. A conversation
started on the phone should be resumable in pi on the P53 and the reverse.
This is one saved session, not a live shared view, so use one front end at
a time on a conversation. Cross-front-end resume is not yet tested here.

Skills belong to pi, so marimo pair, skore, MLflow and OpenSpec work from
the phone too.

## Security and privacy

- The server binds to the Tailscale address only, not Wi-Fi or LAN. It
  uses plain HTTP; Tailscale encrypts the traffic between your devices.
- pi ignores a project's `AGENTS.md`, `.pi/settings.json`, skills and extensions
  in a folder it doesn't trust, and T3 runs delegated agents in worktrees under
  `~/.t3/worktrees/<repo>/`. `install/t3code.sh` adds that folder to
  `~/.pi/agent/trust.json`. Without it the thread starts with a notice ("Pi did
  not load project settings ... because the folder is not trusted") and the
  agent works without the project's rules. The notice is in the child thread's
  activity, not in the result it hands back, so read the start of a delegated
  thread before trusting its result.
- In a trusted folder pi also loads the pi-hooks permission extension. Its default
  level is read-only and a T3 thread cannot answer its prompts, so
  `scripts/t3-serve` starts the server with `PI_PERMISSION_LEVEL=high`. That
  allows edits, installs, scripts and git push, and still blocks `sudo`,
  `rm -rf`, `chmod 777`, `dd` and `mkfs`. To use another level, export
  `PI_PERMISSION_LEVEL` (`minimal`, `low`, `medium`, `high`) before the server
  starts, for the service with `systemctl --user edit t3-serve`.
- Telemetry is on by default. `scripts/t3-serve` turns it off.
- List paired devices with `t3 auth session list`; revoke one with
  `t3 auth session revoke <id>`.
- Phone notifications need a T3 account and its relay (T3 Connect), which
  this setup doesn't use.
- The server runs as the systemd user service `t3-serve`
  (`install/t3-service.sh`). It starts at boot and is restarted if it dies.
  Status: `systemctl --user status t3-serve`. Log:
  `journalctl --user -u t3-serve`. Restarting or stopping it ends the agent
  sessions it is running. Starting at boot without a login needs
  `sudo loginctl enable-linger $USER` once.
- For a one-off run without the service, `scripts/t3-serve` starts it in a
  tmux session named `t3`; stop that with `tmux kill-session -t t3`.
- Remove everything with `t3 uninstall`, then delete
  `~/.local/share/t3code` and `~/.local/bin/t3`.

## Alternatives considered

- **Orca** also has phone apps and lists pi, but it is built around many
  agents in parallel git worktrees, which one GPU can't use.
- **mosh or SSH into tmux** covers the basic case with no extra service.
- **Ghosthub** can manage T3 Code threads, but runs on macOS only.
