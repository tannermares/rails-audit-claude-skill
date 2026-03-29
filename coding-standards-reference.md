# Ruby & Rails Coding Standards Reference

Standards and patterns for auditing Ruby on Rails applications.

## Ruby Style

### Naming Conventions
> Sources: [Ruby Style Guide](https://rubystyle.guide) | [Rails Style Guide](https://rails.rubystyle.guide)

- Classes/modules: `CamelCase` (`UserAccount`)
- Methods/variables/files/directories: `snake_case` (`calculate_total_price`)
- Constants: `SCREAMING_SNAKE_CASE` (`ADMIN_ROLE`)
- Predicate methods (returning boolean) end with `?` (`Array#empty?`)
- Dangerous/mutating methods end with `!` (`flatten!`)
- Unused variables prefixed with `_` (`_unused`)

### Thresholds
> Sources: [Sandi Metz's Rules](https://thoughtbot.com/blog/sandi-metz-rules-for-developers) | [RuboCop Metrics](https://docs.rubocop.org/rubocop/cops_metrics.html)

| Metric | Good | Flag | Investigate | Source |
|--------|------|------|-------------|--------|
| Method length | <5 lines | 5-10 | >10 | Sandi Metz: 5 / RuboCop default: 10 |
| Class length | <100 lines | 100-200 | >200 | Sandi Metz: 100 / RuboCop default: 100 |
| Methods per class | <15 | 15-20 | >20 | RuboCop default |
| Method parameters | 1-3 | 4 | >5 | Sandi Metz: 4 / RuboCop default: 5 |
| Callbacks per model | 0-2 | 3-5 | >5 | Rails community convention |
| Cyclomatic complexity | <7 | 7-10 | >10 | RuboCop default: 7 |
| Perceived complexity | <8 | 8-12 | >12 | RuboCop default: 8 |
| ABC size | <17 | 17-25 | >25 | RuboCop default: 17 |
| Block length | <25 lines | 25-50 | >50 | RuboCop default: 25 |
| Block nesting | <3 levels | 3 | >3 | RuboCop default: 3 |
| Controller instance variables | 1 | 2 | >2 | Sandi Metz: 1 / Rails Style Guide: 2 |

### Style Checks
> Sources: [Ruby Style Guide](https://rubystyle.guide)

- 2-space indentation (not tabs)
- Max 120 character line length (style guide says 80, many teams use 120)
- Single quotes unless interpolation needed
- `# frozen_string_literal: true` magic comment at top of every file
- Modern hash syntax `key: value` (not `:key => value`); rockets only for non-symbol keys
- Ruby 3.1+ shorthand hash syntax: `{ x:, y: }` when value name matches key
- `{}` for single-line blocks, `do...end` for multi-line
- Modifier `if`/`unless` for single-line bodies: `do_something if condition`
- Never `unless` with `else` or multiple conditions
- `&&`/`||` over `and`/`or`
- Guard clauses over nested conditionals
- `%w[]` for string arrays, `%i[]` for symbol arrays
- `&:method_name` for simple blocks: `names.map(&:upcase)`
- `each` over `for`
- `map` over `collect`, `detect`/`find` over `select.first`, `flat_map` over `map + flatten`
- `attr_reader`/`attr_writer`/`attr_accessor` over manual getter/setter methods
- `raise` over `fail` for exceptions

## Rails Patterns

### Controller Checks
> Sources: [Action Controller Overview](https://guides.rubyonrails.org/action_controller_overview.html) | [Rails Style Guide](https://rails.rubystyle.guide)

- Flag business logic in controllers (should be in models/services)
- All actions must use strong parameters via private `*_params` methods
  - `params.require(:model).permit(:field1, :field2)`
  - Nested: `params.require(:article).permit(:title, comments_attributes: [:body])`
  - Arrays: `params.require(:article).permit(tag_ids: [])`
  - Never use `params.permit!` (permits everything)
- Controllers should follow REST conventions
- CRUD action order: `index`, `show`, `new`, `create`, `edit`, `update`, `destroy`
- Flag controllers with >7 actions (standard REST + extras)
- Share no more than 2 instance variables between controller and view
- Use `before_action` to DRY up common setup
- `rescue_from` for consistent error handling
- Never render/redirect twice in same action (double render error)

### Model Checks
> Sources: [Active Record Validations](https://guides.rubyonrails.org/active_record_validations.html) | [Query Interface](https://guides.rubyonrails.org/active_record_querying.html) | [Migrations](https://guides.rubyonrails.org/active_record_migrations.html) | [Bullet](https://github.com/flyerhzm/bullet)

**Model declaration order** (Rails Style Guide):
1. `extend`/`include`
2. Constants
3. `attr_*` declarations
4. Associations (`belongs_to`, `has_many`, `has_one`)
5. Validations
6. Callbacks
7. Scopes
8. Delegations
9. Class methods
10. Instance methods
11. `private`/`protected` methods

**Validations to check for:**
- `presence`, `uniqueness` (with DB unique index), `format`, `length`, `numericality`, `inclusion`, `exclusion`, `confirmation`, `comparison`
- Prefer `validates :field, presence: true` over `validates_presence_of :field`
- Uniqueness validations must have a corresponding database unique index
- Flag models without any validations

**Query patterns:**
- Use `includes(:association)` for eager loading (N+1 prevention)
- Use `strict_loading` (Rails 6.1+) to catch lazy loading: `has_many :comments, strict_loading: true`
- `exists?` over `count > 0` or `any?` or `present?` for existence checks
- `find_each` (batch_size: 1000) for processing large record sets
- `pluck(:column)` over loading full AR objects when only values needed
- `where("name = ?", input)` or `where(name: input)` — never `where("name = '#{input}'")`
- Scopes must use lambdas: `scope :active, -> { where(active: true) }`
- Use `Time.current` over `Time.now`, `Date.current` over `Date.today`

**Migration patterns:**
- Always use `change` method when possible (auto-reversible)
- `add_index` for all foreign keys and frequently queried columns
- `add_foreign_key` for referential integrity
- Set `null: false` at database level, not just model validations
- Use `add_reference :table, :assoc, foreign_key: true, index: true`
- Never modify existing committed migrations — create new ones
- `remove_column` is only reversible if type is specified as 3rd arg

### Grep Patterns
> Sources: [Rails Security Guide](https://guides.rubyonrails.org/security.html) | [OWASP Top 10](https://owasp.org/Top10/)

- `\.where\(["'].*#\{` — SQL injection via string interpolation
- `find_by_sql\(.*#\{` — SQL injection in raw SQL
- `execute\(` or `connection.execute` — raw SQL execution (audit each use)
- `order\(params\[` — SQL injection via user-controlled ORDER BY
- `Arel\.sql\(.*params` — unsafe Arel with user input
- `params\[:.*\]` without `.permit` — missing strong parameters
- `params\.permit!` — permits all parameters (dangerous)
- `\.html_safe` or `\braw\s` or `<%==` — potential XSS
- `skip_before_action :verify_authenticity_token` — CSRF bypass
- `\.find\(params\[` without scoping to `current_user` — potential IDOR
- `send\(params\[` or `public_send\(params\[` — arbitrary method execution
- `Kernel\.open\(` — command injection if input starts with `|`
- `system\(["'].*#\{` — command injection via interpolation
- `eval\(` or `instance_eval` or `class_eval` with user input — code injection
- `Marshal\.load\(` or `YAML\.load\(` — unsafe deserialization (RCE risk)
- `rand\(` or `Random\.new` — use `SecureRandom` instead for security-sensitive values
- `/\^.*\$/` in validations — use `\A` and `\z` for string boundaries (not `^`/`$`)
- `update_columns` — bypasses validations AND callbacks
- `update_attribute\b` — bypasses validations

## Anti-Patterns to Flag
> Sources: [Sandi Metz's Rules](https://thoughtbot.com/blog/sandi-metz-rules-for-developers) | [Ruby Style Guide](https://rubystyle.guide)

- **God Objects**: classes >100 lines (Sandi Metz) or >200 lines or >20 methods
- **Fat Controllers**: business logic in controller actions instead of models/services
- **Callback Hell**: models with >5 callbacks; complex logic in callbacks instead of service objects
- **Feature Envy**: methods using another object's data more than their own
- **Missing Indexes**: foreign keys and frequently queried columns without indexes
- **N+1 Queries**: `.all` followed by association access without `.includes`
- **Ruby in Views**: loading all records to filter in Ruby instead of DB (`all.select { |r| r.active? }` vs `where(active: true)`)
- **Unsafe Finders**: `Post.find(params[:id])` without scoping to `current_user`

## Design Patterns to Check For
> Sources: [Thoughtbot Guides](https://github.com/thoughtbot/guides) | [Rails Style Guide](https://rails.rubystyle.guide)

- **Service Objects** (`app/services/`): complex operations extracted from controllers
- **Query Objects** (`app/queries/`): complex database queries
- **Form Objects** (`app/forms/`): complex form handling with multiple models
- **Presenters/Decorators**: view logic extracted from models
- **Background Jobs**: long-running tasks using Sidekiq/Resque/DelayedJob
- **Concerns**: shared behavior extracted via `ActiveSupport::Concern`
- **Custom Validators**: reusable validation logic via `ActiveModel::EachValidator`

## Testing Standards
> Sources: [Rails Testing Guide](https://guides.rubyonrails.org/testing.html) | [RSpec Style Guide](https://rspec.rubystyle.guide) | [Better Specs](https://www.betterspecs.org)

- Target: 80% minimum coverage

### What to Test by Type
- **Model tests** (`spec/models/` or `test/models/`): validations, associations, scopes, custom methods, callbacks
- **Request/controller tests** (`spec/requests/`): all actions, response status, redirects, auth, edge cases
- **Integration tests** (`test/integration/`): multi-request user workflows
- **System tests** (`test/system/` or `spec/system/`): browser-driven tests with Capybara, JS interactions
- **Job tests** (`spec/jobs/`): job behavior, enqueue/perform
- **Mailer tests** (`spec/mailers/`): recipients, subject, body

### RSpec Conventions
- `describe '.class_method'` (dot prefix), `describe '#instance_method'` (hash prefix)
- `context` blocks start with `when`, `with`, or `without`
- `it` descriptions: concise, start with verb, no "should"
- Use `let` (lazy) over instance variables; `let!` for eager evaluation
- Use `described_class` instead of hardcoding class name
- Use `instance_double('ClassName')` for verified doubles
- Prefer `expect` syntax, never `should`
- One expectation per `it` block (use `aggregate_failures` for related assertions)
- Use `build` over `create` when possible for speed; `build_stubbed` for fastest
- Prefer factories (FactoryBot) over fixtures
- Don't test Rails itself — test your business logic
- Don't test private methods directly
- Use `shared_examples` for shared behavior
- Avoid `any_instance_of` — it's a code smell

### Test Anti-Patterns to Flag
- Brittle tests depending on implementation details
- Missing edge cases and negative tests
- No integration/system tests
- Mocking what you don't own (wrap third-party APIs instead)
- `sleep` in tests instead of proper waiting mechanisms
- Loading all records in test setup when not needed

## Security & Performance Checklists

See `security-checklist.md` for detailed security patterns and grep searches.
