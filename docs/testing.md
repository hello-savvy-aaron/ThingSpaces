# Testing Guide

## Overview

ThingSpaces uses Rails' built-in testing framework (Minitest) with a focus on comprehensive coverage and fast execution.

### Test Types

1. **Unit Tests**: Models, helpers, mailers
2. **Integration Tests**: Controllers, requests
3. **System Tests**: Full browser automation (Capybara + Selenium)
4. **Component Tests**: ViewComponents (if using)

## Running Tests

```bash
# Run all tests (parallel by default)
bin/rails test

# Run specific test type
bin/rails test:models
bin/rails test:controllers
bin/rails test:system

# Run specific file
bin/rails test test/models/user_test.rb

# Run specific test
bin/rails test test/models/user_test.rb:10

# Run tests matching pattern
bin/rails test test/models/*_test.rb

# Disable parallelization
bin/rails test --no-parallel

# Run with specific seed (for reproducibility)
bin/rails test --seed 12345
```

## Test Structure

### Basic Test Template

```ruby
require "test_helper"

class UserTest < ActiveSupport::TestCase
  # Setup runs before each test
  setup do
    @user = users(:one)
  end

  # Teardown runs after each test
  teardown do
    # Clean up if needed
  end

  test "should be valid with valid attributes" do
    assert @user.valid?
  end

  test "should require email address" do
    @user.email_address = nil
    assert_not @user.valid?
    assert_includes @user.errors[:email_address], "can't be blank"
  end
end
```

## Model Testing

### Validation Tests

```ruby
# test/models/user_test.rb
class UserTest < ActiveSupport::TestCase
  test "should require email address" do
    user = User.new(password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "can't be blank"
  end

  test "should require unique email address" do
    existing = users(:one)
    user = User.new(
      email_address: existing.email_address,
      password: "password123"
    )
    assert_not user.valid?
    assert_includes user.errors[:email_address], "has already been taken"
  end

  test "should require valid email format" do
    user = User.new(email_address: "invalid", password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "is invalid"
  end

  test "should require password with minimum length" do
    user = User.new(email_address: "test@example.com", password: "short")
    assert_not user.valid?
    assert_includes user.errors[:password], "is too short"
  end
end
```

### Association Tests

```ruby
class PostTest < ActiveSupport::TestCase
  test "should belong to user" do
    post = posts(:one)
    assert_instance_of User, post.user
  end

  test "should have many comments" do
    post = posts(:one)
    assert_respond_to post, :comments
    assert_instance_of Comment, post.comments.first
  end

  test "should destroy associated comments" do
    post = posts(:one)
    comment_ids = post.comments.pluck(:id)

    post.destroy

    comment_ids.each do |id|
      assert_nil Comment.find_by(id: id)
    end
  end
end
```

### Method Tests

```ruby
class PostTest < ActiveSupport::TestCase
  test "should return published posts" do
    published = Post.published

    assert_equal 2, published.count
    assert published.all?(&:published?)
  end

  test "should format title for URL" do
    post = posts(:one)
    assert_equal "hello-world", post.slug
  end

  test "should calculate reading time" do
    post = posts(:one)
    post.body = "word " * 500  # 500 words

    assert_equal 3, post.reading_time  # ~2-3 minutes
  end
end
```

## Controller Testing

### Basic Controller Tests

```ruby
# test/controllers/posts_controller_test.rb
class PostsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @post = posts(:one)
    @user = users(:one)
  end

  test "should get index" do
    get posts_url
    assert_response :success
    assert_select "h1", "Posts"
  end

  test "should show post" do
    get post_url(@post)
    assert_response :success
    assert_select "h2", @post.title
  end

  test "should require authentication for new" do
    get new_post_url
    assert_redirected_to sign_in_url
  end

  test "authenticated users can create posts" do
    sign_in_as(@user)

    assert_difference("Post.count") do
      post posts_url, params: {
        post: {
          title: "New Post",
          body: "Post content"
        }
      }
    end

    assert_redirected_to post_url(Post.last)
  end
end
```

### Testing Turbo Frames

```ruby
test "should render frame when requested" do
  get edit_post_url(@post), headers: { "Turbo-Frame" => "post_#{@post.id}" }

  assert_response :success
  assert_select "turbo-frame[id=?]", "post_#{@post.id}"
end
```

### Testing Turbo Streams

```ruby
test "should respond with turbo stream on create" do
  sign_in_as(@user)

  post posts_url, params: { post: { title: "Test", body: "Content" } }, as: :turbo_stream

  assert_response :success
  assert_match /turbo-stream/, response.body
  assert_match /action="append"/, response.body
end
```

### Testing JSON APIs

```ruby
test "should return posts as JSON" do
  get posts_url, as: :json

  assert_response :success
  assert_equal "application/json", response.content_type

  json = JSON.parse(response.body)
  assert_equal 2, json.length
  assert_equal "Hello World", json.first["title"]
end
```

## System Testing (Browser Tests)

