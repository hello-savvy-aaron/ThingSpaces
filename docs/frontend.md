# Frontend Development Guide

## Overview

ThingSpaces uses a Hotwire-first approach with Tailwind CSS and Daisy UI components. No separate frontend framework—server-rendered HTML with progressive enhancement.

## Design System: Scalo & Nexus Templates

**IMPORTANT**: ThingSpaces uses **Scalo** and **Nexus** templates from Daisy UI for all UI components and design patterns.

### Template Resources

**Scalo Template** (Primary):
- **Official Demo**: https://scalo.daisyui.com/
- **Documentation**: https://scalo.daisyui.com/docs/ ⭐ **Review before major frontend changes**
- **Component Library**: Browse Scalo demo for all available components
- **Design Philosophy**: Modern, clean, professional SaaS aesthetic

**Nexus Theme** (Development):
- **Official Demo**: https://nexus.daisyui.com/
- **Local Development**: Available under `dev/nexus` directory
- **Design Philosophy**: Alternative UI theme for experimentation

### Design Guidelines

✅ **DO**:
- **Review Scalo docs** (https://scalo.daisyui.com/docs/) before starting major frontend work
- Use Scalo/Nexus components as reference for new features
- Match template spacing, typography, and color schemes
- Follow template button styles, card layouts, and form designs
- Maintain consistency with existing template-based pages
- Reference Scalo or Nexus demos when unsure about component implementation
- Check Nexus theme (https://nexus.daisyui.com/) for alternative design patterns

❌ **DON'T**:
- Create custom components that deviate from Scalo/Nexus aesthetics
- Use different button styles, card designs, or form patterns
- Mix other template styles with Scalo/Nexus
- Override design tokens without good reason

### Before Major Frontend Changes

**ALWAYS review the template documentation** to:
- **Scalo**: https://scalo.daisyui.com/docs/ - Primary design system
- **Nexus**: https://nexus.daisyui.com/ - Alternative theme patterns
- Understand the design system principles
- Learn about available components and patterns
- See correct usage of Daisy UI classes with active theme
- Ensure consistency with template design language
- Avoid reinventing components that already exist

### Common Scalo Patterns

**Buttons**:
```erb
<!-- Primary action -->
<button class="btn btn-primary btn-lg gap-2">
  <svg><!-- icon --></svg>
  Button Text
</button>

<!-- Secondary action -->
<button class="btn btn-outline btn-lg gap-2">
  <svg><!-- icon --></svg>
  Button Text
</button>
```

**Cards**:
```erb
<div class="card bg-base-100 shadow-xl">
  <div class="card-body">
    <h2 class="card-title">Card Title</h2>
    <p>Card content</p>
    <div class="card-actions justify-end">
      <button class="btn btn-primary">Action</button>
    </div>
  </div>
</div>
```

**Forms** (Scalo style):
```erb
<div class="form-control w-full">
  <label class="label">
    <span class="label-text">Field Label</span>
  </label>
  <%= f.text_field :field,
      class: "input input-bordered w-full",
      placeholder: "Placeholder text" %>
  <label class="label">
    <span class="label-text-alt text-error">Error message</span>
  </label>
</div>
```

**Authentication Forms** (Login/Registration):
```erb
<!-- Email Field -->
<div class="form-control">
  <label class="label">
    <span class="label-text">Email Address</span>
  </label>
  <%= form.email_field :email_address,
      class: "input input-bordered w-full",
      placeholder: "Email Address",
      required: true,
      autofocus: true %>
</div>

<!-- Password Field with Forgot Link -->
<div class="form-control">
  <label class="label">
    <span class="label-text">Password</span>
  </label>
  <%= form.password_field :password,
      class: "input input-bordered w-full",
      placeholder: "Password",
      required: true %>
  <label class="label">
    <span class="label-text-alt"></span>
    <%= link_to "Forgot Password?", forgot_password_path, class: "label-text-alt link link-hover" %>
  </label>
</div>

<!-- Submit Button (Full Width) -->
<div class="form-control mt-6">
  <%= form.submit "Sign In", class: "btn btn-primary w-full" %>
</div>

<!-- Divider with Text -->
<div class="divider">Or sign in with</div>

<!-- OAuth Buttons (Circular) -->
<div class="flex items-center justify-center gap-3">
  <%= link_to auth_path(:google), class: "btn btn-outline btn-circle" do %>
    <%= image_tag "brand-logo/google.svg", class: "size-5" %>
  <% end %>
  <%= link_to auth_path(:github), class: "btn btn-outline btn-circle" do %>
    <%= image_tag "brand-logo/github.svg", class: "size-5" %>
  <% end %>
</div>
```

### Scalo Color Scheme

Uses Daisy UI theme system with Scalo-specific customizations:
- **Primary**: Brand color for main actions
- **Secondary**: Supporting actions
- **Accent**: Highlights and special elements
- **Base**: Background colors (base-100, base-200, base-300)
- **Neutral**: Text and borders

### When in Doubt

**Check the Scalo demo**: https://scalo.daisyui.com/

Browse the full demo to see:
- Page layouts and structure
- Component implementations
- Spacing and typography
- Color usage patterns
- Interactive element states

## View Partials: The DRY Principle

**CRITICAL RULE**: View files should be **very small** (< 50 lines). Any repeated code, even just a few lines, should be extracted to a partial.

### Why Partials Matter

**Benefits**:
- **DRY (Don't Repeat Yourself)**: Single source of truth for UI components
- **Consistency**: Same component looks and behaves identically everywhere
- **Maintainability**: Update once, apply everywhere
- **Readability**: Small, focused view files are easier to understand
- **Testing**: Isolated components are easier to test
- **Reusability**: Build a library of components for rapid development

### Partial Organization Structure

ThingSpaces uses a well-organized partial directory structure:

```
app/views/shared/
├── icons/              # SVG icon partials
│   ├── _email.html.erb
│   ├── _password.html.erb
│   ├── _eye_open.html.erb
│   ├── _eye_closed.html.erb
│   └── _arrow_right.html.erb
├── forms/              # Form component partials
│   ├── _email_field.html.erb
│   ├── _password_field.html.erb
│   ├── _submit_button.html.erb
│   └── _oauth_buttons.html.erb
├── cards/              # Card and container partials
│   └── _settings_card.html.erb
├── layouts/            # Layout element partials
│   ├── _page_header.html.erb
│   ├── _logo.html.erb
│   ├── _background_decorations.html.erb
│   └── _footer_version.html.erb
└── _share_fab.html.erb # Other shared components
```

### Creating Reusable Partials

**Key Principles**:

1. **Parameterization**: Use `local_assigns` for flexible, reusable components
2. **Sensible Defaults**: Provide default values for common use cases
3. **Clear Documentation**: Comment parameters at the top of each partial
4. **Consistent Naming**: Use descriptive names that indicate the component's purpose

**Example: Icon Partial**

```erb
<%# app/views/shared/icons/_email.html.erb %>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="<%= local_assigns[:class] || 'size-5 opacity-70' %>">
  <rect width="20" height="16" x="2" y="4" rx="2"/>
  <path d="m2 7 8.97 5.7a1.94 1.94 0 0 0 2.06 0L22 7"/>
</svg>
```

**Usage**:
```erb
<%= render 'shared/icons/email' %>
<%= render 'shared/icons/email', class: 'size-6 text-primary' %>
```

**Example: Email Field Partial**

```erb
<%# app/views/shared/forms/_email_field.html.erb %>
<%
  # Parameters:
  # - form: form builder object (required)
  # - field_name: symbol for the field name (default: :email_address)
  # - label: string for the label text (default: "Email Address")
  # - show_label: boolean to show/hide label (default: true)
  # - placeholder: string for placeholder (default: "Email Address")
  # - value: prefill value (optional)
  # - autocomplete: string for autocomplete attribute (default: "email")
  # - required: boolean (default: true)
  # - autofocus: boolean (default: false)

  field_name = local_assigns[:field_name] || :email_address
  label_text = local_assigns[:label] || "Email Address"
  show_label = local_assigns.fetch(:show_label, true)
  placeholder = local_assigns[:placeholder] || "Email Address"
  autocomplete_attr = local_assigns[:autocomplete] || "email"
  is_required = local_assigns.fetch(:required, true)
  is_autofocus = local_assigns.fetch(:autofocus, false)
%>

<% if show_label %>
  <div class="form-control">
    <label class="label">
      <span class="label-text"><%= label_text %></span>
    </label>
<% else %>
  <div class="space-y-2">
    <%= form.label field_name, label_text, class: "fieldset-label", for: "email" %>
<% end %>
    <label class="input input-bordered flex items-center gap-2">
      <%= render 'shared/icons/email' %>
      <%= form.email_field field_name,
          id: "email",
          required: is_required,
          autofocus: is_autofocus,
          autocomplete: autocomplete_attr,
          placeholder: placeholder,
          value: local_assigns[:value],
          class: "grow" %>
    </label>
  </div>
```

**Usage**:
```erb
<%# Simple usage with defaults %>
<%= render 'shared/forms/email_field', form: form %>

<%# Customized usage %>
<%= render 'shared/forms/email_field',
  form: form,
  show_label: false,
  value: params[:email_address],
  autofocus: true,
  autocomplete: "username" %>
```

### Real-World Example: Authentication Forms

**Before** (106 lines with duplication):
```erb
<%# sessions/new.html.erb - BEFORE %>
<%= form_with url: session_url do |form| %>
  <div class="form-control">
    <label class="label">
      <span class="label-text">Email Address</span>
    </label>
    <label class="input input-bordered flex items-center gap-2">
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="size-5 opacity-70">
        <rect width="20" height="16" x="2" y="4" rx="2"/>
        <path d="m2 7 8.97 5.7a1.94 1.94 0 0 0 2.06 0L22 7"/>
      </svg>
      <%= form.email_field :email_address, ... %>
    </label>
  </div>

  <div class="form-control">
    <label class="label">
      <span class="label-text">Password</span>
    </label>
    <label class="input input-bordered flex items-center gap-2" data-controller="password-toggle">
      <svg xmlns="http://www.w3.org/2000/svg" ... >
        <path d="..." />
      </svg>
      <%= form.password_field :password, ... %>
      <label class="swap btn btn-xs btn-ghost btn-circle" ...>
        <!-- 40+ more lines of password toggle code -->
      </label>
    </label>
  </div>

  <div class="flex items-center justify-center gap-3">
    <%= link_to "/auth/google_oauth2", ... do %>
      <%= image_tag "brand-logo/google.svg", ... %>
    <% end %>
    <!-- More OAuth buttons -->
  </div>
<% end %>
```

**After** (39 lines with partials):
```erb
<%# sessions/new.html.erb - AFTER %>
<%= form_with url: session_url, class: "space-y-4" do |form| %>
  <%= render 'shared/forms/email_field',
    form: form,
    value: params[:email_address],
    autofocus: true,
    autocomplete: "username" %>

  <%= render 'shared/forms/password_field',
    form: form,
    show_forgot_link: true %>

  <%= render 'shared/forms/submit_button', text: "Sign In" %>
<% end %>

<div class="divider">Or sign in with</div>

<%= render 'shared/forms/oauth_buttons', action_type: "Sign in" %>
```

**Impact**: 63% reduction in code, zero duplication, perfect consistency.

### When to Create a Partial

**Create a partial if**:
- ✅ Code appears in 2+ places (even just a few lines)
- ✅ Component has clear responsibility (icon, form field, button)
- ✅ Component might be reused in the future
- ✅ Extracting would make the view file more readable
- ✅ Component has parameterizable behavior
- ✅ SVG icons (always extract these)

**Keep inline if**:
- ❌ Truly one-off, unique layout that will never be reused
- ❌ Extracting would make code harder to understand
- ❌ Component is tightly coupled to specific view logic

### Partial Naming Conventions

- **File**: `_component_name.html.erb` (underscore prefix)
- **Directory**: Group by category (`icons/`, `forms/`, `cards/`, `layouts/`)
- **Render**: `<%= render 'shared/icons/email' %>` (no underscore in path)

### Advanced Partial Patterns

**Nested Partials**:
```erb
<%# Partials can render other partials %>
<%# shared/forms/_password_field.html.erb %>
<label class="input input-bordered flex items-center gap-2">
  <%= render 'shared/icons/password' %>
  <%= form.password_field field_name, ... %>
  <% if show_toggle %>
    <%= render 'shared/icons/eye_open', class: "swap-off size-4" %>
    <%= render 'shared/icons/eye_closed', class: "swap-on size-4" %>
  <% end %>
</label>
```

**Collections**:
```erb
<%# Render partial for each item in collection %>
<%= render partial: 'shared/cards/post', collection: @posts %>
<%= render @posts %> <%# Shorthand - Rails infers partial from model %>
```

**Layouts with Yield**:
```erb
<%# shared/cards/_settings_card.html.erb %>
<div class="card bg-base-100 shadow-xl">
  <div class="card-body">
    <h2 class="card-title">
      <%= icon %>
      <%= title %>
    </h2>
    <p class="text-base-content/70 mb-4"><%= description %></p>
    <%= yield %>
  </div>
</div>

<%# Usage %>
<%= render layout: 'shared/cards/settings_card',
    locals: { title: "Email", description: "Update your email", icon: "📧" } do %>
  <%= form_with model: @user do |f| %>
    <%= f.email_field :email %>
  <% end %>
<% end %>
```

### View File Size Target

**Goal**: < 50 lines per view file

**Enforcement**:
- If a view exceeds 50 lines, look for extraction opportunities
- Aggressive extraction is encouraged - even 3-4 line partials are valuable
- Prioritize readability and reusability over file count

**Example Breakdown**:
```
sessions/new.html.erb (39 lines)
├── shared/forms/_email_field.html.erb (28 lines)
├── shared/forms/_password_field.html.erb (35 lines)
├── shared/forms/_submit_button.html.erb (12 lines)
└── shared/forms/_oauth_buttons.html.erb (11 lines)
```

Each file is small, focused, and reusable. Total functionality is identical, but maintainability is vastly improved.

## Hotwire Architecture

### Turbo Drive (Page Navigation)

**Default behavior**: All link clicks and form submissions are AJAX requests that replace the `<body>`.

```erb
<!-- Normal links use Turbo Drive automatically -->
<%= link_to "Posts", posts_path %>

<!-- Opt-out of Turbo when needed -->
<%= link_to "Download PDF", pdf_path, data: { turbo: false } %>

<!-- Confirmation dialogs -->
<%= link_to "Delete", post_path(@post),
    data: { turbo_method: :delete, turbo_confirm: "Are you sure?" } %>

<!-- Break out of frame to update whole page -->
<%= link_to "Back to All", posts_path, data: { turbo_frame: "_top" } %>
```

### Turbo Frames (Partial Updates)

**Use for**: Inline editing, modals, lazy-loading sections, infinite scroll.

```erb
<!-- Basic frame -->
<%= turbo_frame_tag "post_#{@post.id}" do %>
  <div class="post">
    <h2><%= @post.title %></h2>
    <%= link_to "Edit", edit_post_path(@post) %>
  </div>
<% end %>

<!-- Lazy-load content -->
<%= turbo_frame_tag "comments", src: post_comments_path(@post) do %>
  <p>Loading comments...</p>
<% end %>

<!-- Target a different frame -->
<%= turbo_frame_tag "modal" do %>
  <%= link_to "New Post", new_post_path, data: { turbo_frame: "modal_content" } %>
<% end %>
```

**Controller response**:

```ruby
def edit
  @post = Post.find(params[:id])
  # Responds with edit form wrapped in same frame ID
  # Turbo automatically replaces the frame content
end
```

### Turbo Streams (Real-Time Updates)

**Use for**: Creating, updating, removing elements; real-time notifications; live updates.

**Seven actions**: `append`, `prepend`, `replace`, `update`, `remove`, `before`, `after`

**Controller response**:

```ruby
def create
  @post = Post.new(post_params)

  respond_to do |format|
    if @post.save
      format.turbo_stream # renders create.turbo_stream.erb
      format.html { redirect_to @post }
    else
      format.turbo_stream { render turbo_stream: turbo_stream.replace("form", partial: "form", locals: { post: @post }) }
      format.html { render :new, status: :unprocessable_entity }
    end
  end
end
```

**View template** (`create.turbo_stream.erb`):

```erb
<%# Append new post to list %>
<%= turbo_stream.append "posts", @post %>

<%# Clear the form %>
<%= turbo_stream.replace "new_post_form", partial: "form", locals: { post: Post.new } %>

<%# Show flash message %>
<%= turbo_stream.prepend "flash", partial: "shared/flash", locals: { message: "Post created!" } %>
```

**Broadcasting** (real-time updates):

```ruby
class Post < ApplicationRecord
  broadcasts_to ->(post) { :posts }, inserts_by: :prepend
  # Automatically broadcasts create, update, destroy to all subscribers
end
```

```erb
<!-- Subscribe to broadcasts -->
<%= turbo_stream_from :posts %>
<div id="posts">
  <%= render @posts %>
</div>
```

## Stimulus Controllers

### When to Use Stimulus

- **DOM manipulation**: Show/hide, toggle classes, manage state
- **Client-side interactions**: Dropdowns, modals, tooltips, form validation
- **External API calls**: Maps, third-party widgets, analytics
- **Enhancements**: Character counters, auto-save, keyboard shortcuts
- **Local state management**: Theme switching, countdown timers, toggles
- **Progressive enhancement**: Add JavaScript features to server-rendered HTML

### Basic Controller Structure

**File**: `app/javascript/controllers/dropdown_controller.js`

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu", "button"]
  static classes = ["open"]
  static values = {
    openState: Boolean
  }

  connect() {
    // Called when controller is connected to DOM
    console.log("Dropdown connected")
  }

  disconnect() {
    // Called when controller is removed from DOM
    this.close()
  }

  toggle() {
    this.openStateValue = !this.openStateValue
  }

  // Automatically called when openStateValue changes
  openStateValueChanged() {
    if (this.openStateValue) {
      this.menuTarget.classList.add(this.openClass)
    } else {
      this.menuTarget.classList.remove(this.openClass)
    }
  }
}
```

**View**:

```erb
<div data-controller="dropdown">
  <button data-action="click->dropdown#toggle"
          data-dropdown-target="button">
    Menu
  </button>

  <div data-dropdown-target="menu"
       class="hidden"
       data-dropdown-open-class="block">
    <!-- Menu items -->
  </div>
</div>
```

### Stimulus Naming Conventions

- **File**: `snake_case_controller.js` → `data-controller="snake-case"`
- **Actions**: `data-action="event->controller#method"`
- **Targets**: `data-{controller}-target="name"`
- **Values**: `data-{controller}-{name}-value="value"`
- **Classes**: `data-{controller}-{name}-class="class"`

### Real-World Controller Examples

**Theme Switcher with LocalStorage**:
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

    // Update dark class for conditional styling
    if (theme === 'dark') {
      document.documentElement.classList.add('dark')
    } else {
      document.documentElement.classList.remove('dark')
    }

    // Sync checkbox state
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

**Usage**:
```erb
<div data-controller="theme-switcher">
  <label class="swap swap-rotate">
    <input type="checkbox"
           data-theme-switcher-target="checkbox"
           data-action="change->theme-switcher#toggle" />
    <!-- Sun icon -->
    <svg class="swap-on">...</svg>
    <!-- Moon icon -->
    <svg class="swap-off">...</svg>
  </label>
</div>
```

**Countdown Timer with Daisy UI**:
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
    this.daysTarget.style.setProperty('--value', 0)
    this.hoursTarget.style.setProperty('--value', 0)
    this.minutesTarget.style.setProperty('--value', 0)
    this.secondsTarget.style.setProperty('--value', 0)
    if (this.interval) {
      clearInterval(this.interval)
    }
  }
}
```

**Usage with Daisy UI Countdown**:
```erb
<div data-controller="countdown" class="grid grid-flow-col gap-5 text-center auto-cols-max">
  <div class="flex flex-col">
    <span class="countdown font-mono text-5xl">
      <span data-countdown-target="days" style="--value:0;"></span>
    </span>
    days
  </div>
  <div class="flex flex-col">
    <span class="countdown font-mono text-5xl">
      <span data-countdown-target="hours" style="--value:0;"></span>
    </span>
    hours
  </div>
  <!-- minutes and seconds... -->
</div>
```

### Common Patterns

**Modal Controller**:

```javascript
// app/javascript/controllers/modal_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container"]

  open() {
    this.containerTarget.showModal() // Native <dialog> element
  }

  close() {
    this.containerTarget.close()
  }

  // Close on backdrop click
  closeOnBackdrop(event) {
    if (event.target === this.containerTarget) {
      this.close()
    }
  }
}
```

**Form Validation**:

```javascript
// app/javascript/controllers/form_validation_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "error"]

  validate() {
    const input = this.inputTarget
    const error = this.errorTarget

    if (!input.validity.valid) {
      error.textContent = input.validationMessage
      error.classList.remove("hidden")
    } else {
      error.classList.add("hidden")
    }
  }
}
```

## Daisy UI Integration

### Critical Rule: Extract JavaScript to Stimulus

**NEVER include inline JavaScript or `<script>` tags with Daisy UI components.**

**Always create a dedicated Stimulus controller for interactive components.**

### Example: Daisy UI Modal

**❌ WRONG** (inline JavaScript):

```erb
<!-- DON'T DO THIS -->
<dialog id="my_modal" class="modal">
  <div class="modal-box">
    <h3>Hello!</h3>
    <button onclick="document.getElementById('my_modal').close()">Close</button>
  </div>
</dialog>
<button onclick="document.getElementById('my_modal').showModal()">Open</button>
```

**✅ CORRECT** (Stimulus controller):

**View** (`app/views/shared/_modal.html.erb`):

```erb
<div data-controller="modal">
  <button data-action="click->modal#open" class="btn btn-primary">
    Open Modal
  </button>

  <dialog data-modal-target="container"
          data-action="click->modal#closeOnBackdrop"
          class="modal">
    <div class="modal-box">
      <h3 class="font-bold text-lg">Hello!</h3>
      <p class="py-4">Modal content here</p>
      <div class="modal-action">
        <button data-action="click->modal#close" class="btn">Close</button>
      </div>
    </div>
  </dialog>
</div>
```

**Controller** (`app/javascript/controllers/modal_controller.js`):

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

### Example: Daisy UI Dropdown

**View**:

```erb
<div data-controller="dropdown" class="dropdown">
  <button data-action="click->dropdown#toggle"
          tabindex="0"
          class="btn">
    Click
  </button>

  <ul data-dropdown-target="menu"
      tabindex="0"
      class="dropdown-content menu bg-base-100 rounded-box z-[1] w-52 p-2 shadow hidden">
    <li><a>Item 1</a></li>
    <li><a>Item 2</a></li>
  </ul>
</div>
```

**Controller**:

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]

  connect() {
    // Close dropdown when clicking outside
    this.boundClose = this.closeFromOutside.bind(this)
    document.addEventListener("click", this.boundClose)
  }

  disconnect() {
    document.removeEventListener("click", this.boundClose)
  }

  toggle(event) {
    event.stopPropagation()
    this.menuTarget.classList.toggle("hidden")
  }

  closeFromOutside(event) {
    if (!this.element.contains(event.target)) {
      this.menuTarget.classList.add("hidden")
    }
  }
}
```

### Example: Daisy UI Tabs with Turbo Frames

**View**:

```erb
<div data-controller="tabs" role="tablist" class="tabs tabs-bordered">
  <%= link_to "Overview",
      project_path(@project, tab: :overview),
      data: {
        action: "click->tabs#switch",
        tabs_target: "tab",
        turbo_frame: "tab_content"
      },
      class: "tab",
      role: "tab" %>

  <%= link_to "Activity",
      project_path(@project, tab: :activity),
      data: {
        action: "click->tabs#switch",
        tabs_target: "tab",
        turbo_frame: "tab_content"
      },
      class: "tab",
      role: "tab" %>
