# Ruby & Rails Coding Standards Reference

This document provides detailed standards for auditing Ruby on Rails applications.

## Ruby Style Guide (Based on Community Standards)

### Naming Conventions

```ruby
# GOOD
class UserAccount
  ADMIN_ROLE = 'admin'

  def calculate_total_price
    base_price = 100
  end
end

# BAD
class userAccount  # Wrong: Should be CamelCase
  Admin_Role = 'admin'  # Wrong: Should be SCREAMING_SNAKE_CASE

  def CalculateTotalPrice  # Wrong: Should be snake_case
    BasePrice = 100  # Wrong: Should be snake_case
  end
end
```

### Method & Class Length

```ruby
# GOOD - Short, focused method
def create_user(params)
  User.create(params)
end

# BAD - Method doing too much (>10 lines is a smell)
def create_user_and_send_email_and_log_and_update_cache(params)
  user = User.new(params)
  user.save
  # ... 20+ lines of various operations
end
```

### String Literals

```ruby
# GOOD
name = 'John'
greeting = "Hello, #{name}"  # Interpolation needs double quotes

# BAD
name = "John"  # Unnecessary double quotes
```

### Hash Syntax

```ruby
# GOOD - Modern Ruby hash syntax
user = { name: 'John', age: 30 }

# BAD - Old hash rocket syntax (unless needed)
user = { :name => 'John', :age => 30 }
```

## Rails Best Practices

### Controller Patterns

```ruby
# GOOD - Skinny controller
class UsersController < ApplicationController
  def create
    @user = User.create(user_params)

    if @user.persisted?
      redirect_to @user
    else
      render :new
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email)
  end
end

# BAD - Fat controller
class UsersController < ApplicationController
  def create
    # Business logic in controller
    @user = User.new(params[:user])  # No strong parameters!
    @user.email = params[:user][:email].downcase.strip

    if @user.email.present? && @user.email.include?('@')
      # Email validation in controller
      @user.save
      # Send email directly from controller
      UserMailer.welcome_email(@user).deliver_now
      # Update cache in controller
      Rails.cache.write("user_#{@user.id}", @user)
      redirect_to @user
    else
      render :new
    end
  end
end
```

### Model Patterns

```ruby
# GOOD - Model with validations and business logic
class User < ApplicationRecord
  has_many :posts

  validates :email, presence: true, uniqueness: true
  validates :name, presence: true

  before_save :normalize_email

  scope :active, -> { where(active: true) }

  def full_name
    "#{first_name} #{last_name}"
  end

  private

  def normalize_email
    self.email = email.downcase.strip
  end
end

# BAD - Anemic model
class User < ApplicationRecord
  # No validations
  # No business logic
  # Everything done in controllers
end
```

### Service Object Pattern

```ruby
# GOOD - Complex logic in service object
class UserRegistrationService
  def initialize(user_params)
    @user_params = user_params
  end

  def call
    user = User.create(@user_params)
    return failure(user.errors) unless user.persisted?

    send_welcome_email(user)
    update_analytics(user)

    success(user)
  end

  private

  def send_welcome_email(user)
    UserMailer.welcome_email(user).deliver_later
  end

  def update_analytics(user)
    Analytics.track('user_registered', user.id)
  end

  def success(user)
    OpenStruct.new(success?: true, user: user)
  end

  def failure(errors)
    OpenStruct.new(success?: false, errors: errors)
  end
end

# Usage in controller
def create
  result = UserRegistrationService.new(user_params).call

  if result.success?
    redirect_to result.user
  else
    @errors = result.errors
    render :new
  end
end
```

### Query Objects

```ruby
# GOOD - Complex queries in query objects
class ActiveUsersQuery
  def initialize(relation = User.all)
    @relation = relation
  end

  def call
    @relation
      .where(active: true)
      .where('last_login_at > ?', 30.days.ago)
      .includes(:posts)
      .order(created_at: :desc)
  end
end

# Usage
ActiveUsersQuery.new.call
ActiveUsersQuery.new(User.where(admin: true)).call
```

### N+1 Query Prevention

```ruby
# GOOD - Eager loading
def index
  @users = User.includes(:posts).all
end

# BAD - N+1 query
def index
  @users = User.all  # 1 query
  # In view: @users.each { |u| u.posts.count }  # N queries!
end
```

## Common Anti-Patterns to Flag

### 1. God Objects
Classes with >200 lines or >20 methods

### 2. Long Parameter Lists
Methods with >3 parameters (consider using hash or object)

### 3. Feature Envy
Methods that use another object's data more than their own

### 4. Callback Hell
Models with >5 callbacks or callbacks that do too much

```ruby
# BAD
class User < ApplicationRecord
  before_validation :set_default_role
  before_save :normalize_email
  after_save :clear_cache
  after_save :send_notification
  after_save :update_search_index
  after_commit :log_activity
  # Too many callbacks!
end
```

### 5. Missing Indexes

```ruby
# GOOD - Migration with indexes
class CreateUsers < ActiveRecord::Migration[7.0]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.references :company, foreign_key: true, index: true

      t.timestamps
    end

    add_index :users, :email, unique: true
  end
end
```

### 6. Direct Rendering in Controllers

```ruby
# BAD
def show
  render json: {
    id: @user.id,
    name: @user.name,
    email: @user.email
    # Serialization logic in controller
  }
end

# GOOD - Use serializer
def show
  render json: UserSerializer.new(@user)
end
```

## Testing Standards

### Model Tests

```ruby
# GOOD - Comprehensive model tests
RSpec.describe User, type: :model do
  describe 'associations' do
    it { should have_many(:posts) }
  end

  describe 'validations' do
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email) }
  end

  describe '#full_name' do
    it 'returns first and last name' do
      user = User.new(first_name: 'John', last_name: 'Doe')
      expect(user.full_name).to eq('John Doe')
    end
  end
end
```

### Controller Tests

```ruby
# GOOD - Test all actions and edge cases
RSpec.describe UsersController, type: :controller do
  describe 'POST #create' do
    context 'with valid parameters' do
      it 'creates a new user' do
        expect {
          post :create, params: { user: valid_attributes }
        }.to change(User, :count).by(1)
      end

      it 'redirects to the created user' do
        post :create, params: { user: valid_attributes }
        expect(response).to redirect_to(User.last)
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new user' do
        expect {
          post :create, params: { user: invalid_attributes }
        }.not_to change(User, :count)
      end

      it 'renders the new template' do
        post :create, params: { user: invalid_attributes }
        expect(response).to render_template(:new)
      end
    end
  end
end
```

## Security Checklist

- [ ] All controller actions use strong parameters
- [ ] Authentication required for protected actions
- [ ] Authorization checks on all sensitive operations
- [ ] No SQL injection vulnerabilities (no raw SQL with user input)
- [ ] No XSS vulnerabilities (proper escaping)
- [ ] CSRF protection enabled
- [ ] Secure session configuration
- [ ] No secrets in version control
- [ ] Dependencies up to date (no known vulnerabilities)
- [ ] Security headers configured
- [ ] Rate limiting on API endpoints
- [ ] Input validation on all user input

## Performance Checklist

- [ ] Database queries optimized (no N+1)
- [ ] Appropriate database indexes
- [ ] Caching implemented where beneficial
- [ ] Background jobs for long-running tasks
- [ ] Asset pipeline optimized
- [ ] Database connection pool configured
- [ ] Memory usage monitored
- [ ] Eager loading for associations
