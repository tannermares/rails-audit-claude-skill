---
marp: true
theme: default
paginate: true
backgroundColor: #fff
backgroundImage: url('https://marp.app/assets/hero-background.svg')
---

<!-- This is a template for the Rails Audit Report -->
<!-- Replace all [PLACEHOLDER] values with actual audit results -->

# Rails Application Audit Report

**Project**: [PROJECT_NAME]
**Audit Date**: [DATE]
**Ruby Version**: [RUBY_VERSION]
**Rails Version**: [RAILS_VERSION]
**Auditor**: Claude Code

---

# Executive Summary

## Overall Health Score: [SCORE]/100

| Priority | Count |
|----------|-------|
| 🔴 Critical | [N] |
| 🟠 High | [N] |
| 🟡 Medium | [N] |
| 🟢 Low | [N] |

**Status**: [GOOD/FAIR/NEEDS_ATTENTION/CRITICAL]

---

# Audit Scope

## Project Statistics

- **Total Files Analyzed**: [N]
- **Total Lines of Code**: [N]
- **Models**: [N]
- **Controllers**: [N]
- **Services**: [N]
- **Tests**: [N]
- **Migrations**: [N]

---

# Coding Standards Assessment

## Score: [X]/100

### Issues Found

| Category | Count | Severity |
|----------|-------|----------|
| [Category 1] | [N] | [Level] |
| [Category 2] | [N] | [Level] |
| [Category 3] | [N] | [Level] |

---

# Coding Standards - Top Issues

## 1. [Issue Title]
**File**: [filename.rb:line]
**Severity**: [Critical/High/Medium/Low]
**Description**: [Brief description]

## 2. [Issue Title]
**File**: [filename.rb:line]
**Severity**: [Critical/High/Medium/Low]
**Description**: [Brief description]

## 3. [Issue Title]
**File**: [filename.rb:line]
**Severity**: [Critical/High/Medium/Low]
**Description**: [Brief description]

---

# Testing & Coverage

## Overall Coverage: [X]%

| Component | Coverage | Status |
|-----------|----------|--------|
| Models | [X]% | [✓/✗] |
| Controllers | [X]% | [✓/✗] |
| Helpers | [X]% | [✓/✗] |
| Services | [X]% | [✓/✗] |

**Target**: 80% minimum coverage

---

# Testing - Coverage Gaps

## Areas Needing Tests

