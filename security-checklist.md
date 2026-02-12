# Rails Security Audit Checklist

Comprehensive security checklist for Ruby on Rails applications.

## OWASP Top 10 for Rails

### 1. Injection (SQL, Command, etc.)

#### What to Look For:
```ruby
# VULNERABLE - SQL Injection
User.where("email = '#{params[:email]}'")
Post.where("title LIKE '%#{params[:search]}%'")

# SAFE - Parameterized queries
User.where("email = ?", params[:email])
User.where(email: params[:email])
Post.where("title LIKE ?", "%#{params[:search]}%")
```

#### Files to Check:
- `app/models/**/*.rb` - Look for `.where()` with string interpolation
- `app/controllers/**/*.rb` - Check for raw SQL
- Search patterns: `\.where\(["'].*#\{`, `execute\(`, `connection.execute`

### 2. Broken Authentication

#### What to Look For:
- Weak password requirements
- No account lockout after failed attempts
- Sessions don't expire
- No secure password reset flow
- Predictable session IDs

```ruby
# CHECK: config/initializers/devise.rb (if using Devise)
config.password_length = 8..128  # Should be at least 12
config.lock_strategy = :failed_attempts  # Should be enabled
config.maximum_attempts = 5
config.unlock_strategy = :time
config.timeout_in = 30.minutes  # Sessions should expire
```

#### Files to Check:
- `config/initializers/devise.rb`
- `app/models/user.rb` - Custom authentication logic
- `app/controllers/sessions_controller.rb`
- `config/initializers/session_store.rb`

### 3. Sensitive Data Exposure

#### What to Look For:
```ruby
# VULNERABLE - Secrets in code
API_KEY = 'sk_live_abc123xyz'
database_password = 'mypassword123'

# SAFE - Use credentials or environment variables
API_KEY = Rails.application.credentials.api_key
database_password = ENV['DATABASE_PASSWORD']
```

#### Files to Check:
- `config/database.yml` - No hardcoded passwords
- `config/secrets.yml` - Should not exist (use credentials)
- `.env` files - Should be in .gitignore
- Check git history: `git log -p | grep -i password`

#### Grep Patterns:
- `password.*=.*["']`
- `api_key.*=.*["']`
- `secret.*=.*["']`
- `token.*=.*["']`

### 4. XML External Entities (XXE)

#### What to Look For:
```ruby
# VULNERABLE
doc = Nokogiri::XML(params[:xml])

# SAFER - Disable external entities
doc = Nokogiri::XML(params[:xml]) { |config| config.nonet.noent }
```

### 5. Broken Access Control

#### What to Look For:
```ruby
# VULNERABLE - No authorization check
def destroy
  @post = Post.find(params[:id])
  @post.destroy
  redirect_to posts_path
end

# SAFE - With authorization
def destroy
  @post = current_user.posts.find(params[:id])  # Scoped to user
  # OR
  @post = Post.find(params[:id])
  authorize @post  # Using Pundit
  @post.destroy
  redirect_to posts_path
end
```

#### Files to Check:
- All controller actions - Should have authorization
- Look for `Post.find` without scoping or authorization
- Check for Pundit policies or CanCanCan abilities

### 6. Security Misconfiguration

#### What to Check:

```ruby
# config/environments/production.rb
config.force_ssl = true  # Should be true
config.log_level = :info  # Not :debug
config.consider_all_requests_local = false  # Should be false

# config/initializers/cookies_serializer.rb
Rails.application.config.action_dispatch.cookies_serializer = :json  # Not :marshal

# config/application.rb
config.action_dispatch.default_headers = {
  'X-Frame-Options' => 'SAMEORIGIN',
  'X-Content-Type-Options' => 'nosniff',
  'X-XSS-Protection' => '1; mode=block',
  'Strict-Transport-Security' => 'max-age=31536000; includeSubDomains'
}
```

#### Files to Check:
- `config/environments/production.rb`
- `config/environments/development.rb` - No production secrets
- `config/initializers/*.rb`

### 7. Cross-Site Scripting (XSS)

#### What to Look For:
```erb
<!-- VULNERABLE -->
<%= raw @post.content %>
<%= @post.title.html_safe %>
<%== @user.bio %>

<!-- SAFE - Escaped by default -->
<%= @post.content %>

<!-- SAFE - When HTML is needed, sanitize -->
<%= sanitize @post.content %>
```

