---
name: rails-audit
description: Comprehensive Ruby on Rails application audit covering coding standards, testing, security, architecture, and generates results as a PDF deck
user-invocable: true
argument-hint: output-filename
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
- Method length (flag >10 lines per RuboCop, >5 per Sandi Metz), class length (flag >100 lines)
- Cyclomatic complexity (flag >7), ABC size (flag >17), perceived complexity (flag >8)
- Naming: snake_case methods/variables, CamelCase classes, SCREAMING_SNAKE_CASE constants
- Predicate methods end with `?`, dangerous methods end with `!`
- String literals: single quotes unless interpolation; `# frozen_string_literal: true` magic comment
- Modern hash syntax (`key: value` not `:key => value`)
- Guard clauses over nested conditionals
- `%w[]`/`%i[]` for literal arrays, `&:method` for simple blocks

#### Rails Patterns
- Fat controllers: business logic should be in models or service objects
- Missing strong parameters (grep for `params.permit!`, `params[:x]` without `.permit`)
- Missing validations on models; uniqueness validations without DB unique index
- Model declaration order (associations → validations → callbacks → scopes → methods)
- Callbacks doing too much (flag >5 callbacks per model)
- Direct database queries in views
- Missing database indexes on foreign keys; missing foreign key constraints
- Controllers with too many actions (>7) or too many instance variables (>2)
- `Time.current`/`Date.current` over `Time.now`/`Date.today`

## Phase 3: Testing Audit
> Sources: [Rails Testing Guide](https://guides.rubyonrails.org/testing.html) | [RSpec Style Guide](https://rspec.rubystyle.guide) | [Better Specs](https://www.betterspecs.org)

- Detect framework (RSpec/Minitest), look for SimpleCov config
- Calculate test coverage if reports exist (target: 80%)
- Check for model tests (validations, associations, scopes, methods)
- Check for controller/request tests (all actions, auth, edge cases)
- Check for integration/system tests (full user workflows, JS interactions)
- Check for job and mailer tests
- Flag test anti-patterns: brittle tests, missing edge cases, no negative tests, `sleep` in tests
- RSpec conventions: `let` over instance vars, `described_class`, verified doubles, one expectation per `it`
- Check for FactoryBot/fixtures usage; prefer `build`/`build_stubbed` over `create` for speed
- Flag mocking of things not owned (external APIs should be wrapped)

## Phase 4: Security Audit
> Sources: `security-checklist.md` (contains per-section URLs) | [Rails Security Guide](https://guides.rubyonrails.org/security.html) | [OWASP Top 10](https://owasp.org/Top10/)

Reference: `security-checklist.md`

#### Injection (OWASP A03)
- SQL injection: `\.where\(["'].*#\{`, `execute\(`, `find_by_sql\(.*#\{`, `order\(params\[`, `Arel\.sql\(.*params`
- Command injection: `system\(.*#\{`, backticks, `Kernel\.open\(`, `eval\(`
- XSS: `raw`, `.html_safe`, `<%==`, `render inline:`, `link_to` with user-controlled URLs, DOM-based XSS in JS

#### Authentication & Authorization (OWASP A01, A07)
- Devise config: password length (>=8, prefer 12+), lockout (5-10 attempts), timeout, bcrypt cost (>=12)
- Session management: `reset_session` after login, cookie flags (Secure, HttpOnly, SameSite)
- Missing authorization checks on controller actions (every action needs auth, not just authn)
- IDOR: `Post.find(params[:id])` without scoping to `current_user` or `authorize`
- `skip_before_action :verify_authenticity_token` — CSRF bypass (audit every instance)
- Generic error messages for failed auth (don't reveal valid usernames)

#### Secrets & Configuration (OWASP A02, A05)
- Hardcoded passwords, API keys, secrets, tokens in source
- `.env` files not in `.gitignore`; `config/secrets.yml` (should use credentials)
- `config/master.key` and `config/credentials/*.key` in `.gitignore`
- `force_ssl`, `log_level`, `consider_all_requests_local` in production config
- Debug gems outside development group; leftover `binding.pry`/`byebug`
- Security headers: CSP, HSTS, X-Frame-Options, X-Content-Type-Options, Referrer-Policy
- Parameter filtering: `config.filter_parameters` includes `:password`, `:token`, `:secret`, `:api_key`

#### Mass Assignment (OWASP A04)
- `params.permit!`, `User.create(params[:user])` without strong parameters
- Sensitive fields (admin, role, user_id) in permit lists
- `update_columns` (bypasses validations and callbacks), `update_attribute` (bypasses validations)

#### Deserialization (OWASP A08)
- `Marshal.load`, `YAML.load` (should be `YAML.safe_load`), `Oj.load` with `:object` mode

#### Data & Crypto
- Weak algorithms: MD5, SHA1, DES, RC4 — flag for any security use
- `rand()`/`Random.new` instead of `SecureRandom`
- Regex with `^`/`$` in validations instead of `\A`/`\z`

#### Dependencies (OWASP A06)
- Run `bundle audit check` if bundler-audit available
- Check for outdated gems with known vulnerabilities
- Verify gem sources use HTTPS

#### File Uploads & Rate Limiting
- File type validation (allowlist + content-based), size limits, filename sanitization
- Rate limiting on auth endpoints, API, expensive operations (check for rack-attack)

## Phase 5: Architecture Audit
> Sources: [Thoughtbot Guides](https://github.com/thoughtbot/guides) | [Ruby Style Guide](https://rubystyle.guide)

- Directory structure: proper use of `app/services/`, `app/queries/`, `app/forms/`
- Design patterns: service objects, query objects, form objects, presenters, concerns
- God objects (classes >100 lines or >20 methods per Sandi Metz / RuboCop)
- Tight coupling and circular dependencies
- Database design: normalization, missing indexes, missing foreign key constraints
- API design (if applicable): RESTful endpoints, versioning, serialization
- Configuration: `config/credentials.yml.enc` for secrets, `ENV.fetch` with defaults

## Phase 6: Performance Audit
> Sources: [Bullet](https://github.com/flyerhzm/bullet) | [Active Record Query Interface](https://guides.rubyonrails.org/active_record_querying.html)

- N+1 queries: `.all` followed by association access without `.includes`/`.preload`/`.eager_load`
- Consider `strict_loading` (Rails 6.1+) for catching lazy loading
- Missing database indexes (especially on foreign keys and frequently queried columns)
- `exists?` over `count > 0`/`any?`/`present?` for existence checks
- `find_each` for batch processing large record sets (default batch: 1000)
- `pluck` over loading full AR objects when only column values needed
- Caching usage: fragment caching, Russian doll caching
- Background jobs for long-running tasks
- Memory usage concerns: large object instantiation, loading all records without pagination
- Unbounded queries: missing `limit` on user-controlled pagination params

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
