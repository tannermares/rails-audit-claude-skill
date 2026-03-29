# Rails Security Audit Checklist
> Primary sources: [Rails Security Guide](https://guides.rubyonrails.org/security.html) | [OWASP Top 10 (2021)](https://owasp.org/Top10/)

Grep patterns and severity classifications for Rails security auditing.

## 1. SQL Injection
> Sources: [OWASP SQL Injection](https://owasp.org/www-community/attacks/SQL_Injection) | [Rails Security Guide](https://guides.rubyonrails.org/security.html)

Grep patterns:
- `\.where\(["'].*#\{` — string interpolation in where clause
- `execute\(` or `connection.execute` — raw SQL execution
- `find_by_sql\(.*#\{` — interpolation in raw SQL

Severity: CRITICAL

## 2. Cross-Site Scripting (XSS)
> Sources: [OWASP XSS Prevention](https://cheatsheetseries.owasp.org/cheatsheets/Cross_Site_Scripting_Prevention_Cheat_Sheet.html) | [Rails Security Guide](https://guides.rubyonrails.org/security.html)

Grep patterns:
- `\.html_safe` — marks string as safe, bypasses escaping
- `\braw\s` — raw output in ERB
- `<%==` — unescaped ERB output

Files to check: `app/views/**/*.erb`

Severity: CRITICAL if user input flows in, MEDIUM if static content

## 3. Mass Assignment
> Sources: [OWASP Mass Assignment](https://cheatsheetseries.owasp.org/cheatsheets/Mass_Assignment_Cheat_Sheet.html) | [Action Controller Overview](https://guides.rubyonrails.org/action_controller_overview.html)

Grep patterns:
- `\.create\(params\[` or `\.update\(params\[` without `.permit`
- `\.new\(params\[` without strong parameters

Check: all controller actions should use `params.require(:model).permit(:fields)`

Severity: HIGH

## 4. Authentication & Session
> Sources: [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html) | [Devise](https://github.com/heartcombo/devise)

Check:
- Devise config: `password_length` (should be >=12), `lock_strategy`, `maximum_attempts`, `timeout_in`
- Session expiration configured
- `config/initializers/session_store.rb` for secure settings

Severity: HIGH for weak passwords/no lockout, MEDIUM for missing timeout

## 5. CSRF Protection
> Sources: [OWASP CSRF Prevention](https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html) | [Rails Security Guide](https://guides.rubyonrails.org/security.html)

Grep patterns:
- `skip_before_action :verify_authenticity_token` — CSRF bypass (red flag)
- `protect_from_forgery` should be in ApplicationController

Severity: CRITICAL for disabled CSRF

## 6. Sensitive Data Exposure
> Sources: [OWASP Cryptographic Failures](https://owasp.org/Top10/A02_2021-Cryptographic_Failures/) | [Rails Security Guide](https://guides.rubyonrails.org/security.html)

Grep patterns:
- `password.*=.*["']` — hardcoded passwords
- `api_key.*=.*["']` — hardcoded API keys
- `secret.*=.*["']` — hardcoded secrets
- `token.*=.*["']` — hardcoded tokens

Files to check:
- `.env` files committed to repo (should be in .gitignore)
- `config/secrets.yml` (should not exist, use credentials)
- `config/database.yml` for hardcoded passwords

Severity: CRITICAL for hardcoded secrets, HIGH for exposed config

## 7. Insecure Deserialization
> Sources: [OWASP Deserialization Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Deserialization_Cheat_Sheet.html) | [OWASP Software and Data Integrity Failures](https://owasp.org/Top10/A08_2021-Software_and_Data_Integrity_Failures/)

Grep patterns:
- `Marshal\.load` — unsafe deserialization
- `YAML\.load\b` — should be `YAML.safe_load`

Severity: CRITICAL

## 8. Security Misconfiguration
> Sources: [OWASP Security Misconfiguration](https://owasp.org/Top10/A05_2021-Security_Misconfiguration/) | [Configuring Rails](https://guides.rubyonrails.org/configuring.html)

Check in `config/environments/production.rb`:
- `force_ssl = true`
- `log_level = :info` (not `:debug`)
- `consider_all_requests_local = false`

Check `config/application.rb` for security headers:
- `X-Frame-Options`, `X-Content-Type-Options`, `X-XSS-Protection`, `Strict-Transport-Security`

Severity: HIGH for missing SSL/debug in prod, MEDIUM for missing headers

## 9. Broken Access Control
> Sources: [OWASP Broken Access Control](https://owasp.org/Top10/A01_2021-Broken_Access_Control/) | [Pundit](https://github.com/varvet/pundit)

Grep patterns:
- `\.find\(params\[` — check for authorization (scoping to `current_user` or Pundit `authorize`)
- Controller actions without `before_action :authenticate` or similar

Severity: HIGH

## 10. Dependencies
> Sources: [bundler-audit](https://github.com/rubysec/bundler-audit) | [Ruby Advisory Database](https://github.com/rubysec/ruby-advisory-db)

Commands:
- `bundle audit check --update` (if bundler-audit available)
- `bundle outdated`

Severity: HIGH for known CVEs, MEDIUM for outdated gems

## 11. File Uploads
> Sources: [OWASP File Upload Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html) | [Active Storage Guide](https://guides.rubyonrails.org/active_storage_overview.html)

Check for:
- File size validation
- Content type validation (allowlist, not blocklist)
- Files stored outside web root
- Filename sanitization

Severity: HIGH for unrestricted uploads

## 12. Rate Limiting
> Sources: [rack-attack](https://github.com/rack/rack-attack) | [OWASP Denial of Service Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Denial_of_Service_Cheat_Sheet.html)

Check for `rack-attack` or similar in Gemfile and `config/initializers/`

Severity: MEDIUM for missing rate limiting on auth endpoints

## Files That Should Be in .gitignore

```
.env, .env.*, config/master.key, config/credentials/*.key, /coverage/, /tmp/, /log/*.log
```

## Severity Summary

| Level | Examples |
|-------|---------|
| CRITICAL | SQL injection, XSS with user input, hardcoded secrets, CSRF disabled, unsafe deserialization, RCE |
| HIGH | Missing authorization, weak auth config, outdated gems with CVEs, missing strong params, unrestricted uploads |
| MEDIUM | No rate limiting, missing input validation, debug in prod, verbose errors, missing security headers |
| LOW | Missing non-critical headers, outdated gems (no CVEs), insufficient logging, weak cookie settings |
