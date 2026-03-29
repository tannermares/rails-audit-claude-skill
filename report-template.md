---
marp: true
theme: default
paginate: true
---

# Rails Application Audit Report

Use this structure for the generated report. Each `---` is a slide break for Marp PDF conversion. Fill each section with actual findings. Omit sections with no findings.

## Sections (in order)

### 1. Title Slide
- Project name, audit date, Ruby version, Rails version, auditor (Claude Code)

### 2. Executive Summary
- Overall Health Score: X/100 (90-100 Excellent, 80-89 Good, 70-79 Fair, 60-69 Needs Attention, <60 Critical)
- Summary table: severity (Critical/High/Medium/Low) x count
- One-paragraph assessment

### 3. Audit Scope
- Project stats: total files, LOC, models, controllers, services, tests, migrations

### 4. Coding Standards
- Score X/100, issues table by category
- Top issues with file:line references and severity

### 5. Testing & Coverage
- Overall coverage percentage (target: 80%), coverage by component type
- Coverage gaps and areas needing tests

### 6. Security Assessment
- Severity x count table
- Issues with file:line, risk level, impact, and fix recommendation

### 7. Architecture Review
- Strengths and areas for improvement
- Design patterns table: service objects, query objects, form objects, decorators (Well Used/Missing/Overused)

### 8. Performance Analysis
- N+1 queries found with file:line and fix
- Missing indexes table (table, column, reason)
- Other bottlenecks

### 9. Dependency Analysis
- Gem vulnerabilities (gem, current version, latest, severity, CVE)

### 10. Positive Findings
- What's working well (list 3-5 strengths)

### 11. Prioritized Recommendations
- Immediate (fix this week): critical items
- Short-term (fix this sprint): high items
- Long-term (fix this quarter): medium items

### 12. Conclusion
- Overall assessment paragraph, 3 key takeaways, final score
- Deployment recommendation

### Appendix
- Methodology, tools used, standards applied, files analyzed, date, skill version
