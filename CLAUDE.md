# CLAUDE.md - AI Assistant Guide

> **Purpose**: This file provides comprehensive guidance for AI assistants (like Claude Code) when working with this Rails 8.0 application codebase.

## Project Overview

This is a Rails 8.0 application built with:
- **Ruby**: 3.2.8 | **Rails**: 8.0
- **Database**: PostgreSQL with Solid Stack (Queue, Cache, Cable)
- **Frontend**: Hotwire (Turbo + Stimulus), Tailwind CSS 4.0, Daisy UI
- **Authentication**: Session-based + OAuth (Google, GitHub)
- **Deployment**: AWS App Runner (via Terraform)

## Quick Start

```bash
# Initial setup
bin/setup              # Install dependencies, prepare database, start server
bin/setup --skip-server  # Setup without starting server

# Development
bin/dev                # Start dev server + Tailwind watch (port 3000)
bin/rails console      # Rails console
bin/rails test         # Run tests (parallelized)

# Database
bin/rails db:migrate   # Run migrations
bin/rails db:rollback  # Rollback last migration

# Assets
npm run watch          # Watch and rebuild Tailwind CSS
npm run build          # Build Tailwind for production

# Code Quality
bin/brakeman           # Security scanner
bundle exec rubocop    # Style checker

# Deployment
rails aws:deploy       # Deploy to AWS App Runner
rails aws:status       # Check deployment status
rails aws:operations   # Show recent deployments
```

## Critical Rules

### 0. Directory Awareness (AI Assistants)

**🎯 ALWAYS verify your current directory before executing commands.**

```bash
pwd  # Check current directory FIRST
```

**Common Directories**:
- **Project Root**: `[PROJECT_ROOT]/`
  - Run: `bin/dev`, `bin/rails`, `./deploy.sh`, `npm`, `bundle`
- **Terraform**: `[PROJECT_ROOT]/terraform/`
  - Run: `terraform init`, `terraform apply`, `terraform plan`
- **Documentation**: `[PROJECT_ROOT]/docs/`
  - All `.md` files except README.md and CLAUDE.md

**Why This Matters**:
- Running `./deploy.sh` from `terraform/` → ❌ File not found
- Running `terraform apply` from project root → ❌ Wrong context
- Commands like `bin/rails` only work from project root
- Terraform commands only work from `terraform/` directory

**Best Practices**:
✅ **ALWAYS** check `pwd` before running commands
✅ **ALWAYS** use absolute paths when uncertain
✅ **ALWAYS** verify file existence before executing: `ls deploy.sh`
❌ **NEVER** assume you're in the right directory
❌ **NEVER** run commands without verifying context

**Detection Pattern**:
```
Command fails with "not found" → Check pwd
Command fails with weird error → Check pwd
Before any deployment → Check pwd
Before terraform commands → Check pwd
Before running project scripts → Check pwd
```

### 1. Daisy UI Components → Stimulus Controllers + Scalo Template

**ALWAYS extract JavaScript from Daisy UI components into Stimulus controllers.**

❌ **NEVER** use inline `onclick`, `<script>` tags, or inline JavaScript
✅ **ALWAYS** create dedicated controllers in `app/javascript/controllers/`
✅ **ALWAYS** use `data-controller`, `data-action`, `data-target` attributes

**Example**:
```erb
<!-- ❌ WRONG -->
<button onclick="modal.showModal()">Open</button>

<!-- ✅ CORRECT -->
<div data-controller="modal">
  <button data-action="click->modal#open">Open</button>
  <dialog data-modal-target="container">...</dialog>
</div>
```

**IMPORTANT: Follow Scalo & Nexus Templates for UI Components**

ThingSpaces uses **Scalo** (primary) and **Nexus** (development) templates from Daisy UI:

- **Scalo**: https://scalo.daisyui.com/ (Primary design system)
- **Nexus**: https://nexus.daisyui.com/ (Alternative theme, available at `dev/nexus`)

✅ **ALWAYS** match template spacing, typography, button styles, and color schemes
✅ **ALWAYS** reference Scalo/Nexus demos for component patterns
✅ **ALWAYS** review template documentation before major frontend changes
❌ **NEVER** create custom components that deviate from template aesthetics

