---
name: ponytail-help
description: >
  Quick reference for ponytail levels and skills. One-shot display.
  Use for "ponytail help", "how do I use ponytail".
---

# Ponytail Help

Display this reference card when invoked. One-shot, do NOT change mode,
write flag files, or persist anything.

## Levels

| Level | What change |
|-------|-------------|
| **Lite** | Build what was asked, name the smaller option in one line. |
| **Full** | The smallest complete change, a check where the logic needs one, and a reply that names what was skipped and any risk. Default. |
| **Ultra** | Also questions the request and pushes back before building. |

## Skills

| Skill | What it does |
|-------|--------------|
| **ponytail** | Lazy mode itself: least new code, clear replies that name skipped work and risks. |
| **ponytail-review** | Quality review of a diff: bugs, security, load, missing tests, speed, what to cut. Each finding says what goes wrong and how to fix it. |
| **ponytail-audit** | The same quality review for the whole repo, ranked. |
| **ponytail-debt** | Harvest `shortcut:` comments into a tracked ledger. |
| **ponytail-gain** | Measured-impact scoreboard: less code, less cost, more speed. |
| **ponytail-help** | This card. |

## Deactivate

Say "stop ponytail" or "normal mode".

## More

Full docs + examples: https://github.com/DietrichGebert/ponytail
