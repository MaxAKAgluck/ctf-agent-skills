# ctf-agent-skills

![ctf-agent-skills banner](assets/repo_img.png)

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

## Install (recommended)

Proper installation puts each skill's metadata into your agent's system
prompt, so the agent picks the right skill automatically from your prompt —
no clone-and-read boilerplate, and better mode adherence than the no-install
fallback below.

```powershell
# Windows (PowerShell)
git clone https://github.com/MaxAKAgluck/ctf-agent-skills.git
.\ctf-agent-skills\scripts\install.ps1          # global, auto-detects configured agents
.\ctf-agent-skills\scripts\install.ps1 -Project . # project-scoped: .agents\skills + .claude\skills here
```

```bash
# Linux / macOS / WSL
git clone https://github.com/MaxAKAgluck/ctf-agent-skills.git
./ctf-agent-skills/scripts/install.sh           # global, auto-detects configured agents
./ctf-agent-skills/scripts/install.sh --project . # project-scoped
```

Flags: `-All`/`--all` installs for every supported agent regardless of what's
configured; `-Force`/`--force` overwrites existing copies; `-Project`/`--project`
installs into a CTF working folder so any agent launched from that folder
discovers the skills project-scoped; `-Uninstall`/`--uninstall` removes the
skills again (combine with `-All`/`-Project` to match how they were installed —
empty skill folders are pruned).

Where skills land and how agents pick them up:

| Agent | Global | Project | Invocation |
| --- | --- | --- | --- |
| opencode | `~/.config/opencode/skills/` | `.opencode/skills/`, `.agents/skills/`, `.claude/skills/` | automatic from your prompt |
| Claude Code | `~/.claude/skills/` | `.claude/skills/` | automatic, or `/ctf-auto-mode` |
| Codex | `~/.agents/skills/` | `.agents/skills/` (scanned from CWD up to repo root) | automatic, or `$ctf-auto-mode` |
| other Agent Skills clients | `~/.agents/skills/` | `.agents/skills/` | per client |

Restart your agent after installing.

opencode alternative — point at a clone instead of copying (skills stay
git-updatable), via [`skills.paths`](https://opencode.ai/docs/skills/):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "skills": { "paths": ["C:/path/to/ctf-agent-skills/skills"] }
}
```

## Usage

With the skills installed, prompts get short — the agent sees the skill
metadata at startup and loads the right one from your mode line. A good
prompt states target, mode, and context; reinforcing the mode in the last
line still helps (a prompt that reads like a direct order can push the model
into solving even in friendly mode):

```
CTF target: http://10.10.11.42, friendly mode — coach me, don't solve it for me.
CTF: 10.10.10.5 (THM room "Pickle Rick"), auto mode — bring me the flag.
auto mode, budget 30 minutes: http://ctf.example.com:8080 — user flag only.
friendly mode: ./crypto/challenge.py — local file challenge, no network target.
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

## No-install fallback

Without installing, one prompt makes the agent clone the repo and read the
skills directly. Works with any file-access agent, but metadata is not in the
system prompt, so mode adherence is weaker than a proper install — prefer
installing:

```
Clone https://github.com/MaxAKAgluck/ctf-agent-skills into ./ctf-agent-skills,
then before doing anything else read and strictly follow
./ctf-agent-skills/skills/ctf-ground-rules/SKILL.md and
./ctf-agent-skills/skills/ctf-auto-mode/SKILL.md.
CTF target: 10.10.11.42, auto mode — bring me the flag.
```

If the model charges ahead in friendly mode, a one-line "friendly mode —
hints only" reminder snaps it back.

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
