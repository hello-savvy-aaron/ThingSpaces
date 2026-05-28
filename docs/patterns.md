# Rails 8 Application Patterns

> **Purpose**: Comprehensive guide to common patterns and real-world examples from this Rails 8 application. Use this as a reference for implementing similar features.

## Table of Contents

- [Database Patterns](#database-patterns)
- [Authentication Patterns](#authentication-patterns)
- [Stimulus Controller Patterns](#stimulus-controller-patterns)
- [Hotwire Patterns](#hotwire-patterns)
- [Event Tracking Pattern](#event-tracking-pattern)
- [Health Check Pattern](#health-check-pattern)
- [Deployment Tracking Pattern](#deployment-tracking-pattern)
- [Background Job Patterns](#background-job-patterns)

---

## Database Patterns

### Migrations with Proper Indexing

Always add indexes for foreign keys and frequently queried columns:

```ruby
class CreateEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.string :name, null: false
      t.references :user, foreign_key: true, index: true
      t.references :trackable, polymorphic: true, index: true
      t.jsonb :metadata, default: {}

      t.timestamps
    end

    add_index :events, :name
    add_index :events, :created_at
  end
end
```

### Polymorphic Associations

Track events for multiple model types:

```ruby
# Migration
class CreateEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.references :trackable, polymorphic: true, index: true
      t.string :name
      t.jsonb :metadata
      t.timestamps
    end
  end
end

# Model
class Event < ApplicationRecord
  belongs_to :trackable, polymorphic: true
  belongs_to :user, optional: true
end

# Usage
class BetaSignup < ApplicationRecord
  has_many :events, as: :trackable, dependent: :destroy
end

class Deployment < ApplicationRecord
  has_many :events, as: :trackable, dependent: :destroy
end
```

### JSONB for Flexible Metadata

Store structured data without rigid schema:

```ruby
class Event < ApplicationRecord
  # Store any structured data in metadata column
  def self.track(event_name, user: nil, metadata: {})
    create(
      name: event_name,
      user: user,
      metadata: metadata  # Stored as JSONB
    )
  end
end

# Usage
Event.track('beta_signup', user: current_user, metadata: {
  source: 'homepage',
  plan: 'pro',
  referrer: request.referrer
})

# Query JSONB
Event.where("metadata->>'source' = ?", 'homepage')
```

---

## Authentication Patterns

### Session-Based Authentication

Database-backed sessions with Rails 8 authentication:

```ruby
# app/controllers/concerns/authentication.rb
module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :resume_session
  end

  def authenticated?
    Current.session.present?
  end

  def require_authentication
    redirect_to sign_in_path unless authenticated?
  end

  def start_new_session_for(user)
    session = user.sessions.create!(
      user_agent: request.user_agent,
      ip_address: request.remote_ip
    )

    cookies.signed.permanent[:session_id] = {
      value: session.id,
      httponly: true,
      same_site: :lax
    }

    Current.session = session
  end

  private

  def resume_session
    if session_id = cookies.signed[:session_id]
      Current.session = Session.find_by(id: session_id)
    end
  end
end
```

### OAuth Integration

```ruby
# config/initializers/omniauth.rb
Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
           ENV['GOOGLE_CLIENT_ID'],
           ENV['GOOGLE_CLIENT_SECRET'],
           {
             scope: 'email,profile',
             prompt: 'select_account'
           }

  provider :github,
           ENV['GITHUB_CLIENT_ID'],
           ENV['GITHUB_CLIENT_SECRET'],
           scope: 'user:email'
end

# app/controllers/sessions/omni_auths_controller.rb
class Sessions::OmniAuthsController < ApplicationController
  def create
    auth_hash = request.env['omniauth.auth']

    identity = OmniAuthIdentity.find_by(
      provider: auth_hash.provider,
      uid: auth_hash.uid
    )

    if identity
      # Existing user
      start_new_session_for(identity.user)
    else
      # New user from OAuth
      user = User.from_omniauth(auth_hash)
      start_new_session_for(user) if user.persisted?
    end

    redirect_to root_path
  end
end
```

---

## Stimulus Controller Patterns

### Theme Switcher with LocalStorage

```javascript
// app/javascript/controllers/theme_switcher_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox"]

  connect() {
    this.loadTheme()
  }

  toggle() {
    const isDark = document.documentElement.getAttribute('data-theme') === 'dark'
    const newTheme = isDark ? 'light' : 'dark'
    this.setTheme(newTheme)
  }

  setTheme(theme) {
    document.documentElement.setAttribute('data-theme', theme)
    localStorage.setItem('theme', theme)

    if (theme === 'dark') {
      document.documentElement.classList.add('dark')
    } else {
      document.documentElement.classList.remove('dark')
    }

    if (this.hasCheckboxTarget) {
      this.checkboxTarget.checked = (theme === 'dark')
    }
  }

  loadTheme() {
    const theme = localStorage.getItem('theme') || 'dark'
    this.setTheme(theme)
  }
}
```

### Countdown Timer

```javascript
// app/javascript/controllers/countdown_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["days", "hours", "minutes", "seconds"]

  connect() {
    this.launchDate = new Date('2025-11-27T00:00:00')
    this.updateCountdown()
    this.interval = setInterval(() => this.updateCountdown(), 1000)
  }

  disconnect() {
    if (this.interval) {
      clearInterval(this.interval)
    }
  }

  updateCountdown() {
    const now = new Date().getTime()
    const distance = this.launchDate - now

    if (distance < 0) {
      this.stopCountdown()
      return
    }

    const days = Math.floor(distance / (1000 * 60 * 60 * 24))
    const hours = Math.floor((distance % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60))
    const minutes = Math.floor((distance % (1000 * 60 * 60)) / (1000 * 60))
    const seconds = Math.floor((distance % (1000 * 60)) / 1000)

    // DaisyUI countdown uses CSS custom properties
    this.daysTarget.style.setProperty('--value', days)
    this.hoursTarget.style.setProperty('--value', hours)
    this.minutesTarget.style.setProperty('--value', minutes)
    this.secondsTarget.style.setProperty('--value', seconds)
  }

  stopCountdown() {
    [this.daysTarget, this.hoursTarget, this.minutesTarget, this.secondsTarget]
      .forEach(target => target.style.setProperty('--value', 0))

    if (this.interval) clearInterval(this.interval)
  }
}
```

### Modal Controller (Native Dialog)

```javascript
// app/javascript/controllers/modal_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container"]

  open() {
    this.containerTarget.showModal()
  }

  close() {
    this.containerTarget.close()
  }

  closeOnBackdrop(event) {
    if (event.target === this.containerTarget) {
      this.close()
    }
  }

  // Close on Escape key (automatic with <dialog>)
  // Close on form submit with method="dialog"
}
```

---

## Hotwire Patterns

### Multiple Turbo Streams in Single Response

```ruby
# Controller
def create
  @item = Item.new(item_params)

  if @item.save
    respond_to do |format|
      format.turbo_stream {
        render turbo_stream: [
          turbo_stream.prepend("items", partial: "items/item", locals: { item: @item }),
          turbo_stream.update("form", ""),
          turbo_stream.update("count", Item.count.to_s)
        ]
      }
      format.html { redirect_to @item }
    end
  end
end
```

### Turbo Frame Inline Editing

```erb
<!-- Index view -->
<%= turbo_frame_tag dom_id(post) do %>
  <div class="card">
    <h2><%= post.title %></h2>
    <%= link_to "Edit", edit_post_path(post) %>
  </div>
<% end %>

<!-- Edit view (replaces frame) -->
<%= turbo_frame_tag dom_id(post) do %>
  <%= form_with model: post do |f| %>
    <%= f.text_field :title %>
    <%= f.submit "Save" %>
  <% end %>
<% end %>
```

---

## Event Tracking Pattern

Track user actions across the application:

```ruby
# Model
class Event < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :trackable, polymorphic: true, optional: true

  def self.track(event_name, user: nil, metadata: {})
    create(
      name: event_name,
      user: user,
      metadata: metadata
    )
  end
end

# Controller usage
class BetaSignupsController < ApplicationController
  def create
    @signup = BetaSignup.new(beta_signup_params)

    if @signup.save
      Event.track('beta_signup', user: Current.user, metadata: {
        email: @signup.email_address,
        source: params[:source]
      })

      redirect_to root_path, notice: "Thanks for signing up!"
    end
  end
end

# Query events
Event.where(name: 'beta_signup').where("created_at > ?", 7.days.ago)
Event.where("metadata->>'source' = ?", 'homepage')
```

---

## Health Check Pattern

Implement comprehensive health checks for monitoring:

```ruby
# app/controllers/health_controller.rb
class HealthController < ApplicationController
  skip_before_action :require_authentication

  def live
    render json: { status: 'ok' }
  end

  def ready
    checks = {
      database: check_database,
      redis: check_redis,
      disk: check_disk_space
    }

    if checks.values.all? { |check| check[:status] == 'ok' }
      render json: { status: 'ok', checks: checks }
    else
      render json: { status: 'error', checks: checks }, status: :service_unavailable
    end
  end

  def show
    @checks = {
      database: check_database,
      version: Rails.application.config.version,
      uptime: `uptime`.strip,
      last_deployment: Deployment.order(created_at: :desc).first
    }
  end

  private

  def check_database
    ActiveRecord::Base.connection.execute("SELECT 1")
    { status: 'ok', response_time_ms: 0 }
  rescue => e
    { status: 'error', error: e.message }
  end

  def check_redis
    # For Solid Stack, check database instead
    { status: 'ok' }
  end

  def check_disk_space
    usage = `df -h / | tail -1 | awk '{print $5}' | sed 's/%//'`.to_i
    { status: usage < 90 ? 'ok' : 'warning', usage_percent: usage }
  end
end
```

---

## Deployment Tracking Pattern

Track deployments for debugging and rollback:

```ruby
# Model
class Deployment < ApplicationRecord
  validates :git_sha, presence: true, uniqueness: true
  validates :version, presence: true
  validates :status, presence: true

  enum status: { pending: 0, success: 1, failed: 2, rolled_back: 3 }

  def self.create_from_env
    create(
      version: ENV['APP_VERSION'],
      git_sha: ENV['GIT_SHA'],
      deployed_by: ENV['DEPLOYER'] || 'automated',
      environment: Rails.env,
      status: :pending
    )
  end

  def mark_success!
    update!(status: :success, deployed_at: Time.current)
  end

  def mark_failed!(error_message)
    update!(status: :failed, error_message: error_message)
  end
end

# Initializer
# config/initializers/deployment.rb
if Rails.env.production?
  Rails.application.config.after_initialize do
    begin
      deployment = Deployment.create_from_env
      deployment.mark_success!
    rescue => e
      Rails.logger.error "Failed to record deployment: #{e.message}"
    end
  end
end
```

---

## Background Job Patterns

### Solid Queue Jobs

```ruby
# app/jobs/send_welcome_email_job.rb
class SendWelcomeEmailJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: :polynomially_longer, attempts: 5

  def perform(user)
    UserMailer.welcome(user).deliver_now
  end
end

# Enqueue
SendWelcomeEmailJob.perform_later(current_user)

# Enqueue with delay
SendWelcomeEmailJob.set(wait: 1.hour).perform_later(user)

# Enqueue at specific time
SendWelcomeEmailJob.set(wait_until: Date.tomorrow.noon).perform_later(user)
```

### Job Priority and Queues

```ruby
# config/queue.yml
production:
  dispatchers:
    - polling_interval: 1
      batch_size: 500
  workers:
    - queues: critical,high,default,low
      threads: 3
      processes: 5

# Job with priority
class CriticalJob < ApplicationJob
  queue_as :critical
end

class LowPriorityJob < ApplicationJob
  queue_as :low
end
```

---

## Best Practices

### Pattern Selection Guide

**Use Database Patterns when**:
- You need flexible metadata storage (JSONB)
- Tracking relationships across multiple models (polymorphic)
- You need to query complex data structures

**Use Stimulus when**:
- Adding interactivity to server-rendered HTML
- Managing client-side state (themes, timers)
- Progressive enhancement is needed

**Use Turbo Streams when**:
- You need real-time updates
- Multiple parts of the page need updating
- You want to avoid full page reloads

**Use Background Jobs when**:
- Operations take > 500ms
- Sending emails or external API calls
- Processing can be deferred

---

## See Also

- [Architecture Overview](architecture.md) - System design
- [Frontend Guide](frontend.md) - Hotwire and Stimulus
- [Conventions](conventions.md) - Coding standards
- [Testing Guide](testing.md) - Testing patterns