### Basic System Tests

```ruby
# test/system/authentication_test.rb
class AuthenticationTest < ApplicationSystemTestCase
  test "signing up with email" do
    visit sign_up_url

    fill_in "Email", with: "test@example.com"
    fill_in "Password", with: "password123"
    fill_in "Password confirmation", with: "password123"

    click_button "Sign Up"

    assert_text "Signed up successfully"
    assert_current_path root_path
  end

  test "signing in with email" do
    user = users(:one)

    visit sign_in_url

    fill_in "Email", with: user.email_address
    fill_in "Password", with: "password"  # Fixture password

    click_button "Sign In"

    assert_text "Signed in successfully"
    assert_selector "a", text: "Sign Out"
  end
end
```

### Testing Turbo Interactions

```ruby
class PostsTest < ApplicationSystemTestCase
  test "creating a post with Turbo" do
    sign_in_as users(:one)

    visit posts_url
    click_link "New Post"

    # Turbo Frame should load form
    assert_selector "turbo-frame#new_post"

    fill_in "Title", with: "Test Post"
    fill_in "Body", with: "Test content"

    click_button "Create Post"

    # Post should appear in list without page reload
    assert_text "Test Post"
    assert_no_selector "turbo-frame#new_post"
  end

  test "editing post inline with Turbo Frame" do
    sign_in_as users(:one)
    post = posts(:one)

    visit posts_url

    within "##{dom_id(post)}" do
      click_link "Edit"

      # Form loads in frame
      fill_in "Title", with: "Updated Title"
      click_button "Update Post"

      # Frame updates without page reload
      assert_text "Updated Title"
      assert_no_selector "form"
    end
  end
end
```

### Testing JavaScript Interactions

```ruby
test "opening modal with Stimulus" do
  visit posts_url

  click_button "New Post"

  # Modal should appear
  assert_selector "dialog[open]"
  assert_text "Create New Post"

  # Close modal
  click_button "Cancel"

  # Modal should close
  assert_no_selector "dialog[open]"
end

test "dropdown opens and closes" do
  visit posts_url

  # Click dropdown trigger
  find("[data-controller='dropdown']").click

  # Menu should appear
  assert_selector ".dropdown-menu:not(.hidden)"

  # Click outside to close
  find("body").click

  # Menu should hide
  assert_selector ".dropdown-menu.hidden"
end
```

### Screenshot on Failure

```ruby
class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome

  # Automatically take screenshot on failure
  def after_teardown
    super
    if failure = self.failures.first
      take_screenshot if failure
    end
  end
end
```

### Custom Capybara Matchers

```ruby
# test/test_helper.rb
module CustomCapybaraMatchers
  def assert_flash(message, type: :notice)
    assert_selector ".flash-#{type}", text: message
  end

  def assert_modal_open
    assert_selector "dialog[open]"
  end

  def assert_modal_closed
    assert_no_selector "dialog[open]"
  end
end

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  include CustomCapybaraMatchers
end
```

## Fixtures

### Basic Fixtures

```yaml
# test/fixtures/users.yml
one:
  email_address: user1@example.com
  password_digest: <%= BCrypt::Password.create("password") %>
  created_at: <%= 1.day.ago %>

two:
  email_address: user2@example.com
  password_digest: <%= BCrypt::Password.create("password") %>
  created_at: <%= 2.days.ago %>
```

### Associations in Fixtures

```yaml
# test/fixtures/posts.yml
hello_world:
  user: one  # References users(:one)
  title: "Hello World"
  body: "First post"
  published: true
  created_at: <%= 1.day.ago %>

draft:
  user: one
  title: "Draft Post"
  body: "Unpublished"
  published: false
  created_at: <%= 1.hour.ago %>
```

### Using Fixtures in Tests

```ruby
test "user has posts" do
  user = users(:one)
  post = posts(:hello_world)

  assert_includes user.posts, post
end
```

## Test Helpers

### Authentication Helper

```ruby
# test/test_helper.rb
module AuthenticationHelpers
  def sign_in_as(user)
    post session_url, params: {
      email_address: user.email_address,
      password: "password"  # Fixture password
    }
  end

  def sign_out
    delete session_url
  end
end

class ActionDispatch::IntegrationTest
  include AuthenticationHelpers
end

class ApplicationSystemTestCase
  include AuthenticationHelpers
end
```

### Custom Assertions

```ruby
# test/test_helper.rb
module CustomAssertions
  def assert_redirected_with_flash(path, message, type: :notice)
    assert_redirected_to path
    follow_redirect!
    assert_equal message, flash[type]
  end

  def assert_validates(model, attribute)
    model.valid?
    assert_empty model.errors[attribute]
  end

  def assert_does_not_validate(model, attribute, message = nil)
    model.valid?
    assert_not_empty model.errors[attribute]
    assert_includes model.errors[attribute], message if message
  end
end

class ActiveSupport::TestCase
  include CustomAssertions
end
```

## Mocking and Stubbing

