#!/bin/bash
# Setup documentation for Rails application

echo "🚀 Setting up documentation..."

# 1. Add gems to Gemfile
echo ""
echo "📦 Add these gems to your Gemfile (development group):"
echo ""
echo "group :development do"
echo "  gem 'lookbook', '~> 2.3'  # Component documentation"
echo "  gem 'jekyll', '~> 4.3'    # Static site for guides"
echo "  gem 'jekyll-theme-minimal'"
echo "end"
echo ""

# 2. Create Jekyll site for guides
echo "📚 Creating Jekyll site for documentation guides..."
cd "$(dirname "$0")"

# Create docs-site directory
mkdir -p docs-site
cd docs-site

# Create Jekyll config
cat > _config.yml <<EOF
title: Rails 8 Application Documentation
description: Comprehensive guide for Rails 8 app with Hotwire and Stimulus
theme: minima

# Build settings
markdown: kramdown
highlighter: rouge

# Navigation
header_pages:
  - README.md
  - patterns.md
  - architecture.md
  - frontend.md

# Collections
collections:
  guides:
    output: true
    permalink: /guides/:name

# Defaults
defaults:
  - scope:
      path: ""
    values:
      layout: "default"

# Exclude from build
exclude:
  - Gemfile
  - Gemfile.lock
  - node_modules
EOF

# Create Gemfile for Jekyll
cat > Gemfile <<EOF
source "https://rubygems.org"

gem "jekyll", "~> 4.3"
gem "jekyll-theme-minimal"
gem "webrick"  # Required for Ruby 3.x

group :jekyll_plugins do
  gem "jekyll-feed"
  gem "jekyll-seo-tag"
end
EOF

# Create index page
cat > index.md <<EOF
---
layout: home
title: Home
---

# Rails 8 Application Documentation

Welcome to the comprehensive documentation for this Rails 8 application.

## Quick Navigation

### 🎯 Essential Reading
- [Patterns Guide](patterns.html) - Real-world patterns and examples
- [Architecture](architecture.html) - System design and technology stack
- [Frontend](frontend.html) - Hotwire, Stimulus, and Daisy UI

### 📚 Development Guides
- [Development](development.html) - Daily workflow and common tasks
- [Conventions](conventions.html) - Coding standards and patterns
- [Authentication](authentication.html) - Session-based auth and OAuth

### 🧪 Testing & Quality
- [Testing Quick Guide](testing-quick-guide.html) - Quick testing reference
- [Testing](testing.html) - Comprehensive testing guide
- [SRE Documentation](sre.html) - Post mortems and reliability

### 🚀 Deployment
- [Deployment Guide](deployment.html) - AWS App Runner deployment
- [Versioning](versioning.html) - 4-digit semantic versioning

## Component Documentation

For interactive component documentation (Stimulus controllers, Turbo patterns), see:
- **[Lookbook](/lookbook)** - Available in development mode at http://localhost:3000/lookbook
EOF

