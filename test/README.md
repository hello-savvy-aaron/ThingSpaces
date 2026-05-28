# Testing Guide

Comprehensive testing framework for ThingSpaces using Minitest (Ruby) and Jest (JavaScript).

**CRITICAL**: Test suite MUST run VERY FAST. All configurations optimized for speed.

## Ruby Tests (Minitest)

### Running Tests

```bash
# All tests (parallel execution)
bin/rails test

# Specific test file
bin/rails test test/models/user_test.rb

# Specific test line
bin/rails test test/models/user_test.rb:10

# System tests (E2E)
bin/rails test:system

# With coverage report
COVERAGE=true bin/rails test
```

### Test Structure

```
test/
├── models/              # Unit tests for models
├── controllers/         # Controller tests (if needed)
├── integration/         # Integration tests (request/response)
├── system/             # E2E tests (browser-based)
├── factories/          # FactoryBot factories
├── fixtures/           # Test data (fast)
└── test_helper.rb      # Test configuration
```

### Speed Optimizations

1. **Parallel Execution**: Tests run across all CPU cores
2. **Fixtures First**: Prefer fixtures over factories (10x faster)
3. **FactoryBot**: Use only for complex test data
4. **WebMock**: Blocks external HTTP (prevents slow network calls)
5. **Headless Chrome**: System tests run without UI

### Writing Tests

**Model Test Example**:
```ruby
require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    user = build(:user)
    assert user.valid?
  end

  test "should require email_address" do
    user = build(:user, email_address: nil)
    assert_not user.valid?
    assert_includes user.errors[:email_address], "can't be blank"
  end
end
```

**Integration Test Example**:
```ruby
require "test_helper"

class SessionsTest < ActionDispatch::IntegrationTest
  test "should create session with valid credentials" do
    user = create(:user, email_address: "test@example.com", password: "password123")

    post session_url, params: {
      email_address: "test@example.com",
      password: "password123"
    }

    assert_redirected_to root_url
    assert_not_nil cookies[:session_id]
  end
end
```

**System Test Example**:
```ruby
require "application_system_test_case"

class AuthenticationTest < ApplicationSystemTestCase
  test "user can sign in" do
    user = create(:user, email_address: "user@example.com", password: "password123")

    visit new_session_url
    fill_in "Email address", with: "user@example.com"
    fill_in "Password", with: "password123"
    click_on "Sign in"

    assert_text "Signed in successfully"
  end
end
```

### Available Helpers

**FactoryBot**:
```ruby
create(:user)                          # Persisted user
build(:user)                           # Unpersisted user
create(:user, :with_google_oauth)      # User with Google OAuth
create(:omni_auth_identity, :github)   # GitHub OAuth identity
```

**Shoulda Matchers**:
```ruby
should validate_presence_of(:email_address)
should validate_uniqueness_of(:email_address)
should belong_to(:user)
should have_many(:sessions)
```

**Turbo Helpers**:
```ruby
assert_turbo_stream(action: "append", target: "messages")
within_turbo_frame("modal") { ... }
```

### Code Coverage

- **Minimum**: 80% overall, 70% per file
- **Report**: `coverage/index.html` (after COVERAGE=true bin/rails test)
- **CI Mode**: Text output via simplecov-console

## JavaScript Tests (Jest)

### Running Tests

```bash
# Install dependencies first
yarn install

# All tests
yarn test

# Watch mode (auto-rerun on changes)
yarn test:watch

# With coverage
yarn test --coverage
```

### Test Structure

```
test/javascript/
├── controllers/         # Stimulus controller tests
├── setup.js            # Jest configuration
└── ...
```

### Writing Tests

**Stimulus Controller Test Example**:
```javascript
import { Application } from '@hotwired/stimulus';
import PasswordToggleController from '../../../app/javascript/controllers/password_toggle_controller';

describe('PasswordToggleController', () => {
  let application;
  let container;

  beforeEach(() => {
    application = Application.start();
    application.register('password-toggle', PasswordToggleController);

    container = document.createElement('div');
    container.innerHTML = `
      <div data-controller="password-toggle">
        <input type="password" data-password-toggle-target="input" />
        <button data-action="click->password-toggle#toggle">Toggle</button>
      </div>
    `;
    document.body.appendChild(container);
  });

  afterEach(() => {
    application.stop();
    container.remove();
  });

  test('toggles password visibility', () => {
    const input = container.querySelector('[data-password-toggle-target="input"]');
    const button = container.querySelector('button');

    expect(input.type).toBe('password');
    button.click();
    expect(input.type).toBe('text');
  });
});
```

### Coverage

- **Minimum**: 70% branches, functions, lines, statements
- **Excludes**: application.js, configuration files

## CI/CD Integration

```yaml
# .github/workflows/test.yml example
test:
  runs-on: ubuntu-latest
  steps:
    - uses: actions/checkout@v3
    - name: Ruby tests
      run: bin/rails test
    - name: JavaScript tests
      run: yarn test --ci
```

## Performance Targets

- **Unit tests**: <1s per test
- **Integration tests**: <2s per test
- **System tests**: <5s per test
- **Full suite**: <2 minutes

## Best Practices

1. **Fixtures for speed**: Use fixtures unless you need complex setup
2. **Factories for complexity**: Use FactoryBot for intricate object graphs
3. **One assertion per test**: Keep tests focused and fast
4. **Avoid sleep()**: Use Capybara's implicit waits in system tests
5. **Mock external services**: Always use WebMock for HTTP
6. **Parallel-safe**: No shared state between tests

## Debugging

```ruby
# Pause test execution
binding.break

# Verbose output
bin/rails test -v

# Run single test
bin/rails test test/models/user_test.rb:10

# System test screenshots
# Saved to tmp/screenshots/ on failure
```

## Additional Resources

- **Minitest**: https://github.com/minitest/minitest
- **FactoryBot**: https://github.com/thoughtbot/factory_bot
- **Shoulda Matchers**: https://github.com/thoughtbot/shoulda-matchers
- **Capybara**: https://github.com/teamcapybara/capybara
- **Jest**: https://jestjs.io/
- **Testing Library**: https://testing-library.com/