See [Frontend Guide](docs/frontend.md#design-system-scalo--nexus-templates) for detailed patterns.

### 2. Infrastructure Changes → Terraform

**ALWAYS use Terraform for infrastructure and environment variable changes.**

❌ **NEVER** manually configure AWS resources
✅ **ALWAYS** define infrastructure in `terraform/*.tf`
✅ **ALWAYS** manage environment variables via AWS Secrets Manager
✅ **ALWAYS** use Terraform to add/update environment variables

See [Deployment Guide](docs/deployment.md#terraform-deployment-aws) for detailed workflow.

### 3. Secrets Management

❌ **NEVER** commit secrets to version control
✅ Use AWS Secrets Manager for production (via Terraform)
✅ Use `.env` file locally (gitignored)
✅ Use Rails credentials for development defaults

### 4. Testing Requirements

**ALWAYS provide 2-3 small, concise tests with code changes.**

✅ **Backend test** - Model or controller test
✅ **Frontend test** - System test for UI/Turbo/Stimulus changes
✅ **Edge case** - One critical edge case (optional)

```ruby
# Example: Simple model test
test "should require title" do
  post = Post.new(body: "Content")
  assert_not post.valid?
end

# Example: System test for Turbo Frame
test "editing inline with Turbo Frame" do
  click_link "Edit"
  fill_in "Title", with: "Updated"
  click_button "Update"
  assert_text "Updated"
end
```

See [Testing Quick Guide](docs/testing-quick-guide.md) for examples and **AI Testing Decisions Log**.

**Note**: Another AI is developing comprehensive testing strategy. Focus on minimal tests to verify your changes work.

### 5. Version Management

ThingSpaces uses **4-Digit Semantic Versioning**: `MAJOR.MINOR.PATCH.BUILD`

- **MAJOR** (1.0.0.0): Breaking changes, incompatible API changes
- **MINOR** (0.2.0.0): New features, backward-compatible
- **PATCH** (0.1.1.0): Bug fixes, backward-compatible
- **BUILD** (0.1.0.5): **Auto-incremented on every commit via git hook**

#### Automatic Version Incrementing

**Every git commit automatically increments the BUILD number:**

```bash
git commit -m "Your changes"
# ✅ Auto-incremented version: 0.1.0.5 → 0.1.0.6
```

**The BUILD number increments automatically:**
- `0.1.0.1` → `0.1.0.2` → ... → `0.1.0.10` → `0.1.0.11` (no rollover)
- Provides unique version for every single commit
- Makes deployment tracking trivial

#### Manual Version Bumping (For Releases)

For significant releases, manually bump PATCH, MINOR, or MAJOR (resets BUILD to 0):

```bash
# Bug fix release (resets BUILD to 0)
bundle exec rake version:bump_patch  # 0.1.0.15 → 0.1.1.0

# New feature release (resets PATCH and BUILD to 0)
bundle exec rake version:bump_minor  # 0.1.5.20 → 0.2.0.0

# Breaking changes (resets all to 0)
bundle exec rake version:bump_major  # 0.1.5.20 → 1.0.0.0
```

#### Deployment Workflow

**Standard Deployment:**

```bash
# 1. Make changes and commit (version auto-increments)
git add .
git commit -m "Add new feature"
# ✅ Auto-incremented version: 0.1.0.5 → 0.1.0.6

# 2. Push to GitHub
git push origin main

# 3. Deploy to AWS
rails aws:deploy
```

**Release Deployment (with version tag):**

```bash
# 1. Bump version for release
bundle exec rake version:bump_patch  # 0.1.0.15 → 0.1.1.0

# 2. Commit the bumped version
git add VERSION
git commit -m "Release v0.1.1: Bug fixes"
# ✅ Auto-incremented version: 0.1.1.0 → 0.1.1.1

# 3. Create git tag
bundle exec rake version:tag  # Creates v0.1.1.1 tag

# 4. Push everything
git push origin main
git push origin v0.1.1.1

# 5. Deploy
rails aws:deploy
```

#### Version Display

Version appears in:
- **Footer**: Homepage footer with git commit info
- **Health Check**: `/health` endpoint
- **Deployment Logs**: Included in all deployment metadata

#### Best Practices

✅ **DO**: Trust the automatic BUILD incrementing system
✅ **DO**: Manually bump PATCH/MINOR/MAJOR for significant releases
✅ **DO**: Create git tags for production releases
✅ **DO**: Let BUILD numbers grow naturally (no limit)
❌ **DON'T**: Edit VERSION file manually (use rake tasks)
❌ **DON'T**: Disable the pre-commit hook (use `--no-verify` only if absolutely necessary)
❌ **DON'T**: Worry about BUILD numbers getting "too high"

See [docs/versioning.md](docs/versioning.md) for comprehensive guide including troubleshooting and rationale.

## Documentation

Comprehensive guides are available in `/docs`:

### Essential Reading
- **[Patterns Guide](docs/patterns.md)** - Real-world patterns and examples from this application 🎯
- **[Architecture](docs/architecture.md)** - System design, technology stack, deployment architecture
- **[Frontend](docs/frontend.md)** - Hotwire patterns, Daisy UI integration, Stimulus controllers

### Development Guides
- **[Development](docs/development.md)** - Daily workflow, common tasks, debugging tips
- **[Conventions](docs/conventions.md)** - Naming conventions, code organization, patterns
- **[Authentication](docs/authentication.md)** - Email/password and OAuth flows, session management

### Testing & Quality
- **[Testing Quick Guide](docs/testing-quick-guide.md)** - Minimal tests for code changes, AI decisions log ⚡
- **[Testing](docs/testing.md)** - Unit, integration, and system testing patterns

### Deployment
- **[GitHub Actions Setup](docs/github-actions-setup.md)** - Native AMD64 deployment with GitHub Actions (recommended)
- **[Deployment](docs/deployment.md)** - AWS App Runner deployment via Terraform
- **[Versioning](docs/versioning.md)** - 4-digit semantic versioning with automatic BUILD incrementing

## Common Project Patterns

### Database Patterns

**Migrations with Indexes**:
```ruby
class AddEmailToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :email_address, :string, null: false
    add_index :users, :email_address, unique: true
  end
end
```

**Polymorphic Associations**:
```ruby
# Migration
add_reference :events, :trackable, polymorphic: true, index: true

# Model
class Event < ApplicationRecord
  belongs_to :trackable, polymorphic: true
end
```

### Stimulus Controller Patterns

**Modal Controller** (with native `<dialog>`):
```javascript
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
}
```

**Theme Switcher Controller**:
```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.element.setAttribute('data-theme', this.currentTheme())
  }

  toggle() {
    const newTheme = this.currentTheme() === 'dark' ? 'light' : 'dark'
    this.setTheme(newTheme)
  }

  currentTheme() {
    return localStorage.getItem('theme') || 'light'
  }

  setTheme(theme) {
    localStorage.setItem('theme', theme)
    this.element.setAttribute('data-theme', theme)
  }
}
```

### Turbo Stream Patterns

**Multiple Stream Actions in Single Response**:
```ruby
# Controller
def create
  @item = Item.new(item_params)

  if @item.save
    respond_to do |format|
      format.turbo_stream {
        render turbo_stream: [
          turbo_stream.prepend("items", @item),
          turbo_stream.update("form", ""),
          turbo_stream.update("count", Item.count)
        ]
      }
    end
  end
end
```

### Background Job Patterns

**Solid Queue Job**:
```ruby
class SendWelcomeEmailJob < ApplicationJob
  queue_as :default

  def perform(user)
    UserMailer.welcome(user).deliver_now
  end
end

# Enqueue
SendWelcomeEmailJob.perform_later(user)
```

## Key Conventions

### Naming

- User email field: `email_address` (not `email`)
- OAuth providers: `google_oauth2`, `github`
- Controllers: `PluralResourceController` (e.g., `PostsController`)
- Models: `SingularResource` (e.g., `Post`)
- Stimulus controllers: `snake_case_controller.js` → `data-controller="snake-case"`
- Boolean columns: Present tense (`published`, `admin` not `is_published`, `is_admin`)

### File Structure

```
app/
├── controllers/concerns/   # Shared controller behavior (Authentication, RateLimiting)
├── models/concerns/        # Shared model behavior
├── javascript/controllers/ # Stimulus controllers
└── views/shared/          # Reusable partials
```

### Authentication

```ruby
# Access current user
Current.user         # Request-scoped user
Current.session      # Request-scoped session

# Require authentication
before_action :require_authentication

# Allow public access
allow_unauthenticated_access only: [:index]

# Session management
start_new_session_for(user)
terminate_session(Current.session)
```

## Hotwire Quick Reference

**Turbo Frames** (scoped updates):
```erb
<%= turbo_frame_tag dom_id(@post) do %>
  <!-- Frame content -->
<% end %>
```

**Turbo Streams** (real-time updates):
```ruby
# Controller
respond_to do |format|
  format.turbo_stream  # Renders *.turbo_stream.erb
end
```

**Stimulus** (JavaScript):
```javascript
// app/javascript/controllers/example_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["element"]
  connect() { /* ... */ }
}
```

See [Frontend Guide](docs/frontend.md) for comprehensive Hotwire patterns.

## Deployment

ThingSpaces deploys automatically to AWS App Runner using **GitHub Actions** on every push to the `main` branch.

### Standard Deployment

```bash
# 1. Make your changes and commit (version auto-increments)
git add .
git commit -m "Your changes"

# 2. Push to main - deployment starts automatically
git push origin main
```

That's it. GitHub Actions will automatically build, test, and deploy to production.

**Monitor deployment:**
- Watch GitHub Actions tab for real-time progress
- Check status: `rails aws:status`
- View history: `rails aws:operations`

See [Deployment Guide](docs/deployment.md) for detailed procedures and troubleshooting.

### First-Time Setup

Complete the [GitHub Actions Setup Guide](docs/github-actions-setup.md) once to configure:
- AWS credentials in GitHub Secrets
- Terraform variables
- S3 backend for state management

### Deployment Status

```bash
# Check App Runner service status
rails aws:status

# View recent deployment history
rails aws:operations

# View application logs
rails aws:logs

# Check current version
cat VERSION
```

### Emergency Procedures

If GitHub Actions is unavailable and you need to deploy immediately:

```bash
# ⚠️ EMERGENCY ONLY - Less reliable than GitHub Actions
./deploy.sh
```

See [Deployment Guide](docs/deployment.md) for rollback procedures and troubleshooting.

## Configuration

**Environment Variables** (production):
- Managed via AWS Secrets Manager
- Defined in `terraform/main.tf`
- Never hardcode secrets

**Rails Credentials** (development):
```bash
bin/rails credentials:edit
```

**Key Files**:
- `config/database.yml` - Database configuration (Solid adapters)
- `config/queue.yml` - Solid Queue configuration
- `config/cache.yml` - Solid Cache configuration
- `terraform/` - AWS infrastructure as code
- `deploy.sh` - AWS deployment script (ARM64-only builds)

## External Resources

- **Hotwire**: https://hotwired.dev/
- **Turbo**: https://turbo.hotwired.dev/
- **Stimulus**: https://stimulus.hotwired.dev/
- **Rails Guides**: https://guides.rubyonrails.org/
- **Tailwind CSS**: https://tailwindcss.com/docs
- **Daisy UI**: https://daisyui.com/
- **Scalo Template**: https://scalo.daisyui.com/ | https://scalo.daisyui.com/docs/
- **Nexus Theme**: https://nexus.daisyui.com/ (available at `dev/nexus`)
- **Solid Queue**: https://github.com/rails/solid_queue
- **AWS App Runner**: https://docs.aws.amazon.com/apprunner/

## Getting Help

For detailed information on any topic, refer to the documentation in `/docs`:

- Architecture questions → [docs/architecture.md](docs/architecture.md)
- Frontend development → [docs/frontend.md](docs/frontend.md)
- Authentication flows → [docs/authentication.md](docs/authentication.md)
- **GitHub Actions deployment setup** → [docs/github-actions-setup.md](docs/github-actions-setup.md) 🚀
- Deployment procedures → [docs/deployment.md](docs/deployment.md)
- Development workflow → [docs/development.md](docs/development.md)
- **Adding tests with changes** → [docs/testing-quick-guide.md](docs/testing-quick-guide.md) ⚡
- Testing strategies → [docs/testing.md](docs/testing.md)
- Code conventions → [docs/conventions.md](docs/conventions.md)
