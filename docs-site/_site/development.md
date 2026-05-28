# Development Workflow

## Initial Setup

### 1. Clone Repository

```bash
git clone https://github.com/your-org/ThingSpaces.git
cd ThingSpaces
```

### 2. Install Dependencies

```bash
# Run automated setup script
bin/setup

# Or skip auto-starting server
bin/setup --skip-server
```

**What `bin/setup` does**:
1. Installs Ruby gems via Bundler
2. Installs Node packages via npm
3. Creates and migrates database
4. Loads seed data
5. Starts development server (unless --skip-server)

### 3. Configure Environment

**Create `.env` file** (optional, for local overrides):

```bash
# .env
DATABASE_URL=postgresql://localhost/thingspaces_development
REDIS_URL=redis://localhost:6379/0

# OAuth credentials (optional for development)
GOOGLE_CLIENT_ID=your_dev_client_id
GOOGLE_CLIENT_SECRET=your_dev_client_secret
GITHUB_CLIENT_ID=your_dev_client_id
GITHUB_CLIENT_SECRET=your_dev_client_secret
```

**Or use Rails credentials**:

```bash
bin/rails credentials:edit
```

Add:
```yaml
oauth:
  google:
    client_id: xxx
    client_secret: yyy
  github:
    client_id: xxx
    client_secret: yyy
```

## Daily Development

### Starting Server

```bash
# Start all services (Rails + Tailwind watch)
bin/dev

# Or start individually
bin/rails server          # Rails server only
npm run watch            # Tailwind CSS watch mode
```

**Server runs on**: http://localhost:3000

### Making Changes

#### 1. Create Feature Branch

```bash
git checkout -b feature/description
```

#### 2. Write Code

Follow [conventions guide](conventions.md) for coding standards.

#### 3. Run Tests

```bash
bin/rails test                           # All tests
bin/rails test test/models              # Specific directory
bin/rails test test/models/user_test.rb # Specific file
```

#### 4. Commit Changes

```bash
git add .
git commit -m "Add feature description"
```

#### 5. Push and Create PR

```bash
git push origin feature/description
```

Then create pull request on GitHub.

## Common Tasks

### Database Operations

```bash
# Create database
bin/rails db:create

# Run migrations
bin/rails db:migrate

# Rollback last migration
bin/rails db:rollback

# Rollback specific steps
bin/rails db:rollback STEP=2

# Reset database (drop, create, migrate, seed)
bin/rails db:reset

# Check migration status
bin/rails db:migrate:status

# Create new migration
bin/rails generate migration AddFieldToModel field:type
```

### Code Generation

```bash
# Generate model
bin/rails generate model Post title:string body:text user:references

# Generate controller
bin/rails generate controller Posts index show new create edit update destroy

# Generate scaffold (model + controller + views)
bin/rails generate scaffold Post title:string body:text

# Generate migration
bin/rails generate migration AddPublishedToPost published:boolean

# Generate Stimulus controller
bin/rails generate stimulus modal

# Destroy generated files
bin/rails destroy model Post
```

### Running Console

```bash
# Rails console (REPL)
bin/rails console

# Database console
bin/rails dbconsole
```

**Useful console commands**:

```ruby
# Create records
user = User.create(email_address: "test@example.com", password: "password123")

# Query records
User.all
User.find(1)
User.where(email_address: "test@example.com")

# Update records
user.update(name: "New Name")

# Delete records
user.destroy

# Reload schema
reload!

# Find routes
Rails.application.routes.url_helpers.posts_path

# Clear cache
Rails.cache.clear
```

### Asset Management

```bash
# Watch Tailwind CSS (auto-rebuild on change)
npm run watch

# Build Tailwind CSS once
npm run build

# Precompile all assets (for production)
bin/rails assets:precompile

# Clean compiled assets
bin/rails assets:clobber
```

### Background Jobs

```bash
# Start Solid Queue workers (if not running in-process)
bin/jobs

# Check job queue status
bin/rails solid_queue:stats

# Clear failed jobs
bin/rails solid_queue:clear_failed
```

### Code Quality

```bash
# Run Brakeman (security scanner)
bin/brakeman

# Run RuboCop (style checker)
bundle exec rubocop

# Auto-fix RuboCop issues
bundle exec rubocop -a

# Run ERB linter
bundle exec erb_lint --lint-all
```

## Development Tools

### Rails Console Helpers

Add to `~/.irbrc` for better console experience:

```ruby
# ~/.irbrc
require 'irb/completion'
IRB.conf[:AUTO_INDENT] = true
IRB.conf[:SAVE_HISTORY] = 1000
IRB.conf[:EVAL_HISTORY] = 200
```

### Database GUI

**Recommended tools**:
- **Postico** (Mac)
- **pgAdmin** (Cross-platform)
- **DBeaver** (Cross-platform)

**Connection details**:
- Host: localhost
- Port: 5432
- Database: thingspaces_development
- User: your_system_username

### Debugging

#### 1. Using `debugger`

```ruby
# In any Ruby file
def some_method
  debugger  # Execution stops here
  # Use 'next', 'step', 'continue', 'var local', etc.
end
```

#### 2. Using `puts` debugging

```ruby
puts "Value: #{variable.inspect}"
Rails.logger.debug "Debug info: #{variable.inspect}"
```

#### 3. Rails logs

```bash
# Follow development log
tail -f log/development.log

# Search logs
grep "ERROR" log/development.log
```

#### 4. Better Errors Gem

Already included in development. Shows interactive error pages with:
- Full stack trace
- REPL at error line
- Request/session data

### Performance Profiling