1. **[Component/File]**
   - Current: [X]% coverage
   - Missing: [Description of what's not tested]

2. **[Component/File]**
   - Current: [X]% coverage
   - Missing: [Description of what's not tested]

3. **[Component/File]**
   - Current: [X]% coverage
   - Missing: [Description of what's not tested]

---

# Security Assessment

## Vulnerabilities Found

```
🔴 Critical:  [N]
🟠 High:      [N]
🟡 Medium:    [N]
🟢 Low:       [N]
```

**Overall Security Score**: [X]/100

---

# Security - Critical Issues

## 🔴 [Vulnerability Type]
**File**: [filename.rb:line]
**Risk**: Critical
**Impact**: [Description of potential impact]
**Recommendation**: [How to fix]

## 🔴 [Vulnerability Type]
**File**: [filename.rb:line]
**Risk**: Critical
**Impact**: [Description of potential impact]
**Recommendation**: [How to fix]

---

# Security - High Priority Issues

## 🟠 [Vulnerability Type]
**File**: [filename.rb:line]
**Risk**: High
**Recommendation**: [How to fix]

## 🟠 [Vulnerability Type]
**File**: [filename.rb:line]
**Risk**: High
**Recommendation**: [How to fix]

## 🟠 [Vulnerability Type]
**File**: [filename.rb:line]
**Risk**: High
**Recommendation**: [How to fix]

---

# Architecture Review

## ✅ Strengths

- [Positive finding about architecture]
- [Positive finding about design patterns]
- [Positive finding about code organization]

## ⚠️ Areas for Improvement

- [Architectural issue or anti-pattern]
- [Design pattern not followed]
- [Code organization issue]

---

# Architecture - Design Patterns

| Pattern | Usage | Recommendation |
|---------|-------|----------------|
| Service Objects | [Well Used/Missing/Overused] | [Recommendation] |
| Query Objects | [Well Used/Missing/Overused] | [Recommendation] |
| Form Objects | [Well Used/Missing/Overused] | [Recommendation] |
| Decorators | [Well Used/Missing/Overused] | [Recommendation] |

---

# Performance Analysis

## Identified Bottlenecks

### 🐌 Database Queries
- **N+1 Queries Found**: [N] locations
- **Missing Indexes**: [N] tables
- **Slow Queries**: [N] identified

### 🐌 Other Performance Issues
- [Issue description]
- [Issue description]

---

# Performance - N+1 Queries

## [N] N+1 Query Issues Found

1. **[Controller#action]**
   - File: [filename.rb:line]
   - Fix: Add `.includes(:association)`

2. **[Controller#action]**
   - File: [filename.rb:line]
   - Fix: Add `.includes(:association)`

3. **[Controller#action]**
   - File: [filename.rb:line]
   - Fix: Add `.includes(:association)`

---

# Performance - Missing Indexes

## Database Indexes Needed

| Table | Column | Reason |
|-------|--------|--------|
| [table] | [column] | [Foreign key/Frequent query] |
| [table] | [column] | [Foreign key/Frequent query] |
| [table] | [column] | [Foreign key/Frequent query] |

**Estimated Performance Gain**: [X]% faster queries

---

# Dependency Analysis

## Gem Vulnerabilities

| Gem | Current | Latest | Severity | CVE |
|-----|---------|--------|----------|-----|
| [gem-name] | [version] | [version] | [High/Medium/Low] | [CVE-XXXX] |

**Action Required**: Update vulnerable dependencies

---

# Code Complexity Metrics

| Metric | Average | Max | Target |
|--------|---------|-----|--------|
| Method Length | [N] lines | [N] lines | <10 lines |
| Class Length | [N] lines | [N] lines | <100 lines |
| Cyclomatic Complexity | [N] | [N] | <10 |
| ABC Metric | [N] | [N] | <15 |

---

# Critical Issues Summary

## Must Fix Immediately (Critical)

1. **[Issue]** - [filename.rb:line]
   Impact: [Description]

2. **[Issue]** - [filename.rb:line]
   Impact: [Description]

3. **[Issue]** - [filename.rb:line]
   Impact: [Description]

---

# Recommendations - Immediate Actions

## Fix This Week

1. **[Action Item]**
   - Priority: Critical
   - Effort: [High/Medium/Low]
   - Impact: [High/Medium/Low]

2. **[Action Item]**
   - Priority: Critical
   - Effort: [High/Medium/Low]
   - Impact: [High/Medium/Low]

3. **[Action Item]**
   - Priority: Critical
   - Effort: [High/Medium/Low]
   - Impact: [High/Medium/Low]

---

# Recommendations - Short Term

## Fix This Sprint (2-4 weeks)

1. **[Action Item]**
   - Priority: High
   - Effort: [High/Medium/Low]
   - Files Affected: [N]

2. **[Action Item]**
   - Priority: High
   - Effort: [High/Medium/Low]
   - Files Affected: [N]

3. **[Action Item]**
   - Priority: High
   - Effort: [High/Medium/Low]
   - Files Affected: [N]

---

# Recommendations - Long Term

## Fix This Quarter

1. **[Action Item]**
   - Priority: Medium
   - Effort: [High/Medium/Low]
   - Strategic Value: [High/Medium/Low]

2. **[Action Item]**
   - Priority: Medium
   - Effort: [High/Medium/Low]
   - Strategic Value: [High/Medium/Low]

---

# Technical Debt Estimation

## Current Technical Debt

- **Estimated Time to Fix All Issues**: [N] hours
- **Critical Issues**: [N] hours
- **High Priority**: [N] hours
- **Medium Priority**: [N] hours
- **Low Priority**: [N] hours

---

# Positive Findings

## What's Working Well ✅

1. **[Positive aspect]**
   - [Details about what's good]

2. **[Positive aspect]**
   - [Details about what's good]

3. **[Positive aspect]**
   - [Details about what's good]

---

# Trends & Patterns

## Code Quality Trends

- [Trend observation]
- [Pattern observation]
- [Consistency observation]

## Areas of Concern

- [Concern area]
- [Concern area]
- [Concern area]

---

# Comparison to Rails Best Practices

| Practice | Status | Notes |
|----------|--------|-------|
| RESTful Routes | [✓/✗/Partial] | [Notes] |
| Service Objects | [✓/✗/Partial] | [Notes] |
| Background Jobs | [✓/✗/Partial] | [Notes] |
| Caching Strategy | [✓/✗/Partial] | [Notes] |
| API Versioning | [✓/✗/Partial] | [Notes] |

---

# Next Steps

## Recommended Action Plan

1. **Week 1**: Fix all critical security issues
2. **Week 2-3**: Address high-priority bugs and vulnerabilities
3. **Week 4-6**: Improve test coverage to >80%
4. **Month 2**: Refactor identified anti-patterns
5. **Month 3**: Optimize performance bottlenecks
6. **Ongoing**: Maintain code quality standards

---

# Conclusion

## Overall Assessment

[Summary paragraph about the overall state of the application]

## Key Takeaways

1. [Main takeaway]
2. [Main takeaway]
3. [Main takeaway]

## Final Score: [X]/100

**Recommendation**: [Proceed with deployment / Address critical issues first / Major refactoring needed]

---

# Appendix

## Audit Methodology

- Tools Used: [List of tools]
- Standards Applied: [List of standards]
- Files Analyzed: [N]
- Time Taken: [Duration]

## Contact

For questions about this audit:
- Generated by: Claude Code
- Date: [DATE]
- Skill Version: 1.0.0

---

# Thank You

Questions or need clarification on any findings?

**Next Audit Recommended**: [DATE + 3 months]
