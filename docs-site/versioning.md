# Version Management

ThingSpaces uses **4-Digit Semantic Versioning** with automatic BUILD number incrementing.

## Version Format

`MAJOR.MINOR.PATCH.BUILD`

- **MAJOR** (1.0.0.0): Breaking changes, incompatible API changes
- **MINOR** (0.2.0.0): New features, backward-compatible
- **PATCH** (0.1.1.0): Bug fixes, backward-compatible
- **BUILD** (0.1.0.5): Auto-incremented on every git commit

## How It Works

### Automatic Versioning

A git pre-commit hook automatically increments the BUILD number on every commit:

```bash
git commit -m "Your changes"
# Output: ✅ Auto-incremented version: 0.1.0.1 → 0.1.0.2
```

**Version Progression**:
- `0.1.0.1` → `0.1.0.2` → `0.1.0.3` ... → `0.1.0.9` → `0.1.0.10` → `0.1.0.11`

### Manual Version Bumps

For significant releases, manually bump PATCH, MINOR, or MAJOR:

```bash
# Bug fix release (resets BUILD to 0)
bundle exec rake version:bump_patch  # 0.1.0.5 → 0.1.1.0

# New feature release (resets PATCH and BUILD to 0)
bundle exec rake version:bump_minor  # 0.1.0.5 → 0.2.0.0

# Breaking changes (resets all to 0)
bundle exec rake version:bump_major  # 0.1.0.5 → 1.0.0.0
```

## Command Reference

### View Current Version

```bash
cat VERSION                          # Quick check: 0.1.0.2
bundle exec rake version             # Detailed version info
```

### Manual Bumping (Rarely Needed)

```bash
bundle exec rake bump                 # Bump build (also automatic)
bundle exec rake version:bump_build   # 0.1.0.1 → 0.1.0.2
bundle exec rake version:bump_patch   # 0.1.0.5 → 0.1.1.0
bundle exec rake version:bump_minor   # 0.1.0.5 → 0.2.0.0
bundle exec rake version:bump_major   # 0.1.0.5 → 1.0.0.0
bundle exec rake version:set[1.2.3.4] # Set specific version
```

### Git Tagging

```bash
bundle exec rake version:tag  # Create git tag v0.1.0.5
git push origin v0.1.0.5      # Push tag to remote
```

## Workflow Examples

### Normal Development

```bash
# Make changes
git add .
git commit -m "Add new feature"
# ✅ Auto-incremented version: 0.1.0.5 → 0.1.0.6

git push origin main
./deploy.sh  # Deploy version 0.1.0.6
```

### Bug Fix Release

```bash
# Bump PATCH for bug fix release
bundle exec rake version:bump_patch  # 0.1.0.15 → 0.1.1.0

# Commit and deploy
git add VERSION
git commit -m "Release v0.1.1: Bug fixes"
# ✅ Auto-incremented version: 0.1.1.0 → 0.1.1.1

bundle exec rake version:tag  # Create v0.1.1.1 tag
git push origin main
git push origin v0.1.1.1
./deploy.sh
```

### Feature Release

```bash
# Bump MINOR for new feature release
bundle exec rake version:bump_minor  # 0.1.5.20 → 0.2.0.0

# Commit and deploy
git add VERSION
git commit -m "Release v0.2.0: New dashboard"
# ✅ Auto-incremented version: 0.2.0.0 → 0.2.0.1

bundle exec rake version:tag  # Create v0.2.0.1 tag
git push origin main
git push origin v0.2.0.1
./deploy.sh
```

## Version Display

The current version appears in:

- **Homepage Footer**: `v0.1.0.2`
- **Health Endpoint**: `/health`
- **Application Logs**: Included in deployment metadata
- **Git Commit Info**: Displayed alongside version in footer

## Pre-Commit Hook

The pre-commit hook is located at `.git/hooks/pre-commit` and automatically:

1. Reads the current VERSION file
2. Parses the MAJOR.MINOR.PATCH.BUILD components
3. Increments the BUILD number by 1
4. Writes the new version to VERSION file
5. Stages the VERSION file (`git add VERSION`)
6. Displays success message

### Disabling Auto-Increment (Not Recommended)

If you need to skip the hook for a single commit:

```bash
git commit -m "Your message" --no-verify
```

**⚠️ Warning**: This will prevent version incrementing and is not recommended for normal development.

## Best Practices

✅ **DO**:
- Trust the automatic versioning system
- Let BUILD increment naturally with every commit
- Manually bump PATCH/MINOR/MAJOR for significant releases
- Create git tags for production releases
- Use semantic meaning for version bumps

❌ **DON'T**:
- Edit VERSION file manually (use rake tasks)
- Disable the pre-commit hook
- Skip commits to avoid version bumps
- Worry about BUILD number getting "too high"

## Troubleshooting

### Pre-Commit Hook Not Running

```bash
# Verify hook exists and is executable
ls -la .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
```

### Version Not Incrementing

```bash
# Check hook output
git commit -m "Test"
# Should see: ✅ Auto-incremented version: X.X.X.X → X.X.X.Y

# If no output, check hook file
cat .git/hooks/pre-commit
```

### Manual Version Reset

```bash
# Set specific version if needed
bundle exec rake version:set[0.1.0.1]
git add VERSION
git commit -m "Reset version"
# ✅ Auto-incremented version: 0.1.0.1 → 0.1.0.2
```

## Rationale

### Why 4 Digits?

- **MAJOR.MINOR.PATCH**: Standard semantic versioning for release planning
- **BUILD**: Automatic tracking of every code change
- **Benefits**:
  - Every commit has a unique version
  - Easy to identify which build is deployed
  - Clear audit trail of changes
  - No manual version management needed
  - Builds increment indefinitely without rollover issues

### Why Auto-Increment?

- **Consistency**: Never forget to bump version
- **Traceability**: Every commit = unique version
- **Simplicity**: No manual intervention needed
- **Auditability**: Easy to track deployments and changes

## References

- `VERSION` - Version file (project root)
- `lib/tasks/version.rake` - Rake tasks for version management
- `.git/hooks/pre-commit` - Auto-increment hook
- `config/application.rb` - Version loaded into Rails app
