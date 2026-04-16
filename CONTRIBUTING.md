# Contributing to QA Autopilot

Thanks for your interest in contributing!

## How to Contribute

### Report Issues

- Use [GitHub Issues](../../issues) to report bugs or suggest features
- Include: steps to reproduce, expected vs actual behavior, environment info

### Improve the Skill

The core of this project is `SKILL.md` — the instruction set that guides AI agents through the QA pipeline.

**Good contributions:**
- New page type checklists (e.g., e-commerce checkout, map-based UI)
- Additional UI framework pitfalls (Vuetify, Chakra UI, etc.)
- New data verification strategies
- Better authentication patterns
- CI/CD examples for other platforms (GitLab CI, CircleCI, etc.)

**How to submit:**
1. Fork the repo
2. Edit `SKILL.md` or add examples to `examples/`
3. Open a PR with a clear description of what you added and why

### Add Example Reports

Real-world (sanitized) example reports help users understand what the skill produces.
- Add to `examples/` directory
- Remove all business-specific data, URLs, and credentials
- Keep the structure and issue types realistic

## Guidelines

- Keep `SKILL.md` in English for international accessibility
- Test your changes by running `/qa-autopilot` against a sample app
- Follow existing formatting conventions
- Keep examples concise — show the pattern, not the entire test suite

## Questions?

Open an issue — we're happy to help.