</div>

<%= turbo_frame_tag "tab_content" do %>
  <%= render "overview" %>
<% end %>
```

**Controller**:

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab"]

  switch(event) {
    // Remove active class from all tabs
    this.tabTargets.forEach(tab => tab.classList.remove("tab-active"))

    // Add active class to clicked tab
    event.currentTarget.classList.add("tab-active")
  }
}
```

## Tailwind CSS Patterns

### Development Workflow

```bash
# Watch for changes during development
npm run watch

# Build for production
npm run build
```

### Utility-First Approach

```erb
<!-- Use utility classes instead of custom CSS -->
<div class="flex items-center justify-between p-4 bg-white rounded-lg shadow">
  <h2 class="text-xl font-bold text-gray-900"><%= @post.title %></h2>
  <%= link_to "Edit", edit_post_path(@post),
      class: "btn btn-primary btn-sm" %>
</div>
```

### Responsive Design

```erb
<!-- Mobile-first responsive utilities -->
<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
  <%= render @posts %>
</div>

<!-- Hide on mobile, show on desktop -->
<div class="hidden lg:block">
  <%= render "sidebar" %>
</div>
```

### Component Extraction

When a pattern repeats, extract to a partial:

```erb
<!-- app/views/shared/_card.html.erb -->
<div class="card bg-base-100 shadow-xl">
  <div class="card-body">
    <h2 class="card-title"><%= title %></h2>
    <p><%= description %></p>
    <div class="card-actions justify-end">
      <%= link_to "View", url, class: "btn btn-primary" %>
    </div>
  </div>
</div>

<!-- Usage -->
<%= render "shared/card",
    title: @post.title,
    description: @post.summary,
    url: post_path(@post) %>
```