```ruby
# In controller action
def index
  result = Benchmark.measure do
    @posts = Post.includes(:user).limit(100)
  end
  Rails.logger.info "Query took: #{result.real} seconds"
end
```

```bash
# Or use rack-mini-profiler (add to Gemfile)
# Shows performance metrics on every page
```

## Troubleshooting

### "Bundler version mismatch"

```bash
gem install bundler
bundle install
```

### "Database does not exist"

```bash
bin/rails db:create
bin/rails db:migrate
```

### "Migrations pending"

```bash
bin/rails db:migrate
```

### "Port 3000 already in use"

```bash
# Find process
lsof -i :3000

# Kill process
kill -9 <PID>
```

### "Yarn packages out of date"

```bash
npm install
```

### "Assets not compiling"

```bash
# Rebuild assets
npm run build

# Or watch for changes
npm run watch
```

### "Redis connection failed"

Solid Queue/Cache use database, not Redis. Check PostgreSQL is running:

```bash
# Mac (Homebrew)
brew services start postgresql

# Linux (systemd)
sudo systemctl start postgresql
```

### "OAuth not working locally"

1. Configure OAuth apps to allow `http://localhost:3000`
2. Set redirect URI: `http://localhost:3000/auth/:provider/callback`
3. Add credentials to `.env` or Rails credentials

### "Turbo not working"

1. Check JavaScript console for errors
2. Verify `application.js` imported correctly
3. Clear browser cache
4. Check for conflicting JavaScript

## Branch Strategy

### Main Branches

- **main**: Production-ready code
- **staging**: Pre-production testing (optional)
- **develop**: Integration branch (optional)

### Feature Branches

```bash
# Create feature branch from main
git checkout main
git pull
git checkout -b feature/user-profile

# Work on feature
git add .
git commit -m "Add user profile page"

# Push and create PR
git push -u origin feature/user-profile
```

### Branch Naming

- **feature/**: New features (`feature/oauth-github`)
- **fix/**: Bug fixes (`fix/login-validation`)
- **refactor/**: Code improvements (`refactor/authentication`)
- **docs/**: Documentation (`docs/setup-guide`)
- **test/**: Test additions (`test/user-model`)

## Commit Conventions

### Commit Message Format

```
Type: Brief description (50 chars max)

Detailed explanation of what changed and why.
Include motivation and context. Reference issues.

Closes #123
```

### Commit Types

- **feat**: New feature
- **fix**: Bug fix
- **refactor**: Code restructuring
- **style**: Formatting, whitespace
- **docs**: Documentation only
- **test**: Adding tests
- **chore**: Maintenance tasks

### Examples

```bash
# Good commits
git commit -m "feat: Add GitHub OAuth authentication"
git commit -m "fix: Resolve session persistence issue"
git commit -m "refactor: Extract authentication logic to concern"

# Bad commits (too vague)
git commit -m "Update code"
git commit -m "Fix bug"
git commit -m "Changes"
```

## Pull Request Workflow

### Before Creating PR

1. ✅ All tests passing
2. ✅ RuboCop checks passing
3. ✅ Brakeman scan clean
4. ✅ Migrations run successfully
5. ✅ Manual testing completed
6. ✅ Branch up to date with main

### PR Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Tests added/updated
- [ ] Manual testing completed
- [ ] Edge cases covered

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No new warnings
```

### Review Process

1. Create PR with clear description
2. Request review from team member
3. Address review comments
4. Ensure CI checks pass
5. Squash and merge to main

## Environment Configuration

### Development

```yaml
# config/environments/development.rb
- Eager loading: disabled
- Asset debugging: enabled
- Cache: memory store
- Mailer: letter_opener
- Logs: stdout
```

### Test

```yaml
# config/environments/test.rb
- Eager loading: disabled
- Asset compilation: disabled
- Cache: null store
- Mailer: test
- Logs: minimal
```

### Production

```yaml
# config/environments/production.rb
- Eager loading: enabled
- Asset compilation: precompiled
- Cache: Solid Cache (database)
- Mailer: SMTP/Sendgrid
- Logs: stdout + log aggregation
```

## Tips and Best Practices

### Speed Up Tests

```ruby
# Use fixtures instead of factories
users(:one)  # Fast

# Parallel tests (default in Rails 8)
bin/rails test  # Runs in parallel

# Run specific tests
bin/rails test test/models/user_test.rb
```

### Speed Up Development

```bash
# Use spring preloader (auto-enabled)
bin/rails test  # Uses spring

# Restart spring if needed
bin/spring stop

# Use Turbo Streams for faster UI updates
# Use fragment caching for expensive views
```

### Keep Dependencies Updated

```bash
# Check for outdated gems
bundle outdated

# Update specific gem
bundle update gem_name

# Update all gems (careful!)
bundle update
```

### Database Best Practices

1. **Always add indexes** for foreign keys and frequently queried columns
2. **Use database constraints** (NOT NULL, UNIQUE, CHECK)
3. **Write reversible migrations** using `change` method
4. **Test rollbacks** after migrating
5. **Add comments** to complex migrations

### Security Checklist

- ✅ Use strong parameters in controllers
- ✅ Add CSRF protection to forms
- ✅ Filter sensitive params from logs
- ✅ Validate and sanitize user input
- ✅ Use `authenticate_by` for timing-safe auth
- ✅ Rate limit sensitive actions
- ✅ Keep dependencies updated
- ✅ Run Brakeman regularly

## See Also

- [Architecture Overview](architecture.md) - System architecture
- [Frontend Guide](frontend.md) - Hotwire development
- [Testing Guide](testing.md) - Writing tests
- [Conventions](conventions.md) - Coding standards
- [Deployment Guide](deployment.md) - Production deployment
