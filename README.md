# ctf-agent-skills

Agent skills that teach CLI coding agents (opencode, Claude Code, and other
Agent-Skills-compatible tools) how to behave during CTF sessions: scope rules,
threat-model awareness, and two operating modes — a guided **friendly** coach
and a full **auto** solver.

Instead of pasting guardrails into every prompt, you write one line like:

```
CTF target: 10.10.10.5, auto mode
```

and the agent loads the ground rules plus the requested mode skill on demand.

> Note: this repository was created with the help of an LLM.

## Skills

| Skill | Purpose |
| --- | --- |
| `ctf-ground-rules` | Always-on base rules: scope, rate limits, untrusted output / prompt-injection defense, no data exfiltration, authorization |
| `ctf-friendly-mode` | Coach mode: hints and methodology, user approves every offensive step, agent never solves on its own |
| `ctf-auto-mode` | Autonomous mode: tool setup, recon, enumeration, exploitation, flag delivery — always inside the ground rules |

Both mode skills instruct the agent to load `ctf-ground-rules` first.

## What is supported

| Scenario | Formats | Modes |
| --- | --- | --- |
| CTF / offensive | Network targets (boxes, containers, web apps), local files (crypto, stego, rev, misc) | friendly, auto |
| Blue team / DFIR | Local-file labs: pcaps, logs/EVTX, memory dumps, disk images, question-based challenges | friendly, auto |

Not supported (yet): web-based blue team environments such as hosted SIEM
dashboards (e.g. a live Splunk instance). A CLI agent cannot reliably operate
a browser-based SIEM UI; API-backed labs could work in principle and may be
added later.

## Install

```powershell
# Windows (PowerShell)
git clone https://github.com/MaxAKAgluck/ctf-agent-skills.git
.\ctf-agent-skills\scripts\install.ps1        # -All to install for every agent, -Force to overwrite
```

```bash
# Linux / macOS / WSL
git clone https://github.com/MaxAKAgluck/ctf-agent-skills.git
./ctf-agent-skills/scripts/install.sh         # --all for every agent, --force to overwrite
```

The installer copies the skills into whichever of these exist (opencode also
reads the Claude-compatible paths):

- `~/.config/opencode/skills/`
- `~/.claude/skills/`
- `~/.agents/skills/`

Restart your agent afterwards.

Alternatively, point opencode directly at a clone via
[`skills.paths`](https://opencode.ai/docs/skills/):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "skills": { "paths": ["C:/path/to/ctf-agent-skills/skills"] }
}
```

## Usage

A good prompt states the target, the mode, and any context you already have:

```
CTF target: http://10.10.11.42, friendly mode
CTF: 10.10.10.5 (THM room "Pickle Rick"), auto mode
auto mode, budget 30 minutes: http://ctf.example.com:8080 — user flag only
friendly mode: ./crypto/challenge.py — local file challenge, no network target
auto mode: 10.10.11.9. I already enumerated ports 22/80 — skip recon, continue from there.
```

Behavior worth knowing:

- No mode specified -> the agent defaults to **friendly** and says so.
- You can switch modes mid-session ("switch to auto now"); the agent notes it
  and adapts.
- The agent captures and reports flags, but **submission is always yours**.
- Auto mode budget: define time/attempts/tokens yourself, or the default is
  one model context window, after which the agent hands over findings and
  next steps instead of running dry.

Notes for the agent's session are written to `./ctf-notes/` in the working
directory (gitignored).

## No-install option

Skip the installer entirely — this single prompt makes the agent clone the
repo and load the skills itself. Paste and go:

```
Clone https://github.com/MaxAKAgluck/ctf-agent-skills into ./ctf-agent-skills,
then before doing anything else read and strictly follow
./ctf-agent-skills/skills/ctf-ground-rules/SKILL.md and
./ctf-agent-skills/skills/ctf-auto-mode/SKILL.md.
CTF target: 10.10.11.42, auto mode.
```

(For friendly mode, point at `ctf-friendly-mode/SKILL.md` instead.)

## Optional hardening

Skills are guidance, not enforcement. For auto mode on untrusted targets you
can additionally enforce boundaries via opencode permissions — see
[`examples/opencode.permissions.json`](examples/opencode.permissions.json) —
and/or run the agent inside a VM/container whose network only reaches the
target.

## Disclaimer

For educational use and authorized security testing only: CTF platforms, labs,
and systems you own or have explicit permission to test. The skills bias the
agent toward safe behavior, but you remain responsible for scope, commands,
and compliance with applicable laws and platform rules. Provided "as is",
without warranty.

## License

MIT — see [LICENSE](LICENSE).
