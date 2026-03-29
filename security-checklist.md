# Rails Security Audit Checklist
> Primary sources: [Rails Security Guide](https://guides.rubyonrails.org/security.html) | [OWASP Top 10 (2021)](https://owasp.org/Top10/)

Grep patterns, severity classifications, and remediation guidance for Rails security auditing.

### OWASP Top 10 (2021) Mapping

| # | Category | Sections Below |
|---|----------|----------------|
| A01 | Broken Access Control | §9 |
| A02 | Cryptographic Failures | §6 |
| A03 | Injection | §1, §2 |
| A04 | Insecure Design | §3, §9 |
| A05 | Security Misconfiguration | §8 |
| A06 | Vulnerable and Outdated Components | §10 |
| A07 | Identification and Authentication Failures | §4 |
| A08 | Software and Data Integrity Failures | §7 |
| A09 | Security Logging and Monitoring Failures | §8 |
| A10 | Server-Side Request Forgery | §8 |

---

## 1. SQL Injection
> Sources: [OWASP SQL Injection](https://owasp.org/www-community/attacks/SQL_Injection) | [Rails Security Guide](https://guides.rubyonrails.org/security.html)

**Attack types:** Union-based, error-based, blind (boolean/time-based), out-of-band.

Grep patterns:
- `\.where\(["'].*#\{` — string interpolation in where clause
- `execute\(` or `connection.execute` — raw SQL execution
- `find_by_sql\(.*#\{` — interpolation in raw SQL
- `select\(["'].*#\{` — interpolation in select
- `order\(params\[` — user-controlled ORDER BY (injectable)
- `group\(["'].*#\{` — interpolation in group
- `having\(["'].*#\{` — interpolation in having
- `joins\(["'].*#\{` — interpolation in joins
- `from\(["'].*#\{` — interpolation in from
- `pluck\(["'].*#\{` — interpolation in pluck
- `Arel\.sql\(.*params` — unsafe Arel with user input

**Safe patterns:**
- Parameterized: `User.where("email = ?", params[:email])`
- Hash conditions: `User.where(email: params[:email])`
- For `order`/column names: use allowlist validation, never interpolate user input
- For raw SQL: `sanitize_sql_array`, `sanitize_sql_like`, `connection.quote`

Severity: CRITICAL

## 2. Cross-Site Scripting (XSS)
> Sources: [OWASP XSS Prevention](https://cheatsheetseries.owasp.org/cheatsheets/Cross_Site_Scripting_Prevention_Cheat_Sheet.html) | [Rails Security Guide](https://guides.rubyonrails.org/security.html)

Grep patterns:
- `\.html_safe` — marks string as safe, bypasses escaping
- `\braw\(` or `\braw\s` — raw output in ERB
- `<%==` — unescaped ERB output
- `render inline:` — inline rendering can bypass escaping
- `link_to.*params\[` — user-controlled URLs can inject `javascript:` scheme
- `content_tag\(.*params` — user input in tag generation
- `sanitize\(` — verify allowed tags/attributes list is restrictive
- `\.innerHTML` / `\.outerHTML` / `document\.write` — DOM-based XSS in JS assets
- `\.html\(` in jQuery — use `.text()` instead for user content
- `eval\(` / `setTimeout\(.*string` / `new Function\(` — JS code injection

Files to check: `app/views/**/*.erb`, `app/helpers/**/*.rb`, `app/javascript/**/*.js`

**Prevention rules (OWASP):**
- Rule 0: Never insert untrusted data in `<script>`, comments, attributes, tag names, or CSS
- Rule 1: HTML-encode for element content (`<%= %>` does this automatically)
- Rule 2: Attribute-encode for HTML attributes (always quote attributes)
- Rule 3: JavaScript-encode for JS data values (use `escape_javascript`/`j` helper)
- Rule 4: CSS-encode for style values; never allow user input in `expression()`, `url()`, `behavior:`
- Rule 5: URL-encode for URL parameters; validate URLs start with `https://` or are relative
- Rule 6: Use `sanitize()` with explicit allowed tags for HTML markup input
- Rule 7: Deploy Content Security Policy headers as defense-in-depth

Severity: CRITICAL if user input flows in, MEDIUM if static content

## 3. Mass Assignment
> Sources: [OWASP Mass Assignment](https://cheatsheetseries.owasp.org/cheatsheets/Mass_Assignment_Cheat_Sheet.html) | [Action Controller Overview](https://guides.rubyonrails.org/action_controller_overview.html)

Grep patterns:
- `\.create\(params\[` or `\.update\(params\[` without `.permit`
- `\.new\(params\[` without strong parameters
- `params\.permit!` — permits everything (extremely dangerous)
- `assign_attributes\(params` — bulk assignment without permit
- `update_columns\(` — bypasses validations AND callbacks
- `update_attribute\b` — bypasses validations
- `accepts_nested_attributes_for` — verify nested params are properly permitted

Check: all controller actions should use `params.require(:model).permit(:fields)`

**Sensitive fields that should NEVER be in user-facing permit lists:**
- `admin`, `role`, `is_admin`, `is_superuser` (privilege escalation)
- `user_id`, `account_id` (ownership manipulation)
- `created_at`, `updated_at` (timestamp manipulation)
- `password_digest`, `encrypted_password` (direct password manipulation)
- `confirmed_at`, `confirmation_token`, `reset_password_token` (auth bypass)

**Best practice:** Different permit lists for different actions (create vs update) and different roles (user vs admin).

Severity: HIGH

## 4. Authentication & Session
> Sources: [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html) | [Devise](https://github.com/heartcombo/devise)

**Password requirements (NIST 800-63B / OWASP):**
- Minimum length: 8 characters (prefer 12+)
- Maximum length: at least 64 characters (bcrypt has 72-byte limit)
- Allow all printable ASCII and Unicode characters including spaces
- Do NOT require complexity rules (uppercase/special) — NIST guidance
- Check against breached password lists (Have I Been Pwned API, top 10000)
- Do NOT force periodic rotation unless breach evidence

**Password storage:**
- Recommended algorithms (preference order): Argon2id > bcrypt > scrypt > PBKDF2
- bcrypt cost factor: minimum 10 (Rails default), recommend 12+
- Never use MD5, SHA1, SHA256 for password hashing
- Grep for: `MD5`, `Digest::MD5`, `Digest::SHA1` — flag for password use

**Devise config checks** (`config/initializers/devise.rb`):
- `config.password_length` — should be `12..128` or at minimum `8..128`
- `config.lock_strategy` — should be `:failed_attempts`
- `config.maximum_attempts` — 5-10 failed attempts
- `config.unlock_strategy` — `:time` or `:both` (not `:none`)
- `config.unlock_in` — 15-30 minutes
- `config.timeout_in` — set for session idle timeout (15-30 min for sensitive apps)
- `config.stretches` — bcrypt cost factor (check it's >= 12)
- `config.reconfirmable` — should be `true` for email changes
- `config.expire_all_remember_me_on_sign_out` — should be `true`

**Session management:**
- Regenerate session ID after login: `reset_session`
- Set absolute session timeout (12-24 hours)
- Set idle timeout (15-30 minutes for sensitive apps)
- Cookie flags: `Secure`, `HttpOnly`, `SameSite=Lax` or `Strict`
- Check `config/initializers/session_store.rb` for secure settings
- Never store sensitive data in session (CookieStore is client-side)

**Account lockout:**
- Lock after 5-10 failed attempts
- Lockout duration: 15-30 minutes (or progressive)
- CAPTCHA after 3 failed attempts
- Log all failed authentication attempts
- Generic error messages: "Invalid username or password" (don't reveal which)

**Additional checks:**
- Username enumeration: registration, login, and password reset must not reveal valid usernames
- Password reset tokens: single-use, time-limited (1 hour max)
- MFA for admin accounts and high-value transactions

Severity: HIGH for weak passwords/no lockout, MEDIUM for missing timeout

## 5. CSRF Protection
> Sources: [OWASP CSRF Prevention](https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html) | [Rails Security Guide](https://guides.rubyonrails.org/security.html)

Grep patterns:
- `skip_before_action :verify_authenticity_token` — CSRF bypass (audit every instance)
- `skip_forgery_protection` — alias for above
- `protect_from_forgery` — verify present in ApplicationController with `:exception`

**Rails CSRF defense layers:**
1. Synchronizer token: `protect_from_forgery with: :exception` (default Rails 5+)
2. SameSite cookie: `SameSite=Lax` (default Rails 6.1+)
3. Origin verification: Rails checks `Origin`/`Referer` headers internally

**Checks:**
- `protect_from_forgery with: :exception` must be in ApplicationController (not `:null_session` unless API-only)
- `<%= csrf_meta_tags %>` must be in layout (for AJAX requests)
- All state-changing actions must be POST/PUT/PATCH/DELETE, never GET
- Every `skip_before_action :verify_authenticity_token` needs justification
- API endpoints that skip CSRF must have alternative authentication (bearer tokens)
- Check `Rails.application.config.action_dispatch.cookies_same_site_protection` — should be `:lax` or `:strict`

**What does NOT prevent CSRF:** secret cookies alone, HTTPS alone, multi-step transactions without tokens.

Severity: CRITICAL for disabled CSRF

## 6. Sensitive Data Exposure
> Sources: [OWASP Cryptographic Failures](https://owasp.org/Top10/A02_2021-Cryptographic_Failures/) | [Rails Security Guide](https://guides.rubyonrails.org/security.html)

**Hardcoded secrets** — grep patterns:
- `password.*=.*["']` — hardcoded passwords
- `api_key.*=.*["']` — hardcoded API keys
- `secret.*=.*["']` — hardcoded secrets
- `token.*=.*["']` — hardcoded tokens
- `secret_key_base` hardcoded in source

**Files to check:**
- `.env` files committed to repo (must be in .gitignore)
- `config/secrets.yml` (should not exist — use `config/credentials.yml.enc`)
- `config/database.yml` for hardcoded production passwords
- `config/master.key` must be in `.gitignore`
- `config/credentials/*.key` must be in `.gitignore`

**Cryptography checks:**
- Grep for `MD5`, `Digest::MD5`, `Digest::SHA1`, `DES`, `RC4` — weak/deprecated algorithms
- Grep for `rand(`, `Random.new`, `srand` — should use `SecureRandom` for security-sensitive values
- Recommended: AES-256-GCM for symmetric encryption, SHA-256+ for hashing (non-password)
- `config.force_ssl = true` must be set in production (sets HSTS, redirects HTTP→HTTPS)

**Parameter filtering:**
- Check `config/initializers/filter_parameter_logging.rb`
- `config.filter_parameters` must include at minimum: `:password`, `:password_confirmation`, `:token`, `:secret`, `:api_key`, `:credit_card`, `:ssn`
- Never log sensitive data in custom log statements

**Response headers:**
- `Cache-Control: no-store` for pages with sensitive data
- `Strict-Transport-Security` header (set automatically with `force_ssl`)

Severity: CRITICAL for hardcoded secrets, HIGH for exposed config

## 7. Insecure Deserialization
> Sources: [OWASP Deserialization Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Deserialization_Cheat_Sheet.html) | [OWASP Software and Data Integrity Failures](https://owasp.org/Top10/A08_2021-Software_and_Data_Integrity_Failures/)

Grep patterns (CRITICAL — all can lead to RCE):
- `Marshal\.load(` — unsafe deserialization, RCE if untrusted input
- `Marshal\.restore(` — alias for Marshal.load
- `YAML\.load(` — RCE via object instantiation (unsafe before Ruby 3.1/Psych 4.0)
- `YAML\.unsafe_load(` — explicitly unsafe in Ruby 3.1+
- `Psych\.load(` — unsafe before Ruby 3.1
- `Oj\.load(` with `mode: :object` — can instantiate arbitrary objects
- `JSON\.parse(.*create_additions:\s*true` — allows arbitrary object creation

**Safe alternatives:**
- `YAML.safe_load()` — only allows basic types (strings, numbers, arrays, hashes)
- `JSON.parse()` without `create_additions` (default is safe)
- `Oj.load()` with `mode: :strict` or `mode: :compat`
- `Marshal` has NO safe alternative — never use with untrusted data
- `ActiveSupport::MessageVerifier` and `MessageEncryptor` include HMAC — use for signed data

**Where to check for serialized data:** cookies, hidden form fields, API parameters, message queues, cache stores.

Severity: CRITICAL

## 8. Security Misconfiguration
> Sources: [OWASP Security Misconfiguration](https://owasp.org/Top10/A05_2021-Security_Misconfiguration/) | [Configuring Rails](https://guides.rubyonrails.org/configuring.html)

**Check in `config/environments/production.rb`:**
- `config.force_ssl = true` — HIGH if missing (no HTTPS redirect, no HSTS)
- `config.log_level = :info` — HIGH if `:debug` in production (leaks sensitive data)
- `config.consider_all_requests_local = false` — HIGH if `true` (exposes stack traces)
- `config.action_dispatch.show_exceptions` — verify custom error pages exist

**Check `config/application.rb` and initializers for security headers:**
- `X-Frame-Options` — Rails sets `SAMEORIGIN` by default (verify not changed)
- `X-Content-Type-Options: nosniff` — Rails sets by default (verify)
- `Strict-Transport-Security` — set via `force_ssl`
- `Referrer-Policy` — should be `strict-origin-when-cross-origin` or `no-referrer`
- `Permissions-Policy` — restrict browser features (camera, microphone, etc.)
- Content Security Policy — check for `config.content_security_policy` block
- Check `config.action_dispatch.default_headers` for custom overrides

**Debug gems in production** — grep the Gemfile:
- `web-console`, `better_errors`, `binding_of_caller`, `pry-remote` — must be in `group :development` or `group :development, :test` only
- `debug`, `byebug`, `pry` — should not be in production group
- Grep codebase for `binding.pry`, `byebug`, `debugger` — leftover debug statements

**Other misconfigurations:**
- Default `secret_key_base` or Rails-generated sample secrets still in place
- `config.action_mailer.raise_delivery_errors = false` hiding mail failures
- CORS misconfiguration: `Access-Control-Allow-Origin: *` with credentials
  - Grep for: `rack-cors`, `Access-Control-Allow-Origin`, `allow_credentials`
- Unnecessary HTTP methods enabled
- Directory listing enabled on web server

**Logging and monitoring (OWASP A09):**
- Log all: failed authentication, access control failures, input validation failures
- Ensure logs are not publicly accessible
- Set up alerting for repeated failures

Severity: HIGH for missing SSL/debug in prod, MEDIUM for missing headers

## 9. Broken Access Control
> Sources: [OWASP Broken Access Control](https://owasp.org/Top10/A01_2021-Broken_Access_Control/) | [Pundit](https://github.com/varvet/pundit)

**IDOR (Insecure Direct Object Reference):**
- Grep for: `\.find\(params\[` — check that every finder is scoped to `current_user` or uses authorization
- Dangerous: `Post.find(params[:id])` — any user can access any post
- Safe: `current_user.posts.find(params[:id])` — scoped to ownership
- Safe: `authorize @post` (Pundit) or `authorize! :read, @post` (CanCanCan)

**Missing authorization:**
- Grep for: controller actions without `before_action :authenticate` or similar
- Every controller action needs authorization, not just authentication
- Admin controllers should have separate authentication/authorization
- API endpoints need same access control as web endpoints

**Path traversal:**
- Grep for: `send_file\(.*params`, `File.read\(.*params`, `File.open\(.*params`, `IO.read\(.*params` — user-controlled file paths
- Never use user-provided filenames in `send_file`

**Privilege escalation:**
- Verify admin/role fields cannot be set via mass assignment (see §3)
- Check that role checks are deny-by-default (access denied unless explicitly granted)

**Authorization framework checks:**
- Pundit: verify `authorize` called in every action, check for `policy_scope` in index actions
- CanCanCan: verify `authorize!` or `load_and_authorize_resource` used consistently

Severity: HIGH

## 10. Dependencies
> Sources: [bundler-audit](https://github.com/rubysec/bundler-audit) | [Ruby Advisory Database](https://github.com/rubysec/ruby-advisory-db)

Commands:
- `bundle audit check --update` — scan Gemfile.lock for known CVEs (update advisory DB first)
- `bundle audit check --format json` — JSON output for CI parsing
- `bundle outdated` — list outdated gems

**What bundler-audit checks:**
- Known CVEs in gem versions from `Gemfile.lock`
- Insecure gem sources (HTTP instead of HTTPS in `Gemfile`)
- Cross-references against the Ruby Advisory Database

**CI integration:** Run `bundle audit check --update` on every build. Non-zero exit on vulnerabilities.

**Additional checks:**
- Verify `Gemfile` source is `https://rubygems.org` (not HTTP)
- Flag gems with no updates in 2+ years (potential abandonment)
- Check Ruby and Rails versions are within supported/maintained releases

Severity: HIGH for known CVEs, MEDIUM for outdated gems

## 11. File Uploads
> Sources: [OWASP File Upload Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html) | [Active Storage Guide](https://guides.rubyonrails.org/active_storage_overview.html)

Grep for: `has_one_attached`, `has_many_attached`, `ActiveStorage`, `CarrierWave`, `Paperclip`, `Shrine`, `mount_uploader`, `send_file`, `send_data`

**Validation checks:**
- File type: allowlist of permitted extensions AND content-based validation (magic bytes, not just MIME header)
  - Use `marcel` gem (used by ActiveStorage) for content-based detection
- File size: explicit maximum per upload
  - ActiveStorage: `validates :avatar, content_type: [...], size: { less_than: 5.megabytes }`
  - Web server: Nginx `client_max_body_size`, Apache `LimitRequestBody`
- Filename sanitization: generate random filenames or strip path separators, null bytes, special chars
  - ActiveStorage generates random keys by default (good)

**Storage checks:**
- Files stored outside web root or in cloud storage (S3, GCS) with proper bucket policies
- Set `Content-Disposition: attachment` for downloads (prevent inline execution)
- Serve uploads from separate domain/CDN (prevent same-origin script execution)
- No execute permissions on upload directory

**Dangerous file types to block:**
- Executables: `.exe`, `.bat`, `.cmd`, `.sh`, `.ps1`
- Web shells: `.php`, `.asp`, `.aspx`, `.jsp`, `.cgi`
- HTML/SVG: `.html`, `.htm`, `.svg` (can contain scripts)
- Archives: `.zip`, `.tar.gz` (zip bombs, path traversal)

Severity: HIGH for unrestricted uploads

## 12. Rate Limiting
> Sources: [rack-attack](https://github.com/rack/rack-attack) | [OWASP Denial of Service Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Denial_of_Service_Cheat_Sheet.html)

Check for `rack-attack` or similar in Gemfile and `config/initializers/rack_attack.rb`.

**Endpoints that must be rate limited:**
- Login/authentication: 5-10 attempts per 20 seconds per IP
- Password reset: 3-5 per hour per account
- Account registration: 3-5 per hour per IP
- API endpoints: 100-1000 per minute (varies by use case)
- File uploads: 10-20 per hour per user
- Search/expensive queries: 30-60 per minute
- Contact forms/messaging: limit per IP and per user

**rack-attack configuration checks:**
- Verify `Rack::Attack.throttle` rules exist for auth endpoints
- Verify cache store is configured (`Redis` or `Memcached` — rack-attack requires a cache to function)
- Check for custom `throttled_responder` returning `429 Too Many Requests` with `Retry-After` header
- Verify `safelist` rules for localhost/internal IPs
- Check for `Fail2Ban` filters for malicious patterns (path traversal, etc.)

**Application-level DoS patterns to check:**
- ReDoS: complex regex with nested quantifiers like `(a+)+`, `(a|aa)+`
- Unbounded pagination: `params[:per_page]` or `params[:limit]` without max cap
- Missing database query timeouts
- Missing timeouts on external HTTP calls
- XML parsing without entity expansion limits (check Nokogiri config)

Severity: MEDIUM for missing rate limiting on auth endpoints

## 13. Command Injection

Grep patterns:
- `system\(["'].*#\{` — command injection via interpolation
- `` ` `` (backticks) with user input — command execution
- `%x(` with user input — command execution
- `exec\(` — replaces current process
- `IO.popen\(` with user input — piped command execution
- `Open3` methods with interpolated input
- `Kernel\.open\(` — executes commands if input starts with `|` (use `File.open` or `URI.open`)

**Safe alternatives:**
- `system("command", user_input)` — array form prevents injection
- `Open3.capture3("command", user_input)` — array form
- Use `Shellwords.escape(input)` if shell execution is unavoidable

Severity: CRITICAL

## Files That Should Be in .gitignore

```
.env, .env.*, config/master.key, config/credentials/*.key, /coverage/, /tmp/, /log/*.log
```

## Severity Summary

| Level | Examples |
|-------|---------|
| CRITICAL | SQL injection, XSS with user input, hardcoded secrets, CSRF disabled, unsafe deserialization, command injection, RCE |
| HIGH | Missing authorization, weak auth config, outdated gems with CVEs, missing strong params, unrestricted uploads, missing SSL, debug in prod |
| MEDIUM | No rate limiting, missing input validation, verbose errors, missing security headers, missing CSP, weak cookie settings |
| LOW | Missing non-critical headers, outdated gems (no CVEs), insufficient logging, missing Referrer-Policy |
