# Rails Audit Skill

A Claude Code skill that performs a comprehensive audit of your Ruby on Rails application and generates a Markdown report (with optional PDF conversion).

## Safety

This skill **only reads** your code and **writes one file** (the markdown report). It runs `bundle audit` (read-only) but makes no changes to your project, dependencies, or configuration. PDF conversion is optional and uses the included `pdf-converter.sh`.

## Install

```bash
git clone https://github.com/jcuervo/rails-audit-claude-skill.git ~/.claude/skills/rails-audit
```

## Usage

```bash
/rails-audit              # generates rails-audit-report-YYYY-MM-DD.md
/rails-audit my-report    # generates my-report.md
```

## What It Checks

- **Coding Standards** — Ruby style, Rails conventions, naming, method/class length
- **Testing & Coverage** — test quality, coverage gaps, anti-patterns
- **Security** — OWASP Top 10, SQL injection, XSS, mass assignment, secrets exposure
- **Architecture** — service objects, query objects, design patterns, coupling
- **Performance** — N+1 queries, missing indexes, caching, background jobs

## Optional PDF Generation

Install one of: [Marp](https://github.com/marp-team/marp-cli) (recommended), Pandoc, mdpdf, or Grip + wkhtmltopdf. Without these, you still get the Markdown report.

## Customization

Edit these files in `~/.claude/skills/rails-audit/` to adjust audit criteria:

- `coding-standards-reference.md` — Ruby/Rails best practices and thresholds
- `security-checklist.md` — security vulnerability patterns
- `report-template.md` — report structure

## Issues

https://github.com/jcuervo/rails-audit-claude-skill/issues

## License

MIT
