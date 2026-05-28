# Documentation System Usage Guide

## Overview

This Rails application uses a **hybrid documentation system**:

1. **Lookbook** - Interactive component documentation (Stimulus controllers, Turbo patterns)
2. **Jekyll** - Static site for markdown guides (architecture, patterns, conventions)

## Lookbook (Component Documentation)

### Starting Lookbook

```bash
bin/dev  # Start Rails dev server
```

Then visit: http://localhost:3000/lookbook

### What Lookbook Shows

- **Stimulus Controllers**: Interactive previews with live code
- **Turbo Patterns**: Frame and Stream examples
- **UI Components**: DaisyUI components with Stimulus integration
- **Design System**: Scalo template examples

### Creating New Previews

Previews live in `test/components/previews/`

```ruby
# test/components/previews/my_component_preview.rb
# @label My Component
# @display bg_color "#1f2937"
class MyComponentPreview < Lookbook::Preview
  # @label Default State
  # @display wrapper_class "p-6"
  def default
    render inline: <<~HTML
      <div data-controller="my-component">
        <!-- Your component HTML -->
      </div>
    HTML
  end

  # @label With Options
  def with_options
    # Different variant
  end
end
```

**Preview Annotations**:
- `@label` - Display name in Lookbook UI
- `@display` - Visual settings (background, padding, etc.)
- `@param` - Document parameters for the preview

### Benefits

- **Hot Reloading**: Changes to controllers/views update immediately
- **Isolated Testing**: Test components without navigating full app
- **Documentation**: Serves as living documentation for frontend team
- **QA Friendly**: Non-technical users can review components

## Jekyll (Markdown Documentation)

### Starting Jekyll

```bash
cd docs-site
bundle exec jekyll serve
```

Then visit: http://localhost:4000

### What Jekyll Shows

All markdown documentation from `docs/`:
- Architecture guide
- Patterns and conventions
- Authentication flows
- Deployment procedures
- Testing strategies
- SRE documentation

### File Structure

```
docs-site/
├── _config.yml          # Jekyll configuration
├── index.md             # Homepage
├── *.md                 # Markdown guides (copied from docs/)
├── Gemfile              # Jekyll dependencies
└── _site/               # Generated static site (after build)
```

### Adding New Documentation

1. Create `.md` file in `docs/` directory
2. Add to navigation in `_config.yml`:

```yaml
header_pages:
  - README.md
  - patterns.md
  - your-new-guide.md
```

3. Restart Jekyll server to see changes

### Updating Documentation

Documentation files are **copied** from `docs/` to `docs-site/` by the setup script. To update:

```bash
# Option 1: Manual copy
cp docs/patterns.md docs-site/patterns.md

# Option 2: Re-run setup script
./setup-docs.sh
```

### Building for Production

```bash
cd docs-site
bundle exec jekyll build
```

Static site generated in `docs-site/_site/` - ready to deploy to:
- GitHub Pages
- Netlify
- Vercel
- AWS S3
- Any static hosting

## When to Use Each System

### Use Lookbook For:

✅ Stimulus controller documentation
✅ Interactive component previews
✅ UI/UX component library
✅ Design system showcase
✅ Frontend development workflow
✅ Component testing and iteration

### Use Jekyll For:

✅ Architecture documentation
✅ Patterns and conventions
✅ Process documentation (deployment, testing, SRE)
✅ Guides and tutorials
✅ Public documentation website
✅ Searchable knowledge base

## Tips & Best Practices

### Lookbook Tips

1. **Group Related Components**: Use preview classes to organize related components
2. **Multiple States**: Create separate preview methods for different states
3. **Real Data**: Use fixtures or factories for realistic previews
4. **Accessibility**: Test keyboard navigation and screen readers in previews

### Jekyll Tips

1. **Cross-Reference**: Link between documents using relative paths
2. **Code Blocks**: Use syntax highlighting with triple backticks
3. **Table of Contents**: Add `{:toc}` for automatic TOC generation
4. **Front Matter**: Use YAML front matter for metadata

```markdown
---
layout: default
title: My Guide
---

# My Guide

Content here...
```

## Maintenance

### Updating Gems

```bash
# Update Lookbook
bundle update lookbook

# Update Jekyll (in docs-site)
cd docs-site
bundle update jekyll
```

### Troubleshooting

**Lookbook not loading?**
- Check routes.rb has Lookbook mount
- Verify lookbook gem is installed
- Check Rails server is running

**Jekyll build errors?**
- Check _config.yml syntax
- Verify all markdown files have valid front matter
- Check Ruby/Jekyll versions

## Additional Resources

- **Lookbook Docs**: https://lookbook.build/
- **Jekyll Docs**: https://jekyllrb.com/docs/
- **Project Patterns**: See docs/patterns.md
- **Frontend Guide**: See docs/frontend.md
