# 19 — T3 Code or Orca for driving agents from the phone

The question: from an Android phone, run and steer Claude Code, OpenCode and pi sessions
that live on the P53, and have agents control three machines: the phone, the P53 and
the Pi home server. Which front end fits, T3 Code (in use since
[docs/17](17-phone-access-t3code.md)) or Orca?

Short answer: **stay on T3 Code.** It already works here over Tailscale with no
account, it runs on the Pi as a headless server, and it is the only one of the two
with a documented way for agents to drive a physical Android phone. Orca is the
better tool for many agents in parallel worktrees and for bots, which this setup
(one GPU, one owner) does not need. Details and caveats below.

Everything here was read on **2026-12-11**. Web sources are the projects' own docs
and GitHub repositories; nothing from Orca was installed or run. Both projects ship
several releases a day, so check versions before acting on a detail.

## What was compared

**T3 Code** is [pingdotgg/t3code](https://github.com/pingdotgg/t3code) (T3 Tools,
MIT). Installed here as `t3` 0.1.15, the latest stable release (2026-12-08).

**Orca** is [stablyai/orca](https://github.com/stablyai/orca) (Stably, MIT), "run a
fleet of bots with your own subscription", desktop 1.4.305 and Android 0.0.77 on
2026-12-11. It was chosen because it is the Orca docs/17 already names ("phone apps,
lists pi, parallel git worktrees") and the only product of that name that is a
remote front end for coding agents. Other Orcas are unrelated: `/usr/bin/orca` on
Ubuntu is the GNOME screen reader (which is why Orca's Linux command is `orca-ide`), and
the remaining GitHub hits are forks of the Stably README.

## What is here today

| Thing | State |
|---|---|
| T3 Code on the P53 | 0.1.15, run as the systemd user service `t3-serve` ([docs/17](17-phone-access-t3code.md)), bound to the Tailscale address only, plain HTTP, telemetry off |
| T3 Code on the home server | 0.1.15 as a user service, tailnet only; linked to the P53's server so a thread there can work on it |
| Who can reach them | devices on the owner's tailnet; nothing on localhost, the LAN or the internet |
| Paired devices | one phone, paired directly, no T3 account |
| Agents behind it | Claude Code, pi 1.7.0, OpenCode 1.19.6, with the Pi and OpenCode providers enabled |
| Result pages | `scripts/ds-share`: `tailscale serve` HTTPS for the notebook, MLflow and the gallery, tailnet only |
| tmux | used by `scripts/tmux-run` to keep the result-page services alive, not to hold agent sessions |

Working: pairing over Tailscale, threads on all three harnesses, results shown inline
in a thread, voice dictation on the phone. Not working or untested: push notifications
(need a T3 account), `localhost` pages on the phone, resuming one session across
T3 Code and Emacs.

The phone was not inspected for this comparison beyond confirming that it is paired.
If it runs an Android build without Google Play services, on-device dictation and push
notifications in both apps would be affected, since both lean on Google services.
Unverified.

## The two tools

| | T3 Code | Orca |
|---|---|---|
| What it is | a server ("environment") per machine that drives agents; every client shows the same threads | a desktop "agent IDE" built on git worktrees, plus a headless server, a CLI for agents, bots and schedules |
| Agent runs | on the machine with the server | on the desktop, a Remote Orca Server, an SSH host or a cloud VM you pay for |
| UI runs | desktop app, `app.t3.codes`, iOS and Android apps, or the server's own web page | desktop app (Electron-style AppImage/deb/rpm), iOS and Android apps |
| Headless Linux | yes: `t3 serve`, `t3 service install`; x64 and arm64 tarballs | yes: `orca-ide serve`; `orca-server-linux-{x64,arm64}.tar.gz` in releases. Install steps not found in the docs read |
| Version | 0.1.15 stable, nightlies several times a day | 1.4.305 desktop, Android 0.0.77 marked pre-release, mobile "beta" |
| Repo | 96k stars, 4.9k open issues and PRs | 175k stars, 12k open issues and PRs, created 2026-03 |
| Licence, cost | MIT (trademark separate). Free; T3 Connect free for 3 hosts, more with paid T3 Chat | MIT. "Free and open source"; relay needs an Orca sign-in; cloud VMs billed by your provider |
| Telemetry | on by default; off here via `T3CODE_TELEMETRY_ENABLED=false` | on by default; off with `DO_NOT_TRACK=1`, `ORCA_TELEMETRY_DISABLED=1` or a setting |

### Android and long sessions

| | T3 Code | Orca |
|---|---|---|
| App | Google Play `com.t3tools.t3code`, beta APKs on GitHub; React Native | Google Play `dev.orca.app`, or APK from GitHub |
| PWA or browser | yes, `app.t3.codes` or the server page, but needs HTTPS (T3 Connect or Tailscale HTTPS) | no web client found |
| Termux | not needed by either; `t3 thread …` only works on the server machine | not needed |
| Direct over Tailscale, no account | yes, in use here. Routes are ordered; Android follows the saved order | documented (address `host:6768`), but open issues report the official Android APK failing over Tailscale and ask for LAN/Tailscale before relay ([#55301](https://github.com/stablyai/orca/issues/55301), [#46935](https://github.com/stablyai/orca/issues/46935)). Direct sessions drop when the desktop app closes |
| Reconnect | server keeps the thread running; a paired phone stays signed in for 30 days of disuse | messages queue on the phone and send on reconnect; drafts survive an app restart |
| Push notifications | finish, fail, needs approval; **only through T3 Connect** (account), with Google Play services | "pinged when an agent needs you"; delivery path not stated, relay sign-in is the preferred pairing |
| Voice | on-device by default (Android 12+ with Google speech services), or transcribed on the host; lands in the draft, not sent until you send | on-device on Android; can insert straight into a live terminal without Return |
| Plots, tables | HTML renders inline in the thread; host browser tabs streamed to the phone; "Open on this device" for `localhost` pages | built-in browser with phone viewport; file previews, video and audio |
| Files, diffs | diffs, commit, push, PR from the app; terminal | file search, edit, upload, delete; stage, commit, PR comments, merge conflicts; raw terminal with a key row |
| Approvals | per-thread permission mode; approval cards on the phone | a "Needs you" list of tool approvals per agent |

### Which agents, and how

| | T3 Code | Orca |
|---|---|---|
| Claude Code | yes; drives the installed CLI with its login, skills and plugins | yes |
| OpenCode | yes | yes |
| pi | yes (0.84.3+); uses pi's own session files, skills and extensions | yes, listed with oh-my-pi |
| Codex and others | Codex, Grok Build, Antigravity, Kiro, Muse Code, fx, any ACP agent | about 40 named; "if it runs in a terminal, it runs in Orca" |
| Local models | through pi or OpenCode pointed at Ollama, as now | same, through the agent's own config |
| Wraps or reimplements | wraps: a provider adapter per agent, with its own chat UI. No raw TUI, but a separate terminal | wraps: the real CLI in a terminal, or a Chat UI over it, switchable |
| Emacs side | pi sessions are shared files, so agent-shell could resume them (untested) | a raw CLI session in Orca is an ordinary CLI session |

### More than one machine

| | T3 Code | Orca |
|---|---|---|
| Two machines in one phone app | yes: pair each server; the app lists environments | yes: the app shows agents "across all connected hosts" |
| Server on the home server | arm64 tarball exists; runs as a user service with linger on | arm64 server tarball exists |
| Without a server on the second machine | desktop-managed SSH (needs the T3 desktop app, not the phone); or agents on the P53 just use `ssh` | SSH worktrees from the desktop app; Orca installs its own helper on the host |
| Agents across machines | linked environments: an agent on the P53 can delegate to, or move a thread to, the other machine, capped by the link's access level | coordinator and worker agents; remote servers and SSH hosts |
| Fit with the tailnet | binds to the Tailscale address; `--tailscale-serve` for HTTPS | recommends Tailscale for Remote Orca Servers; relay by default for phones |

A server on a second machine means another always-on service with shell access there.
The cheaper first step is no server at all: an agent on the P53 reaching the other
machine with `ssh` over Tailscale.

### Agents controlling the three machines

**The laptop and the home server.** In both tools this is the agent's own shell plus whatever MCP
servers it has; neither adds a sandbox. T3 Code can add MCP servers to every agent
from one settings list and keeps keys in its secret store. For the desktop itself:
T3 Code gives agents a headless browser on the host but documents no general desktop
control. Orca has "Computer Use" for desktop apps, but its docs say that on GNOME
screenshots fail and on Wayland accessibility actions are refused, and the P53 is
GNOME on Wayland. So neither can drive the P53's desktop today; shell and browser
only. The home server is headless, so shell is all there is.

**The phone.** This is the hard part and mostly independent of the front end.

| Route | What it is | T3 Code | Orca | Realistic here? |
|---|---|---|---|---|
| adb from the P53 | USB or wireless debugging; taps, text, screenshots, app launch | documented: "physical Android devices" in the Devices panel, `device_*` tools and `agent-device`, stream visible from the phone app. Needs SDK Platform-Tools; live video needs HTTPS | docs cover an iOS Simulator bridge and an Android emulator beside the agent; physical phones not mentioned | yes, the most direct. Needs the owner to authorize debugging; wireless adb over Tailscale would be needed away from the desk |
| adb MCP servers | third-party servers wrapping adb or an accessibility helper app ([droidrun-mcp](https://pypi.org/project/droidrun-mcp/), DroidMind, mobile-mcp) | any agent can load one | same | possible, all small community projects; not evaluated |
| On-device MCP app | an Android app using the accessibility service as an MCP server ([android-remote-control-mcp](https://github.com/danielealbano/android-remote-control-mcp)) | via MCP | via MCP | possible; gives an app full control of the phone. Not evaluated |
| Termux | ssh into the phone, run commands, Termux:API for SMS, clipboard, sensors | via `ssh` from an agent | same | narrow: shell things only, not other apps' screens. Needs sshd in Termux |
| Tasker and similar | on-device automation triggered over the network | via HTTP or adb intents | same | not evaluated |

A caution on the adb route: an agent that taps the screen of the phone you are using
to supervise it can dismiss its own approval card or act in any app that is logged in,
including banking and mail. A spare device, or a second Android user profile, is the
sane target.

### Security

| | T3 Code | Orca |
|---|---|---|
| Auth | one-time pairing token, then a per-device session; scopes can be narrowed (`t3 pair --scope …`); list and revoke with `t3 auth session` | pairing code, then a device token; revoke on each desktop. Docs: pairing is "not a read-only or per-repository sandbox" |
| What a paired phone can do | by default every scope: terminal, filesystem write, settings, access management | read files, send terminal input, control agents |
| Exposed today | one plain-HTTP port on the Tailscale address | nothing (not installed) |
| Third party in the path | none now. T3 Connect would add an account and a relay for signalling | relay by default (`*.onorca.dev`), which sees pairing and connection metadata |
| Approvals when remote | Supervised, Auto-accept edits, Auto, Full access, per thread. **Default is Full access.** pi has no Auto. Not an OS sandbox | the agent's own prompts, surfaced under "Needs you"; no separate permission layer found in the docs read |
| Unattended risk | an agent in Full access has the owner's shell on its machine, whatever SSH keys that shell can use, and adb to a phone if authorized | same, plus bots triggered from Slack, Linear or GitHub if enabled |

For either tool: keep threads Supervised where you can, keep other projects' credentials
out of reach of phone-started agents, and do not leave adb authorized with a Full access
thread running.

## Fit with pi_sandbox

| Existing piece | T3 Code | Orca |
|---|---|---|
| `scripts/t3-serve`, `install/t3code.sh`, docs/17 and 18 | already built on it | would need an install script, a serve script and both docs rewritten |
| One GPU, one local thread at a time | one thread per harness is the normal use | built around parallel worktrees, which queue on one GPU (docs/17) |
| "Store Markdown, show HTML", `ds/gallery` | HTML renders inline; `ds-share` pages open in its browser tab | browser and file preview would do the same job |
| tmux services, `ds-status` | `ds-status` reports the services | would need a new entry |
| Emacs agent-shell | shares pi session files | raw CLI sessions are also shareable in principle |
| Voice-led loop, OpenSpec skills | works; skills belong to the agents | would work; skills belong to the agents |
| tmux, SSH, mosh | T3 Code replaces "ssh into tmux" for the phone; tmux stays as the process keeper | same; Orca's server keeps sessions alive itself |

## Recommendation

Keep T3 Code as the phone front end. The facts that decide it:

1. **It works here without an account or a relay.** The phone is paired directly
   over Tailscale and the server is bound to the tailnet only. Orca's phone app prefers
   its relay and sign-in, and direct Tailscale from the official Android build has
   open bug reports.
2. **It has a documented route to a physical Android phone** (adb, `device_*` tools),
   and a documented way to link two machines with capped access. Orca documents
   emulators and an iOS Simulator, and its desktop control does not work on GNOME
   Wayland.
3. **Orca's strengths are not this setup's needs.** Parallel worktrees, coordinator
   and worker agents and chat-triggered bots assume spare compute and a team's
   workflow. Its real advantages for a phone are the raw terminal and file manager.

The main trade-off: staying account-free on T3 Code means **no push notifications**,
so a long run has to be checked on, not waited for. Signing in to T3 Connect fixes
that at the cost of an account and a relay that sees connection metadata. Orca has the
same shape of trade-off with its own relay.

Suggested order, each step the owner's decision:

1. Authorize USB debugging once and try T3 Code's Devices panel on a spare phone or a
   second user profile, in a Supervised thread.
2. Decide on T3 Connect for notifications, or get them another way.
3. Consider Supervised as the default permission mode for new threads in T3 Code
   settings; it is Full access unless set per thread.

## Start at boot

See [docs/17](17-phone-access-t3code.md): `install/t3-service.sh` writes a systemd user
unit that runs `scripts/t3-serve --foreground`. `t3 service install` is not used, because
it binds to localhost by default and does not go through `scripts/t3-serve`, so the
telemetry switch and the agent settings would differ.

## Not verified

- A reboot of the P53 with the service unit.
- Orca in practice. Nothing was installed. The headless server's install and flags,
  how push notifications are delivered, whether an account is needed for the desktop
  app, and how approvals behave on the phone come from docs that were partly silent.
- T3 Code's Devices panel with a real phone, and whether notifications work without
  Google Play services.
- The community Android MCP servers: listed, not tested, maintenance unknown.
- The star and issue counts and version numbers, which were copied from the projects'
  pages on the date above.

## Sources

Read 2026-12-11.

- T3 Code: [repository](https://github.com/pingdotgg/t3code),
  [remote access](https://github.com/pingdotgg/t3code/blob/main/docs/user/remote-access.md),
  [mobile notifications](https://github.com/pingdotgg/t3code/blob/main/docs/user/mobile-notifications.md),
  [voice input](https://github.com/pingdotgg/t3code/blob/main/docs/user/voice-input.md),
  [permission modes](https://github.com/pingdotgg/t3code/blob/main/docs/user/permission-modes.md),
  [devices](https://github.com/pingdotgg/t3code/blob/main/docs/user/devices.md),
  [outside agents](https://github.com/pingdotgg/t3code/blob/main/docs/user/outside-agents.md),
  [MCP servers and skills](https://github.com/pingdotgg/t3code/blob/main/docs/user/tools.md),
  [Pi provider](https://github.com/pingdotgg/t3code/blob/main/docs/user/providers-pi.md),
  [Claude provider](https://github.com/pingdotgg/t3code/blob/main/docs/user/providers-claude.md),
  [HTML renders](https://github.com/pingdotgg/t3code/blob/main/docs/user/html-renders.md),
  [background service](https://github.com/pingdotgg/t3code/blob/main/docs/user/background-service.md),
  [install](https://github.com/pingdotgg/t3code/blob/main/docs/user/install.md),
  [FAQ](https://github.com/pingdotgg/t3code/blob/main/docs/user/faq.md),
  [releases](https://github.com/pingdotgg/t3code/releases); plus `t3 --help`.
- Orca: [repository and README](https://github.com/stablyai/orca),
  [mobile](https://orca.dev/docs/mobile),
  [ways to run](https://orca.dev/docs/ways-to-run),
  [install](https://orca.dev/docs/install),
  [CLI overview](https://orca.dev/docs/cli/overview),
  [computer use](https://orca.dev/docs/cli/computer-use),
  [telemetry](https://orca.dev/docs/telemetry),
  [releases](https://github.com/stablyai/orca/releases),
  issues [#55301](https://github.com/stablyai/orca/issues/55301),
  [#46935](https://github.com/stablyai/orca/issues/46935),
  [#46469](https://github.com/stablyai/orca/issues/46469).
- Android control: [droidrun-mcp](https://pypi.org/project/droidrun-mcp/),
  [android-remote-control-mcp](https://github.com/danielealbano/android-remote-control-mcp).
  Found by search, not evaluated.
