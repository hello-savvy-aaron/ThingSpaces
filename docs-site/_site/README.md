# Documentation Setup

This directory contains the Jekyll-based documentation site.

## Development

```bash
cd docs-site
bundle install
bundle exec jekyll serve
```

Visit: http://localhost:4000

## Build for Production

```bash
bundle exec jekyll build
```

Static site generated in `_site/` directory.

## Deploy to GitHub Pages

1. Push to GitHub
2. Enable GitHub Pages in repository settings
3. Set source to `docs-site` folder (or gh-pages branch)

## Component Documentation (Lookbook)

For interactive Stimulus controller and component documentation:

```bash
# Start Rails server
bin/dev

# Visit Lookbook
open http://localhost:3000/lookbook
```

Lookbook previews are in `test/components/previews/`.
