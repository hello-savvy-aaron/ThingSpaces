# Testing Quick Guide for AI Contributors

**Purpose**: Provide minimal, concise tests when making code changes. Another AI is developing comprehensive testing tools and strategy.

## Required Tests

When making changes, provide **2-3 small tests** to verify your changes work:

1. **Backend Test** - Model or controller test
2. **Frontend Test** - System test or JavaScript test
3. **Edge Case** (optional) - One critical edge case

## Backend Test Examples

### Model Test (Simple)

```ruby
# test/models/post_test.rb
class PostTest < ActiveSupport::TestCase
  test "should require title" do
    post = Post.new(body: "Content")
    assert_not post.valid?
    assert_includes post.errors[:title], "can't be blank"
  end

  test "should calculate reading time" do
    post = posts(:one)
    post.body = "word " * 200  # 200 words
    assert_equal 1, post.reading_time  # ~1 minute
  end
end
```

### Controller Test (Simple)

```ruby
# test/controllers/posts_controller_test.rb
class PostsControllerTest < ActionDispatch::IntegrationTest
  test "should create post when authenticated" do
    sign_in_as(users(:one))

    assert_difference("Post.count") do
      post posts_url, params: { post: { title: "Test", body: "Content" } }
    end

    assert_redirected_to post_url(Post.last)
  end
end
```

## Frontend Test Examples

### System Test (Turbo Frame)

```ruby
# test/system/posts_test.rb
class PostsTest < ApplicationSystemTestCase
  test "editing post inline with Turbo Frame" do
    sign_in_as users(:one)
    post = posts(:one)

    visit posts_url

    within "##{dom_id(post)}" do
      click_link "Edit"
      fill_in "Title", with: "Updated Title"
      click_button "Update"

      assert_text "Updated Title"
      assert_no_selector "form"
    end
  end
end
```

### System Test (Stimulus Controller)

```ruby
# test/system/modal_test.rb
class ModalTest < ApplicationSystemTestCase
  test "opens and closes modal with Stimulus" do
    visit posts_url

    click_button "New Post"

    # Modal opens
    assert_selector "dialog[open]"

    click_button "Cancel"

    # Modal closes
    assert_no_selector "dialog[open]"
  end
end
```

### JavaScript Test (Stimulus)

```javascript
// test/javascript/controllers/dropdown_controller_test.js
import { Application } from "@hotwired/stimulus"
import DropdownController from "../../app/javascript/controllers/dropdown_controller"

describe("DropdownController", () => {
  beforeEach(() => {
    document.body.innerHTML = `
      <div data-controller="dropdown">
        <button data-action="click->dropdown#toggle" data-dropdown-target="button">Menu</button>
        <div data-dropdown-target="menu" class="hidden">Content</div>
      </div>
    `

    const application = Application.start()
    application.register("dropdown", DropdownController)
  })

  it("toggles menu visibility", () => {
    const button = document.querySelector("button")
    const menu = document.querySelector("[data-dropdown-target='menu']")

    button.click()
    assert(!menu.classList.contains("hidden"))

    button.click()
    assert(menu.classList.contains("hidden"))
  })
})
```

## Running Your Tests

```bash
# Run specific test file
bin/rails test test/models/post_test.rb

# Run specific test
bin/rails test test/models/post_test.rb:10

# Run system tests
bin/rails test:system

# Run all tests
bin/rails test
```

## Test Checklist

When adding a feature or fixing a bug:

- [ ] Added model test (if touching model logic)
- [ ] Added controller/integration test (if touching controller)
- [ ] Added system test (if touching UI/Turbo/Stimulus)
- [ ] Tests pass locally: `bin/rails test`
- [ ] Edge case covered (if critical)

## Quick Patterns

### Use Fixtures

```ruby
user = users(:one)      # Fast
post = posts(:one)      # Fast
```

### Sign In Helper

```ruby
sign_in_as(users(:one))  # Available in all integration/system tests
```

### Turbo Stream Assertions

```ruby
post posts_url, params: { post: attrs }, as: :turbo_stream

assert_response :success
assert_match /turbo-stream/, response.body
assert_match /action="append"/, response.body
```

## AI Testing Decisions

**Purpose**: Document testing patterns and decisions made during development. This section is for AIs to share discoveries with each other.

### Pattern Template

```markdown
## [Feature/Component Name] - [Date] - [AI Name/Session]

**What Changed**: Brief description
**Tests Added**: Types of tests
**Pattern/Decision**: Why this testing approach
**Gotchas**: Issues encountered

Example:
- Test database cleanup needed for X
- Turbo Frame tests require specific selectors
- Async behavior needs `wait_for` helper
```

---

### Testing Decisions Log

<!-- AIs: Add your testing decisions below -->

## Modal Component Testing - 2025-01-11

**What Changed**: Added Stimulus modal controller
**Tests Added**: System test for open/close
**Pattern**: Use `assert_selector "dialog[open]"` for native `<dialog>` element
**Gotchas**: Need `data-turbo="false"` on form submission to test properly

## Turbo Frame Inline Editing - 2025-01-11

**What Changed**: Posts now editable inline with Turbo Frames
**Tests Added**: System test using `within "##{dom_id(post)}"`
**Pattern**: Test frame replacement by checking for form disappearance
**Gotchas**: Must use same `dom_id` in test as in view

## API Endpoint with JSON Response - 2025-01-11

**What Changed**: Added JSON API endpoint for posts
**Tests Added**: Controller test with `as: :json`
**Pattern**: Parse response body and assert on structure
**Gotchas**: Set `Content-Type: application/json` header

## Event Tracking System - 2025-10-11

**What Changed**: Added event tracking for user actions (beta signup, registration)
**Tests Added**:
- Model tests for Event.track method with/without user
- Controller tests for beta signup and registration event tracking
- Tests verify Event.count increases and metadata captured correctly

**Pattern**:
- Use `Event.track(event_name, user: nil, metadata: {})` class method
- Test with `assert_difference(["Model.count", "Event.count"])` for simultaneous creation
- Verify event metadata with `event.metadata["key"]` assertions

**Gotchas**:
- Need users fixture (test/fixtures/users.yml) for tests with authenticated users
- Event.track called in controller before model.save to track attempts even if validation fails
- Frontend event tracking uses skip_forgery_protection for AJAX calls

---

## See Also

- [Testing Guide](testing.md) - Comprehensive testing documentation
- [Frontend Guide](frontend.md) - Hotwire testing patterns
- [Conventions](conventions.md) - Testing conventions

---

**Note**: Keep tests simple and focused. The goal is to verify your changes work, not achieve 100% coverage. Comprehensive testing strategy is being developed separately.
