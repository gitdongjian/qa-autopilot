# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in QA Autopilot, **please do not open a public issue.**

Instead, report it privately:

1. Email the maintainer directly (see GitHub profile for contact info)
2. Or use [GitHub's private vulnerability reporting](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability) if enabled on this repository

## Scope

QA Autopilot is a testing skill that runs locally or in CI. Security concerns include:

- **Authentication credentials** — The skill handles auth tokens, passwords, and session state files. Never commit these to version control.
- **Test data leakage** — Generated reports may contain sensitive application data. Treat report output as confidential.
- **Dependency vulnerabilities** — agent-browser and Playwright are external dependencies. Keep them updated.

## Best Practices When Using This Skill

- Add `auth-state*.json` and `.env` to `.gitignore` (already included in our default `.gitignore`)
- Run tests against staging/dev environments, not production
- Review generated reports before sharing — they may contain screenshots of real data
- Use environment variables for credentials, never hardcode in test scripts

## Supported Versions

| Version | Supported |
|---------|-----------|
| 1.0.x   | Yes       |