## Form Patterns

### Standard Form

```erb
<%= form_with model: @post, data: { controller: "form-validation" } do |f| %>
  <div class="form-control">
    <%= f.label :title, class: "label" %>
    <%= f.text_field :title,
        class: "input input-bordered",
        data: {
          form_validation_target: "input",
          action: "blur->form-validation#validate"
        } %>
    <span data-form-validation-target="error" class="text-error text-sm hidden"></span>
  </div>

  <div class="form-control mt-4">
    <%= f.label :body, class: "label" %>
    <%= f.text_area :body, rows: 10, class: "textarea textarea-bordered" %>
  </div>

  <div class="form-control mt-6">
    <%= f.submit "Save Post", class: "btn btn-primary",
        data: { turbo_submits_with: "Saving..." } %>
  </div>
<% end %>
```

### Turbo Frame Form (Inline Editing)

```erb
<!-- Show view with edit link -->
<%= turbo_frame_tag dom_id(@post) do %>
  <div class="card">
    <div class="card-body">
      <h2 class="card-title"><%= @post.title %></h2>
      <p><%= @post.body %></p>
      <%= link_to "Edit", edit_post_path(@post), class: "btn btn-sm" %>
    </div>
  </div>
<% end %>

<!-- Edit view returns form in same frame -->
<%= turbo_frame_tag dom_id(@post) do %>
  <%= form_with model: @post do |f| %>
    <%= f.text_field :title, class: "input input-bordered w-full" %>
    <%= f.text_area :body, class: "textarea textarea-bordered w-full" %>
    <div class="flex gap-2">
      <%= f.submit "Save", class: "btn btn-primary btn-sm" %>
      <%= link_to "Cancel", post_path(@post), class: "btn btn-sm" %>
    </div>
  <% end %>
<% end %>
```