# Copy markdown files from parent docs directory
echo "📄 Copying markdown files..."
cp -r ../docs/* ./ 2>/dev/null || echo "Note: Run this from project root"

cd ..

# 3. Create example Lookbook preview
echo "📋 Creating example Lookbook preview..."
mkdir -p test/components/previews

cat > test/components/previews/theme_switcher_preview.rb <<'EOF'
# @label Theme Switcher
# @display bg_color "#1f2937"
class ThemeSwitcherPreview < Lookbook::Preview
  # @label Default
  # @display wrapper_class "p-6"
  def default
    render inline: <<~HTML
      <div data-controller="theme-switcher" class="flex items-center gap-4">
        <label class="swap swap-rotate">
          <input type="checkbox"
                 data-theme-switcher-target="checkbox"
                 data-action="change->theme-switcher#toggle"
                 class="theme-controller" />

          <!-- Sun icon -->
          <svg class="swap-on fill-current w-8 h-8" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
            <path d="M5.64,17l-.71.71a1,1,0,0,0,0,1.41,1,1,0,0,0,1.41,0l.71-.71A1,1,0,0,0,5.64,17ZM5,12a1,1,0,0,0-1-1H3a1,1,0,0,0,0,2H4A1,1,0,0,0,5,12Zm7-7a1,1,0,0,0,1-1V3a1,1,0,0,0-2,0V4A1,1,0,0,0,12,5ZM5.64,7.05a1,1,0,0,0,.7.29,1,1,0,0,0,.71-.29,1,1,0,0,0,0-1.41l-.71-.71A1,1,0,0,0,4.93,6.34Zm12,.29a1,1,0,0,0,.7-.29l.71-.71a1,1,0,1,0-1.41-1.41L17,5.64a1,1,0,0,0,0,1.41A1,1,0,0,0,17.66,7.34ZM21,11H20a1,1,0,0,0,0,2h1a1,1,0,0,0,0-2Zm-9,8a1,1,0,0,0-1,1v1a1,1,0,0,0,2,0V20A1,1,0,0,0,12,19ZM18.36,17A1,1,0,0,0,17,18.36l.71.71a1,1,0,0,0,1.41,0,1,1,0,0,0,0-1.41ZM12,6.5A5.5,5.5,0,1,0,17.5,12,5.51,5.51,0,0,0,12,6.5Zm0,9A3.5,3.5,0,1,1,15.5,12,3.5,3.5,0,0,1,12,15.5Z"/>
          </svg>

          <!-- Moon icon -->
          <svg class="swap-off fill-current w-8 h-8" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
            <path d="M21.64,13a1,1,0,0,0-1.05-.14,8.05,8.05,0,0,1-3.37.73A8.15,8.15,0,0,1,9.08,5.49a8.59,8.59,0,0,1,.25-2A1,1,0,0,0,8,2.36,10.14,10.14,0,1,0,22,14.05,1,1,0,0,0,21.64,13Zm-9.5,6.69A8.14,8.14,0,0,1,7.08,5.22v.27A10.15,10.15,0,0,0,17.22,15.63a9.79,9.79,0,0,0,2.1-.22A8.11,8.11,0,0,1,12.14,19.73Z"/>
          </svg>
        </label>
        <span class="text-sm">Toggle theme</span>
      </div>
    HTML
  end
end
EOF

cat > test/components/previews/countdown_preview.rb <<'EOF'
# @label Countdown Timer
# @display bg_color "#1f2937"
class CountdownPreview < Lookbook::Preview
  # @label Default Countdown
  # @display wrapper_class "p-6"
  def default
    render inline: <<~HTML
      <div data-controller="countdown" class="grid grid-flow-col gap-5 text-center auto-cols-max">
        <div class="flex flex-col p-2 bg-neutral rounded-box text-neutral-content">
          <span class="countdown font-mono text-5xl">
            <span data-countdown-target="days" style="--value:15;"></span>
          </span>
          days
        </div>
        <div class="flex flex-col p-2 bg-neutral rounded-box text-neutral-content">
          <span class="countdown font-mono text-5xl">
            <span data-countdown-target="hours" style="--value:10;"></span>
          </span>
          hours
        </div>
        <div class="flex flex-col p-2 bg-neutral rounded-box text-neutral-content">
          <span class="countdown font-mono text-5xl">
            <span data-countdown-target="minutes" style="--value:24;"></span>
          </span>
          min
        </div>
        <div class="flex flex-col p-2 bg-neutral rounded-box text-neutral-content">
          <span class="countdown font-mono text-5xl">
            <span data-countdown-target="seconds" style="--value:37;"></span>
          </span>
          sec
        </div>
      </div>
    HTML
  end
end
EOF

# 4. Create mount point in routes
echo "🛤️  Add Lookbook mount point to config/routes.rb:"
echo ""
echo "  # In development only"
echo "  if Rails.env.development?"
echo "    mount Lookbook::Engine, at: '/lookbook'"
echo "  end"
echo ""

# 5. Create README for docs setup
cat > docs-site/README.md <<EOF
# Documentation Setup

This directory contains the Jekyll-based documentation site.

## Development

\`\`\`bash
cd docs-site
bundle install
bundle exec jekyll serve
\`\`\`

Visit: http://localhost:4000

## Build for Production

\`\`\`bash
bundle exec jekyll build
\`\`\`

Static site generated in \`_site/\` directory.

## Deploy to GitHub Pages

1. Push to GitHub
2. Enable GitHub Pages in repository settings
3. Set source to \`docs-site\` folder (or gh-pages branch)

## Component Documentation (Lookbook)

For interactive Stimulus controller and component documentation:

\`\`\`bash
# Start Rails server
bin/dev

# Visit Lookbook
open http://localhost:3000/lookbook
\`\`\`

Lookbook previews are in \`test/components/previews/\`.
EOF

echo ""
echo "✅ Documentation setup complete!"
echo ""
echo "Next steps:"
echo "1. Add gems to Gemfile and run: bundle install"
echo "2. Add Lookbook mount to config/routes.rb"
echo "3. For Jekyll docs: cd docs-site && bundle install && bundle exec jekyll serve"
echo "4. For Lookbook: bin/dev and visit http://localhost:3000/lookbook"
echo ""
echo "📚 Documentation will be available at:"
echo "  - User guides: http://localhost:4000 (Jekyll)"
echo "  - Components: http://localhost:3000/lookbook (Lookbook)"