#### Files to Check:
- `app/views/**/*.erb` - Look for `raw`, `.html_safe`, `<%==`
- Grep patterns: `<%==`, `\.html_safe`, `\braw\s`

### 8. Insecure Deserialization

#### What to Look For:
```ruby
# VULNERABLE
data = Marshal.load(params[:data])
data = YAML.load(params[:yaml])

# SAFER
data = JSON.parse(params[:json])
data = YAML.safe_load(params[:yaml])
```

### 9. Using Components with Known Vulnerabilities

#### What to Check:
```bash
# Check for outdated gems with vulnerabilities
bundle audit check

# Check for outdated gems
bundle outdated
```

#### Files to Check:
- `Gemfile.lock` - Compare against Ruby Advisory Database
- Run: `gem install bundler-audit && bundle audit`

### 10. Insufficient Logging & Monitoring

#### What to Check:
```ruby
# GOOD - Log important security events
Rails.logger.warn "Failed login attempt for #{params[:email]}"
Rails.logger.info "User #{current_user.id} accessed sensitive data"

# Log authentication/authorization failures
# Log input validation failures
# Log backend TLS failures
```

## Additional Rails-Specific Checks

### Mass Assignment

```ruby
# VULNERABLE - No strong parameters (Rails 3 style)
User.create(params[:user])

# SAFE - Strong parameters (Rails 4+)
def user_params
  params.require(:user).permit(:name, :email)
end

User.create(user_params)
```

### CSRF Protection

```ruby
# app/controllers/application_controller.rb
protect_from_forgery with: :exception  # Should be enabled

# Check for actions that skip CSRF (should be rare)
skip_before_action :verify_authenticity_token  # RED FLAG
```

### File Upload Security

```ruby
# CHECK: File upload validations
validates :avatar, file_size: { less_than: 5.megabytes }
validates :avatar, file_content_type: {
  allow: ['image/jpeg', 'image/png', 'image/gif']
}

# Uploaded files should not be executable
# Files should be stored outside web root
# File names should be sanitized
```

### Secure Headers

```ruby
# config/initializers/secure_headers.rb
SecureHeaders::Configuration.default do |config|
  config.x_frame_options = "DENY"
  config.x_content_type_options = "nosniff"
  config.x_xss_protection = "1; mode=block"
  config.hsts = "max-age=31536000; includeSubDomains"
  config.csp = {
    default_src: %w('self'),
    script_src: %w('self' 'unsafe-inline'),
    style_src: %w('self' 'unsafe-inline')
  }
end
```

### Rate Limiting

```ruby
# Should have rate limiting on sensitive endpoints
# Check for gems like: rack-attack, rack-throttle

# config/initializers/rack_attack.rb
Rack::Attack.throttle('login/ip', limit: 5, period: 60.seconds) do |req|
  req.ip if req.path == '/login' && req.post?
end
```

## Security Scanning Commands

```bash
# Brakeman - Rails security scanner
gem install brakeman
brakeman -A -q

# Bundle Audit - Check for vulnerable gems
gem install bundler-audit
bundle audit check --update

# Check for secrets in git history
git secrets --scan-history

# Find potential secrets in code
grep -r "password.*=" app/
grep -r "api_key.*=" app/
grep -r "secret.*=" app/
```

## Files That Should Be in .gitignore

```
.env
.env.*
config/master.key
config/credentials/*.key
/config/database.yml (if contains passwords)
/coverage/
/tmp/
/log/*.log
.DS_Store
```

## Security Severity Levels

### CRITICAL (Fix Immediately)
- SQL injection vulnerabilities
- XSS vulnerabilities in user input
- Authentication bypass
- Hardcoded secrets in git history
- Remote code execution vulnerabilities
- Missing CSRF protection

### HIGH (Fix This Week)
- Missing authorization checks
- Insecure deserialization
- Outdated gems with known vulnerabilities
- Weak password requirements
- Missing secure headers
- Logging sensitive data

### MEDIUM (Fix This Sprint)
- No rate limiting
- Missing input validation
- Insecure file upload handling
- No account lockout mechanism
- Debug mode enabled in production
- Verbose error messages exposing system info

### LOW (Fix When Convenient)
- Missing security headers (non-critical)
- Outdated gems (no known vulnerabilities)
- Insufficient logging
- No session timeout
- Weak cookie settings