## Performance Best Practices

### Lazy Loading

```erb
<!-- Defer loading expensive content -->
<%= turbo_frame_tag "analytics",
    src: analytics_path,
    loading: "lazy" do %>
  <p class="loading loading-spinner"></p>
<% end %>
```

### Caching

```erb
<!-- Cache expensive partials -->
<% cache @post do %>
  <%= render @post %>
<% end %>

<!-- Russian doll caching -->
<% cache @project do %>
  <h1><%= @project.name %></h1>

  <% cache ["tasks", @project.tasks.maximum(:updated_at)] do %>
    <%= render @project.tasks %>
  <% end %>
<% end %>
```

### Pagination with Turbo

```erb
<!-- app/views/posts/index.html.erb -->
<div id="posts">
  <%= render @posts %>
</div>

<%= turbo_frame_tag "pagination",
    src: posts_path(page: params[:page].to_i + 1),
    loading: "lazy" do %>
  <%= link_to "Load More", posts_path(page: params[:page].to_i + 1),
      class: "btn btn-outline" %>
<% end %>
```

## Debugging Tips

### Turbo Debug Mode

```javascript
// Enable in browser console
Turbo.session.drive = false  // Disable Turbo Drive
Turbo.setConfirmMethod(() => true)  // Auto-confirm all dialogs
```

### Stimulus Debug Mode

```javascript
// Add to application.js
import { Application } from "@hotwired/stimulus"
const application = Application.start()
application.debug = true  // Logs all Stimulus activity
window.Stimulus = application
```

### Common Issues

**Frame not updating**: Check frame IDs match between request and response.

**Controller not connecting**: Verify controller file name matches `data-controller` attribute.

**Turbo caching issues**: Add `data-turbo-track="reload"` to assets or disable cache with `data-turbo-cache="false"`.

## See Also

- [Architecture Overview](architecture.md)
- [Conventions and Patterns](conventions.md)
- [Testing Guide](testing.md)