### Mocking External Services

```ruby
test "sends welcome email on sign up" do
  # Mock mailer
  assert_enqueued_emails 1 do
    User.create(email_address: "test@example.com", password: "password123")
  end
end

test "handles API failure gracefully" do
  # Stub external API
  WeatherAPI.stub :fetch, -> { raise WeatherAPI::Error } do
    get weather_url

    assert_response :success
    assert_text "Weather data unavailable"
  end
end
```

### Time Travel

```ruby
test "expires sessions after 30 days" do
  session = sessions(:one)

  travel 31.days do
    assert_not session.active?
  end
end

test "shows upcoming events" do
  travel_to Time.zone.local(2024, 1, 1, 12, 0, 0) do
    events = Event.upcoming

    assert_equal 3, events.count
  end
end
```

## Performance Testing

### Benchmarking

```ruby
test "index page loads efficiently" do
  user = users(:one)
  sign_in_as(user)

  assert_performs_queries 5, maximum: 10 do
    get posts_url
  end
end

test "N+1 query prevention" do
  # Should load posts and users in 2 queries, not N+1
  assert_queries 2 do
    posts = Post.includes(:user).limit(10)
    posts.each { |p| p.user.name }  # No additional queries
  end
end
```

## Coverage

### Measuring Coverage

```ruby
# Add to Gemfile
gem 'simplecov', require: false, group: :test

# test/test_helper.rb
require 'simplecov'
SimpleCov.start 'rails' do
  add_filter '/bin/'
  add_filter '/db/'
  add_filter '/spec/'
  add_filter '/test/'

  add_group 'Controllers', 'app/controllers'
  add_group 'Models', 'app/models'
  add_group 'Helpers', 'app/helpers'
  add_group 'Mailers', 'app/mailers'
  add_group 'Jobs', 'app/jobs'
end
```

**Run tests and view coverage**:

```bash
bin/rails test
open coverage/index.html
```

## CI/CD Integration

### GitHub Actions Example

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest

    services:
      postgres:
        image: postgres:15
        env:
          POSTGRES_PASSWORD: postgres
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5

    steps:
      - uses: actions/checkout@v4

      - name: Set up Ruby
        uses: ruby/setup-ruby@v1
        with:
          bundler-cache: true

      - name: Set up Node
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'

      - name: Install dependencies
        run: |
          bundle install
          npm install

      - name: Setup database
        env:
          DATABASE_URL: postgres://postgres:postgres@localhost:5432/test
        run: |
          bin/rails db:create
          bin/rails db:schema:load

      - name: Run tests
        env:
          DATABASE_URL: postgres://postgres:postgres@localhost:5432/test
        run: bin/rails test

      - name: Run system tests
        env:
          DATABASE_URL: postgres://postgres:postgres@localhost:5432/test
        run: bin/rails test:system

      - name: Upload screenshots
        if: failure()
        uses: actions/upload-artifact@v4
        with:
          name: screenshots
          path: tmp/screenshots/
```

## Best Practices

### Testing Pyramid

Focus on fast, comprehensive unit tests:

```
         /\
        /  \   Few System Tests (slow, broad coverage)
       /____\
      /      \  More Integration Tests (medium speed)
     /________\
    /          \ Many Unit Tests (fast, focused)
   /____________\
```

### Test Organization

```ruby
class PostTest < ActiveSupport::TestCase
  # Group related tests
  test "validations" do
    # ... multiple validation assertions
  end

  # Use descriptive names
  test "should not allow duplicate titles within same user" do
    # ...
  end

  # Test one thing per test
  test "should publish post" do
    # Don't also test unpublish here
  end
end
```

### Avoid Test Interdependence

```ruby
# BAD: Tests depend on execution order
test "creates post" do
  @post = Post.create(title: "Test")
end

test "updates post" do
  @post.update(title: "Updated")  # Depends on previous test
end

# GOOD: Each test is independent
test "creates post" do
  post = Post.create(title: "Test")
  assert post.persisted?
end

test "updates post" do
  post = posts(:one)  # Use fixture
  post.update(title: "Updated")
  assert_equal "Updated", post.title
end
```

### Test Data

- **Use fixtures** for stable, reusable test data
- **Build in tests** for variations and edge cases
- **Keep fixtures simple** and focused
- **Don't over-DRY** tests if it hurts readability

### Testing Tips

1. **Test behavior, not implementation**
2. **Write failing test first** (TDD)
3. **Keep tests fast** (< 1 second per test)
4. **Test edge cases** and error conditions
5. **Don't test Rails** (associations, validations work)
6. **Mock external services** to avoid flakiness
7. **Use system tests sparingly** (they're slow)
8. **Test authentication flows** thoroughly
9. **Test security features** (authorization, CSRF, etc.)
10. **Run tests before committing**

## See Also

- [Development Workflow](development.md) - Running tests locally
- [Conventions](conventions.md) - Testing conventions
- [Authentication](authentication.md) - Testing auth flows
