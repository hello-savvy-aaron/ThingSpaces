# Conventions and Patterns

## Project-Specific Conventions

### Critical Rules

1. **Daisy UI Components**: Always extract JavaScript into Stimulus controllers
   - ❌ Never use inline `onclick` or `<script>` tags
   - ✅ Create dedicated controller in `app/javascript/controllers/`
   - ✅ Use `data-controller`, `data-action`, `data-target` attributes

2. **Infrastructure Changes**: Always use Terraform
   - ❌ Never manually configure AWS resources
   - ✅ Define all infrastructure in `terraform/*.tf`
   - ✅ Manage environment variables via Secrets Manager

3. **Environment Variables**: Store in Secrets Manager or Rails credentials
   - ❌ Never commit secrets to version control
   - ✅ Use AWS Secrets Manager for production
   - ✅ Use `.env` locally (gitignored)
   - ✅ Use Rails credentials for development defaults

4. **Scalo Design System**: Follow Scalo template for all UI components
   - ❌ Never create custom components that deviate from Scalo aesthetic
   - ✅ Reference https://scalo.daisyui.com/ for component patterns
   - ✅ Match Scalo's spacing, typography, button styles, and color schemes
   - ✅ Use Scalo's card layouts, form designs, and navigation patterns
   - See [Frontend Guide](frontend.md#design-system-scalo-template) for details

## Naming Conventions

### Models

```ruby
# Singular, CamelCase
class User < ApplicationRecord
end

class OmniAuthIdentity < ApplicationRecord  # Multi-word compound
end

class Post < ApplicationRecord
end
```

### Controllers

```ruby
# Plural, CamelCase
class PostsController < ApplicationController
end

# Namespaced controllers
class Sessions::OmniAuthsController < ApplicationController
end

# API controllers
class Api::V1::PostsController < Api::BaseController
end
```

### Files and Directories

```
app/models/user.rb                        # snake_case
app/models/omni_auth_identity.rb          # snake_case with underscores
app/controllers/posts_controller.rb       # plural_controller
app/controllers/sessions/omni_auths_controller.rb  # namespaced
app/javascript/controllers/modal_controller.js     # snake_case_controller
app/views/posts/index.html.erb            # plural resource
app/views/shared/_header.html.erb         # partials start with _
```

### Database Tables and Columns

```ruby
# Tables: plural, snake_case
create_table :users
create_table :omni_auth_identities
create_table :posts

# Columns: snake_case
t.string :email_address    # NOT :email (project convention)
t.string :first_name
t.timestamps               # creates created_at, updated_at

# Foreign keys: singular_id
t.references :user         # creates user_id
t.references :blog_post    # creates blog_post_id

# Boolean columns: present tense or question form
t.boolean :published       # NOT :is_published
t.boolean :admin           # NOT :is_admin
```

### Routes

```ruby
# RESTful resources (plural)
resources :posts

# Singular resources
resource :session, only: [:new, :create, :destroy]

# Nested resources
resources :posts do
  resources :comments
end

# Namespaced routes
namespace :admin do
  resources :posts
end

# Custom actions
resources :posts do
  member do
    post :publish      # /posts/:id/publish
  end
  collection do
    get :archived      # /posts/archived
  end
end
```

## Code Organization

### Model Structure

```ruby
class User < ApplicationRecord
  # Constants
  ROLE_ADMIN = "admin"
  ROLE_USER = "user"

  # Concerns (alphabetical)
  include Authenticatable
  include Searchable

  # Enums
  enum role: { user: 0, admin: 1 }

  # Associations (alphabetical by type)
  belongs_to :organization
  has_many :posts, dependent: :destroy
  has_many :sessions, dependent: :destroy
  has_many :omni_auth_identities, dependent: :destroy

  # Validations (alphabetical)
  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :password, length: { minimum: 8 }, allow_nil: true

  # Callbacks (chronological order)
  before_validation :normalize_email
  before_create :generate_auth_token
  after_create :send_welcome_email

  # Scopes
  scope :active, -> { where(deactivated_at: nil) }
  scope :admins, -> { where(role: :admin) }

  # Class methods
  def self.from_omniauth(auth_hash)
    # ...
  end

  # Instance methods (public first)
  def full_name
    "#{first_name} #{last_name}"
  end

  def admin?
    role == "admin"
  end

  private

  # Private methods
  def normalize_email
    self.email_address = email_address&.downcase&.strip
  end
end
```

### Controller Structure

```ruby
class PostsController < ApplicationController
  # Filters
  before_action :require_authentication
  before_action :set_post, only: [:show, :edit, :update, :destroy]
  before_action :authorize_post, only: [:edit, :update, :destroy]

  # Actions (RESTful order: index, show, new, create, edit, update, destroy)
  def index
    @posts = Current.user.posts.order(created_at: :desc)
  end

  def show
    # @post set by before_action
  end

  def new
    @post = Post.new
  end

  def create
    @post = Current.user.posts.build(post_params)

    if @post.save
      respond_to do |format|
        format.html { redirect_to @post, notice: "Post created." }
        format.turbo_stream
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    # @post set by before_action
  end

  def update
    if @post.update(post_params)
      redirect_to @post, notice: "Post updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @post.destroy
    redirect_to posts_url, notice: "Post deleted."
  end

  private

  # Private methods (alphabetical)
  def authorize_post
    redirect_to root_path unless @post.user == Current.user
  end

  def post_params
    params.require(:post).permit(:title, :body, :published)
  end

  def set_post
    @post = Post.find(params[:id])
  end
end
```

### View Structure

```erb
<!-- app/views/posts/index.html.erb -->

<%# Page title %>
<% content_for :title, "Posts" %>

<%# Main content %>
<div class="container mx-auto px-4">
  <header class="flex justify-between items-center mb-6">
    <h1 class="text-3xl font-bold">Posts</h1>
    <%= link_to "New Post", new_post_path, class: "btn btn-primary" %>
  </header>

  <div id="posts" class="space-y-4">
    <%= render @posts %>
  </div>
</div>
```

**Partial** (`app/views/posts/_post.html.erb`):

```erb
<%= turbo_frame_tag dom_id(post) do %>
  <article class="card bg-base-100 shadow-xl">
    <div class="card-body">
      <h2 class="card-title"><%= post.title %></h2>
      <p><%= truncate(post.body, length: 200) %></p>

      <div class="card-actions justify-end">
        <%= link_to "Read More", post, class: "btn btn-primary btn-sm" %>
        <% if post.user == Current.user %>
          <%= link_to "Edit", edit_post_path(post), class: "btn btn-sm" %>
        <% end %>
      </div>
    </div>
  </article>
<% end %>
```

## Hotwire Patterns

### Turbo Frame Pattern

**Use for**: Inline editing, modals, lazy-loading sections

```erb
<!-- Index page with editable items -->
<% @posts.each do |post| %>
  <%= turbo_frame_tag dom_id(post) do %>
    <%= render post %>
  <% end %>
<% end %>

<!-- Show page (same frame ID) -->
<%= turbo_frame_tag dom_id(@post) do %>
  <div>
    <h1><%= @post.title %></h1>
    <%= link_to "Edit", edit_post_path(@post) %>
  </div>
<% end %>

<!-- Edit page (same frame ID) -->
<%= turbo_frame_tag dom_id(@post) do %>
  <%= form_with model: @post do |f| %>
    <%= f.text_field :title %>
    <%= f.submit "Save" %>
  <% end %>
<% end %>
```

### Turbo Stream Pattern

**Use for**: Creating, updating, deleting elements; notifications

```ruby
# Controller
def create
  @post = Current.user.posts.build(post_params)

  respond_to do |format|
    if @post.save
      format.turbo_stream  # Renders create.turbo_stream.erb
      format.html { redirect_to @post }
    else
      format.turbo_stream { render turbo_stream: turbo_stream.replace("form", partial: "form") }
      format.html { render :new, status: :unprocessable_entity }
    end
  end
end
```

```erb
<!-- create.turbo_stream.erb -->
<%= turbo_stream.prepend "posts", @post %>
<%= turbo_stream.update "new_post_form", "" %>
<%= turbo_stream.append "flash", partial: "shared/flash", locals: { type: :success, message: "Post created!" } %>
```

### Stimulus Controller Pattern

**File**: `app/javascript/controllers/dropdown_controller.js`

```javascript
import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="dropdown"
export default class extends Controller {
  // Define targets with data-{controller}-target="name"
  static targets = ["menu", "button"]

  // Define CSS classes with data-{controller}-{name}-class="class"
  static classes = ["open"]

  // Define values with data-{controller}-{name}-value="value"
  static values = {
    open: Boolean
  }

  connect() {
    // Called when controller connects to DOM
    this.closeOnOutsideClick = this.closeOnOutsideClick.bind(this)
  }

  disconnect() {
    // Called when controller disconnects from DOM
    document.removeEventListener("click", this.closeOnOutsideClick)
  }

  toggle(event) {
    event.stopPropagation()
    this.openValue = !this.openValue

    if (this.openValue) {
      document.addEventListener("click", this.closeOnOutsideClick)
    }
  }

  close() {
    this.openValue = false
    document.removeEventListener("click", this.closeOnOutsideClick)
  }

  // Automatically called when openValue changes
  openValueChanged() {
    if (this.openValue) {
      this.menuTarget.classList.remove("hidden")
      this.buttonTarget.setAttribute("aria-expanded", "true")
    } else {
      this.menuTarget.classList.add("hidden")
      this.buttonTarget.setAttribute("aria-expanded", "false")
    }
  }

  closeOnOutsideClick(event) {
    if (!this.element.contains(event.target)) {
      this.close()
    }
  }
}
```

## Security Patterns

### Strong Parameters

```ruby
# Always use strong parameters
def user_params
  params.require(:user).permit(:email_address, :name, :password, :password_confirmation)
end

# Conditional parameters
def user_params
  permitted = [:email_address, :name]
  permitted << :role if Current.user.admin?

  params.require(:user).permit(permitted)
end

# Nested attributes
def post_params
  params.require(:post).permit(:title, :body, :published, comment_ids: [], comments_attributes: [:id, :body, :_destroy])
end
```

### Authorization

```ruby
# Before action
class PostsController < ApplicationController
  before_action :authorize_owner, only: [:edit, :update, :destroy]

  private

  def authorize_owner
    redirect_to root_path unless @post.user == Current.user
  end
end

# In model
class Post < ApplicationRecord
  def editable_by?(user)
    self.user == user || user.admin?
  end
end

# In view
<% if @post.editable_by?(Current.user) %>
  <%= link_to "Edit", edit_post_path(@post) %>
<% end %>
```

### CSRF Protection

```erb
<!-- Automatic in form_with -->
<%= form_with model: @post do |f| %>
  <!-- CSRF token included automatically -->
<% end %>

<!-- Manual for custom forms -->
<form method="post" action="<%= posts_path %>">
  <%= hidden_field_tag :authenticity_token, form_authenticity_token %>
</form>

<!-- Disable for OAuth redirects -->
<%= link_to "Sign in with Google",
    "/auth/google_oauth2",
    method: :post,
    data: { turbo: false } %>  <!-- Important! -->
```

## Database Patterns

### Migrations

```ruby
# Good migration (reversible)
class AddPublishedToPosts < ActiveRecord::Migration[8.0]
  def change
    add_column :posts, :published, :boolean, default: false, null: false
    add_index :posts, :published
  end
end

# Complex migration (use up/down)
class MigratePostStatus < ActiveRecord::Migration[8.0]
  def up
    add_column :posts, :status, :integer, default: 0, null: false

    Post.where(published: true).update_all(status: 1)

    remove_column :posts, :published
  end

  def down
    add_column :posts, :published, :boolean, default: false, null: false

    Post.where(status: 1).update_all(published: true)

    remove_column :posts, :status
  end
end
```

### Indexes

```ruby
# Single column index
add_index :users, :email_address, unique: true

# Composite index (order matters!)
add_index :posts, [:user_id, :created_at]

# Partial index
add_index :posts, :published_at, where: "published = true"

# Always index foreign keys
add_reference :posts, :user, foreign_key: true, index: true
```

### Queries

```ruby
# Good: Use includes to prevent N+1
@posts = Post.includes(:user, :comments).limit(20)

# Bad: N+1 queries
@posts = Post.limit(20)
@posts.each { |post| post.user.name }  # Triggers N queries

# Good: Use pluck for specific columns
user_ids = Post.published.pluck(:user_id)

# Good: Use exists? for boolean checks
Post.where(user: current_user).exists?

# Bad: Loading all records for count
Post.where(user: current_user).count  # Better

# Good: Chain scopes
Post.published.recent.by_user(current_user)
```

## Configuration Management

### Environment Variables

**Local development** (`.env`):
```bash
DATABASE_URL=postgresql://localhost/thingspaces_development
REDIS_URL=redis://localhost:6379/0
GOOGLE_CLIENT_ID=dev_client_id
```

**Production** (AWS Secrets Manager via Terraform):
```hcl
# terraform/main.tf
resource "aws_secretsmanager_secret" "database_url" {
  name = "${var.project_name}/${var.environment}/database_url"
}

resource "aws_apprunner_service" "main" {
  # ...
  source_configuration {
    image_repository {
      image_configuration {
        runtime_environment_variables = {
          DATABASE_URL = data.aws_secretsmanager_secret_version.database_url.secret_string
        }
      }
    }
  }
}
```

### Rails Credentials

```bash
# Edit credentials
bin/rails credentials:edit

# Edit environment-specific credentials
bin/rails credentials:edit --environment production
```

```yaml
# config/credentials.yml.enc
secret_key_base: xxx

oauth:
  google:
    client_id: xxx
    client_secret: xxx
  github:
    client_id: xxx
    client_secret: xxx
```

**Access in code**:
```ruby
Rails.application.credentials.oauth[:google][:client_id]
```

## Error Handling

### Controller Error Handling

```ruby
class ApplicationController < ActionController::Base
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActionController::InvalidAuthenticityToken, with: :invalid_csrf_token

  private

  def record_not_found
    render file: "#{Rails.root}/public/404.html", status: :not_found, layout: false
  end

  def invalid_csrf_token
    redirect_to root_path, alert: "Session expired. Please try again."
  end
end
```

### Model Error Handling

```ruby
# Good: Use validations
class User < ApplicationRecord
  validates :email_address, presence: true, uniqueness: true

  def save_with_payment
    transaction do
      save!
      process_payment!
    end
  rescue PaymentError => e
    errors.add(:base, "Payment failed: #{e.message}")
    false
  end
end

# Good: Check before acting
if user.valid?
  user.save
else
  render :new, status: :unprocessable_entity
end
```

## Testing Conventions

See [Testing Guide](testing.md) for comprehensive testing patterns.

**Quick reference**:

```ruby
# Test file location mirrors app structure
app/models/user.rb → test/models/user_test.rb
app/controllers/posts_controller.rb → test/controllers/posts_controller_test.rb

# Test naming
test "should require email address" do
  # ...
end

# Use fixtures
user = users(:one)

# Use helper methods
sign_in_as(users(:one))
```

## Performance Best Practices

### Database Queries

```ruby
# Eager load associations
@posts = Post.includes(:user, :comments)

# Select only needed columns
Post.select(:id, :title, :created_at)

# Use counter cache
class Post < ApplicationRecord
  belongs_to :user, counter_cache: true
end

# Migration adds column
add_column :users, :posts_count, :integer, default: 0, null: false
```

### View Caching

```erb
<!-- Fragment caching -->
<% cache @post do %>
  <%= render @post %>
<% end %>

<!-- Russian doll caching -->
<% cache @user do %>
  <h1><%= @user.name %></h1>

  <% cache ["posts", @user.posts.maximum(:updated_at)] do %>
    <%= render @user.posts %>
  <% end %>
<% end %>
```

### Asset Optimization

```ruby
# Precompile assets
bin/rails assets:precompile

# Use CDN for static assets (production)
config.asset_host = "https://cdn.example.com"

# Enable compression
config.assets.compress = true
```

## Documentation

### Code Comments

```ruby
# Use comments sparingly - code should be self-documenting

# Good: Explain WHY, not WHAT
def process_payment
  # Stripe requires amount in cents
  amount_in_cents = (amount * 100).to_i
  Stripe::Charge.create(amount: amount_in_cents)
end

# Bad: Obvious comment
# Set the name
name = "John"

# Good: Document complex logic
# This algorithm uses a sliding window approach to find the
# longest substring without repeating characters in O(n) time
def longest_unique_substring(str)
  # ...
end
```

### Method Documentation

```ruby
# Public API methods should have documentation
class User < ApplicationRecord
  # Returns the user's full name by combining first and last name.
  # Falls back to email address if name is not set.
  #
  # @return [String] the full name or email address
  def display_name
    return full_name if first_name.present?
    email_address
  end

  # Sends a password reset email to the user.
  # Generates a secure token that expires in 2 hours.
  #
  # @return [Boolean] true if email was sent successfully
  def send_password_reset
    generate_password_reset_token
    UserMailer.password_reset(self).deliver_later
  end
end
```

## See Also

- [Frontend Guide](frontend.md) - Hotwire and Stimulus patterns
- [Architecture Overview](architecture.md) - System design patterns
- [Testing Guide](testing.md) - Testing conventions
- [Development Workflow](development.md) - Development practices
