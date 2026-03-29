---
name: rails-audit
description: Comprehensive Ruby on Rails application audit covering coding standards, testing, security, architecture, and generates results as a PDF deck
user-invocable: true
argument-hint: [output-filename]
allowed-tools: Bash,Read,Glob,Grep,Write
---

# Rails Application Audit

Perform a comprehensive audit of a Ruby on Rails application covering:

1. Coding Standards & Best Practices
2. Testing & Code Coverage
3. Security Vulnerabilities
4. Code Architecture & Design Patterns
5. Performance Considerations

## Phase 1: Project Discovery

Detect the following from `Gemfile`, config files, and project structure:
- Rails and Ruby versions
- Project type (API-only, full-stack, etc.)
- Database configuration
- Authentication mechanism (Devise, custom, etc.)
- Authorization (Pundit, CanCanCan, custom)
- Test framework (RSpec, Minitest)
- Background job library (Sidekiq, Resque, DelayedJob)
- Read `.gitignore` to build exclusion list

Gather metrics: model/controller/service/test file counts, LOC.

## Phase 2: Coding Standards Audit
> Sources: `coding-standards-reference.md` (contains per-section URLs)

Reference: `coding-standards-reference.md`

#### Ruby Style
- Method length (flag >10 lines), class length (flag >100 lines)
- Naming: snake_case methods/variables, CamelCase classes, SCREAMING_SNAKE_CASE constants
- String literals: single quotes unless interpolation needed
- Modern hash syntax (`key: value` not `:key => value`)

#### Rails Patterns
- Fat controllers: business logic should be in models or service objects
- Missing strong parameters
- Missing validations on models
- Callbacks doing too much (flag >5 callbacks per model)
- Direct database queries in views
- Missing database indexes on foreign keys
- Controllers with too many actions

## Phase 3: Testing Audit
> Sources: [Rails Testing Guide](https://guides.rubyonrails.org/testing.html) | [RSpec Style Guide](https://rspec.rubystyle.guide)

- Detect framework (RSpec/Minitest), look for SimpleCov config
- Calculate test coverage if reports exist
- Check for model tests (validations, associations, scopes, methods)
- Check for controller/request tests
- Check for integration/system tests
- Flag test anti-patterns: brittle tests, missing edge cases, no negative tests
- Check for FactoryBot/fixtures usage

## Phase 4: Security Audit
> Sources: `security-checklist.md` (contains per-section URLs) | [Rails Security Guide](https://guides.rubyonrails.org/security.html) | [OWASP Top 10](https://owasp.org/Top10/)

Reference: `security-checklist.md`

#### Injection
- `\.where\(["'].*#\{` — SQL injection via string interpolation
- `execute\(`, `connection.execute` — raw SQL

#### XSS
- `raw`, `.html_safe`, `<%==` in ERB views

#### Authentication & Authorization
- Devise config: password length, lockout, session timeout
- Missing authorization checks on controller actions
- `skip_before_action :verify_authenticity_token` — CSRF bypass

#### Secrets & Configuration
- Hardcoded passwords, API keys, secrets, tokens
- `.env` files not in `.gitignore`
- `config/secrets.yml` (should use credentials)
- `force_ssl`, `log_level`, `consider_all_requests_local` in production config

#### Mass Assignment
- `User.create(params[:user])` without strong parameters

#### Deserialization
- `Marshal.load`, `YAML.load` (should be `YAML.safe_load`)

#### Dependencies
- Run `bundle audit check` if bundler-audit available
- Check for outdated gems with known vulnerabilities

## Phase 5: Architecture Audit
> Sources: [Thoughtbot Guides](https://github.com/thoughtbot/guides) | [Ruby Style Guide](https://rubystyle.guide)

- Directory structure: proper use of `app/services/`, `app/queries/`, `app/forms/`
- Design patterns: service objects, query objects, form objects, presenters
- God objects (classes >200 lines or >20 methods)
- Tight coupling and circular dependencies
- Database design: normalization, missing indexes, missing foreign key constraints
- API design (if applicable): RESTful endpoints, versioning, serialization

## Phase 6: Performance Audit
> Sources: [Bullet](https://github.com/flyerhzm/bullet) | [Active Record Query Interface](https://guides.rubyonrails.org/active_record_querying.html)

- N+1 queries: `.all` followed by association access without `.includes`
- Missing database indexes (especially on foreign keys and frequently queried columns)
- Caching usage: fragment caching, Russian doll caching
- Background jobs for long-running tasks
- Memory usage concerns: large object instantiation

## Phase 7: Generate Report

1. Write findings to markdown using the template in `report-template.md`
2. Score 0-100 based on findings
3. Save as `rails-audit-report-[date].md` (or custom filename from argument)
4. Attempt PDF conversion using `pdf-converter.sh`
5. Present summary with file location

## Command Usage

When invoked via `/rails-audit [filename]`:
- If filename provided: use as output filename
- If no filename: use default `rails-audit-report-YYYY-MM-DD.md`

## Execution

1. Announce audit start
2. Discover project structure and build exclusion list from `.gitignore`
3. Run each audit phase
4. Generate markdown report
5. Convert to PDF if converter available
6. Present summary

Respect `.gitignore`. Provide specific file:line references. Include positive findings alongside issues. Make the report actionable with clear next steps.
