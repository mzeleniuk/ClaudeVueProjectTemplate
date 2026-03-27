# Claude Code Vue Project Setup Guide (revision 2026.4.1)

Most Claude Code users treat the `.claude` folder like a black box. They know it exists, they have seen it appear in the project root, but they have never opened it or learned what each file actually does.

The `.claude` folder is the control center for how Claude behaves in your project. It is where you define instructions, custom commands, reusable skills, specialist agents, permission rules, and session-level behavior. Once you understand what belongs where, you can shape Claude into a reliable teammate instead of a generic assistant.

This repository is a practical guide to the full anatomy of that setup and how to configure it properly.

![Anatomy of the .claude folder](resources/Anatomy%20of%20the%20.claude_%20folder.jpg)

## What This Guide Covers

- `CLAUDE.md` and `CLAUDE.local.md`
- `.claude/settings.json` and `.claude/settings.local.json`
- Custom slash commands in `.claude/commands/`
- Modular rules and instruction files
- Reusable skills in `.claude/skills/`
- Specialist agents in `.claude/agents/`
- Global vs project-specific Claude configuration
- What should be committed and what should stay personal

## The Big Picture

Claude configuration usually lives in two places:

1. Project-level files inside your repository
2. Global files inside your home `~/.claude/` directory

The project-level files define how Claude should behave for one codebase. The global files define your personal defaults across every project.

```text
your-project/
├── CLAUDE.md                  # Team instructions, committed
├── CLAUDE.local.md            # Personal overrides, usually gitignored
└── .claude/
    ├── settings.json          # Project permissions and config
    ├── settings.local.json    # Personal permission overrides
    ├── commands/              # Custom slash commands
    ├── rules/                 # Modular instruction files
    ├── skills/                # Reusable workflows
    └── agents/                # Specialist subagents

~/.claude/
├── CLAUDE.md                  # Global instructions
├── settings.json              # Global defaults
├── commands/                  # Personal commands for all projects
├── skills/                    # Personal skills for all projects
├── agents/                    # Personal agents for all projects
└── projects/                  # Project memory and session state
```

## Core Files Explained

### `CLAUDE.md`

This is the main instruction file for the repository. Use it for team-wide guidance that should apply every time Claude works in the project.

Good examples:

- coding conventions
- architectural rules
- testing expectations
- naming standards
- review requirements

Think of `CLAUDE.md` as the project contract for how Claude should operate.

### `CLAUDE.local.md`

This is for personal overrides that only matter to one developer on one machine. It is useful for preferences that should not affect the rest of the team.

Good examples:

- local experimentation notes
- personal reminders
- machine-specific workflows

This file should usually be ignored by Git.

### `.claude/settings.json`

This file controls project-level settings and permissions. It is where you define what Claude is allowed to do automatically and which actions should require confirmation.

Typical uses:

- allowing safe read operations
- configuring approval behavior
- setting tool permissions for the repo
- controlling how much autonomy Claude has

This file should usually be committed so the team shares the same baseline behavior.

### `.claude/settings.local.json`

This is the personal counterpart to `settings.json`. Use it for machine-specific or developer-specific permission overrides.

Typical uses:

- granting yourself additional local permissions
- relaxing prompts for your own workflow
- keeping sensitive or temporary permission changes out of version control

This file should usually be gitignored.

## Commands, Rules, Skills, and Agents

### `.claude/commands/`

This folder contains custom slash commands. Each markdown file becomes a command that Claude can run by name.

Examples:

- `.claude/commands/review.md` -> `/project:review`
- `.claude/commands/fix-issue.md` -> `/project:fix-issue`
- `.claude/commands/deploy.md` -> `/project:deploy`

Use commands when you want repeatable prompts for common workflows such as code review, bug fixing, release prep, or documentation updates.

### `.claude/rules/`

Rules are modular instruction files that break large guidance into focused, reusable pieces. They help keep `CLAUDE.md` clean and easier to maintain.

Examples:

- `code-style.md`
- `testing.md`
- `api-conventions.md`

Use rules when your project has multiple domains of guidance that are easier to manage separately than in one long file.

### `.claude/skills/`

Skills are reusable workflows that Claude can invoke when relevant. A skill usually lives in its own folder and contains a `SKILL.md` file describing when and how it should be used.

Examples:

- `.claude/skills/security-review/SKILL.md`
- `.claude/skills/deploy/SKILL.md`

Use skills for repeatable multi-step expertise, such as:

- security reviews
- deployment checklists
- framework-specific refactors
- release workflows

### `.claude/agents/`

Agents define specialist subagent personas for targeted work.

Examples:

- `code-reviewer.md`
- `security-auditor.md`

Use agents when you want Claude to delegate a task to a narrower expert with a well-defined role.

## Global vs Project Configuration

Use project files when the behavior should be shared by the whole team.

Use global files in `~/.claude/` when the behavior is personal and should follow you across repositories.

A simple rule of thumb:

- commit team behavior
- ignore personal behavior

## Recommended Setup Flow

1. Create `CLAUDE.md` with the rules Claude should always follow in the repository.
2. Add `.claude/settings.json` to define the team's default permission model.
3. Add `.claude/commands/` for recurring workflows you want available as slash commands.
4. Add `.claude/rules/` if your instructions are growing too large for one file.
5. Add `.claude/skills/` for reusable expert workflows.
6. Add `.claude/agents/` for specialist delegation patterns.
7. Keep personal overrides in `CLAUDE.local.md` and `.claude/settings.local.json`.

## What To Commit

Usually commit:

- `CLAUDE.md`
- `.claude/settings.json`
- `.claude/commands/`
- `.claude/rules/`
- `.claude/skills/`
- `.claude/agents/`

Usually do not commit:

- `CLAUDE.local.md`
- `.claude/settings.local.json`

This separation keeps the repository opinionated without forcing every personal preference into version control.

## Why This Matters

When properly configured, Claude Code becomes more predictable, more aligned with your engineering standards, and more useful across repetitive workflows. Instead of re-explaining your expectations every session, you encode them once in the right place.

That is the real value of understanding the `.claude` folder: better defaults, better teamwork, and better outcomes.
