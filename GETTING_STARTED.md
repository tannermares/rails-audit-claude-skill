# Getting Started with Rails Audit Skill

## Quick Start

The Rails Audit skill is now installed and ready to use! This guide will help you run your first audit.

## Installation Verification

Your skill is installed at:
```
~/.claude/skills/rails-audit/
```

Files included:
- `SKILL.md` - Main skill definition (390 lines)
- `coding-standards-reference.md` - Ruby/Rails best practices (382 lines)
- `security-checklist.md` - Security vulnerability checks (335 lines)
- `report-template.md` - Report structure template (445 lines)
- `pdf-converter.sh` - PDF generation script (executable)
- `README.md` - Comprehensive documentation (212 lines)

## Running Your First Audit

### Step 1: Navigate to Your Rails Project

```bash
cd /path/to/your/rails/project
```

### Step 2: Run the Audit

In Claude Code, simply type:

```
/rails-audit
```

Or with a custom filename:

```
/rails-audit my-project-audit
```

### Step 3: Review the Results

The skill will:
1. ✅ Scan your entire Rails project (respecting .gitignore)
2. ✅ Analyze coding standards
3. ✅ Check test coverage
4. ✅ Scan for security vulnerabilities
5. ✅ Review architecture
6. ✅ Generate a markdown report
7. ✅ Convert to PDF (if converter installed)

## Optional: Install PDF Converter

For the best experience, install Marp for beautiful presentation PDFs:

```bash
npm install -g @marp-team/marp-cli
```

Alternative options:
```bash
# Pandoc
brew install pandoc

# mdpdf
npm install -g mdpdf
```

## What to Expect

### Audit Duration
- Small projects (<10k LOC): 2-3 minutes
- Medium projects (10k-50k LOC): 5-10 minutes
- Large projects (>50k LOC): 10-20 minutes

### Report Output
You'll get two files:
1. **Markdown**: `rails-audit-report-YYYY-MM-DD.md`
2. **PDF**: `rails-audit-report-YYYY-MM-DD.pdf` (if converter available)

### Report Sections
1. Executive Summary with overall score
2. Detailed findings by category
3. Security vulnerabilities with severity
4. Performance bottlenecks
5. Prioritized recommendations
6. Action plan with timeline

## Example Usage Scenarios

### Scenario 1: Pre-Deployment Audit
```
# Before deploying to production
cd ~/projects/my-rails-app
/rails-audit pre-deployment-audit

# Review critical issues
# Fix security vulnerabilities
# Deploy with confidence
```

### Scenario 2: Code Review
```
# Review codebase for new team member onboarding
/rails-audit codebase-review

# Share PDF with team
# Discuss findings in standup
# Create tickets for issues
```

### Scenario 3: Technical Debt Assessment
```
# Quarterly technical debt review
/rails-audit q1-2024-tech-debt

# Track improvements over time
# Compare with previous quarter
# Plan refactoring sprints
```

### Scenario 4: Security Audit
```
# Regular security audit
/rails-audit security-audit

# Focus on critical and high severity issues
# Update vulnerable dependencies
# Fix authentication/authorization gaps
```

## Understanding the Score

The audit generates an overall score (0-100):

- **90-100**: Excellent - Production ready
- **80-89**: Good - Minor improvements needed
- **70-79**: Fair - Some issues to address
- **60-69**: Needs Attention - Multiple issues
- **<60**: Critical - Significant issues

## Priority Levels

Issues are categorized by severity:

🔴 **Critical** (Fix Immediately)
- Security vulnerabilities
- Data loss risks
- Authentication bypasses

🟠 **High** (Fix This Week)
- Authorization issues
- Missing validations
- Performance bottlenecks

🟡 **Medium** (Fix This Sprint)
- Code quality issues
- Missing tests
- Technical debt

🟢 **Low** (Nice to Have)
- Style inconsistencies
- Minor optimizations
- Documentation

## Customizing the Audit

### Modify Coding Standards

Edit: `~/.claude/skills/rails-audit/coding-standards-reference.md`

Add your team's specific standards or conventions.

### Update Security Checks

Edit: `~/.claude/skills/rails-audit/security-checklist.md`

Add industry-specific security requirements.

### Change Report Format

Edit: `~/.claude/skills/rails-audit/report-template.md`

Customize the slide structure and branding.

## Tips for Best Results

1. **Run in Clean State**: Commit or stash changes before audit
2. **Update Dependencies**: Run `bundle update` first
3. **Check .gitignore**: Ensure it excludes vendor/, node_modules/
4. **Review Regularly**: Run monthly or before major releases
5. **Track Progress**: Keep historical reports to track improvements
6. **Share with Team**: Use PDF for team discussions
7. **Act on Findings**: Create tickets for high-priority issues

## Troubleshooting

### "Command not found: /rails-audit"
- Restart Claude Code or VSCode
- Check skill is in: `~/.claude/skills/rails-audit/SKILL.md`

### Audit is slow
- Check .gitignore includes: vendor/, node_modules/, tmp/
- Large projects take longer - be patient

### PDF not generating
- Install a PDF converter (see above)
- Markdown report still available

### Permission errors
- Ensure Claude Code can read project files
- Check file permissions

## Next Steps

1. ✅ Run your first audit: `/rails-audit`
2. ✅ Review the generated report
3. ✅ Fix critical issues immediately
4. ✅ Create tickets for other issues
5. ✅ Schedule regular audits

## Support

- **Documentation**: See `README.md` in skill directory
- **Report Issues**: https://github.com/anthropics/claude-code/issues
- **Get Help**: Type `/help` in Claude Code

---

**Ready to audit your Rails app?** Just type `/rails-audit` and let Claude do the work!
