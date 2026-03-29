# Ruby & Rails Coding Standards Reference

Standards and patterns for auditing Ruby on Rails applications.

## Ruby Style

### Naming Conventions
- Classes/modules: CamelCase (`UserAccount`)
- Methods/variables/files: snake_case (`calculate_total_price`)
- Constants: SCREAMING_SNAKE_CASE (`ADMIN_ROLE`)

### Thresholds

| Metric | Good | Flag | Investigate |
|--------|------|------|-------------|
| Method length | <10 lines | 10-20 | >20 |
| Class length | <100 lines | 100-200 | >200 |
| Methods per class | <15 | 15-20 | >20 |
| Method parameters | 1-3 | 4-5 | >5 |
| Callbacks per model | 0-2 | 3-5 | >5 |

### Style Checks
- 2-space indentation (not tabs)
- Max 120 character line length
- Single quotes unless interpolation needed
- Modern hash syntax `key: value` (not `:key => value`)
- `{}` for single-line blocks, `do...end` for multi-line

## Rails Patterns

### Controller Checks
- Flag business logic in controllers (should be in models/services)
- All actions should use strong parameters
- Controllers should follow REST conventions
- Flag controllers with too many actions (>7 standard REST + extras)

### Model Checks
- Flag models without validations
- Flag direct database queries in views
- Check for proper eager loading (`.includes` for associations)
- Flag N+1 query patterns: `.all` followed by association access
- Check for reversible migrations with proper indexes

### Grep Patterns
- `\.where\(["'].*#\{` — SQL injection via string interpolation
- `params\[:.*\]` without `.permit` — missing strong parameters
- `\.html_safe` or `\braw\s` or `<%==` — potential XSS
- `skip_before_action :verify_authenticity_token` — CSRF bypass
- `\.find\(params\[` without scoping — potential IDOR

## Anti-Patterns to Flag

- **God Objects**: classes >200 lines or >20 methods
- **Fat Controllers**: business logic in controller actions
- **Callback Hell**: models with >5 callbacks
- **Feature Envy**: methods using another object's data more than their own
- **Missing Indexes**: foreign keys and frequently queried columns without indexes

## Design Patterns to Check For

- **Service Objects** (`app/services/`): complex operations extracted from controllers
- **Query Objects** (`app/queries/`): complex database queries
- **Form Objects** (`app/forms/`): complex form handling
- **Presenters/Decorators**: view logic extracted from models
- Background jobs for long-running tasks

## Testing Standards

- Target: 80% minimum coverage
- Model tests: validations, associations, scopes, methods
- Controller/request tests: all actions, edge cases, auth
- Integration/system tests: full user flows
- Flag: brittle tests, missing edge cases, no negative tests
- Prefer `getByRole`/semantic queries over `getByTestId`-style lookups
- Check for FactoryBot/fixtures

## Security & Performance Checklists

See `security-checklist.md` for detailed security patterns and grep searches.
