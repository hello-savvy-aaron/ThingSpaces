# ThingSpaces Deployment Guide

## Overview

ThingSpaces deploys automatically to AWS App Runner using GitHub Actions on every push to the `main` branch.

**Deployment flow:**
```
Push to main → GitHub Actions → Build Docker image → Push to ECR → Terraform apply → App Runner deploys → Smoke tests → ✅ Done
```

**Deployment time:** 5-10 minutes from push to live.

---

## Prerequisites

### One-Time Setup

Complete the [GitHub Actions Setup Guide](github-actions-setup.md) to configure:

1. AWS IAM user with deployment permissions
2. GitHub repository secrets (AWS credentials + Terraform variables)
3. Terraform S3 backend for state management

**This setup is required once per project.** After configuration, all deployments are automatic.

---

## Deploying to Production

### Standard Deployment

```bash
# 1. Make your changes and commit
git add .
git commit -m "Your changes"

# 2. Push to main branch
git push origin main
```

That's it. GitHub Actions will automatically:
- Build Docker image (native AMD64 on GitHub runners)
- Push to ECR with timestamp tag
- Apply Terraform changes
- Wait for App Runner deployment
- Run smoke tests on https://thingspaces.com

### Manual Trigger

If you need to deploy without pushing new code:

1. Go to GitHub: **Actions** → **Deploy to Production**
2. Click **Run workflow** → **Run workflow**

---

## Monitoring Deployments

### Watch Deployment Progress

**GitHub Actions** (recommended):
1. Go to your repository on GitHub
2. Click **Actions** tab
3. Click the running workflow
4. Watch real-time logs for each step

**Local commands:**
```bash
# Check App Runner service status
rails aws:status

# View recent deployment history
rails aws:operations

# Check current version
cat VERSION
```

### Deployment Steps

The GitHub Actions workflow executes these steps:

1. **Pre-deployment validation** - Check AWS credentials and Terraform config
2. **Build Docker image** - Native AMD64 build on GitHub runners
3. **Verify architecture** - Ensure correct architecture
4. **Push to ECR** - Upload image with timestamp and `:latest` tags
5. **Verify ECR manifest** - Confirm image was pushed correctly
6. **Database safety checks** - Verify automated backups exist
7. **Terraform apply** - Deploy infrastructure and trigger App Runner update
8. **Wait for deployment** - Poll App Runner until RUNNING status
9. **Smoke tests** - Test `/up` endpoint and home page
10. **Deployment summary** - Display results and version info

---

## Version Management

ThingSpaces uses **4-digit semantic versioning**: `MAJOR.MINOR.PATCH.BUILD`

**Automatic version incrementing:**
- Every commit automatically increments the BUILD number
- Example: `0.1.0.69` → `0.1.0.70`

**Manual version bumping** (for releases):
```bash
# Bug fix release
bundle exec rake version:bump_patch  # 0.1.0.15 → 0.1.1.0

# New feature release
bundle exec rake version:bump_minor  # 0.1.5.20 → 0.2.0.0

# Breaking changes
bundle exec rake version:bump_major  # 0.1.5.20 → 1.0.0.0

# Create git tag for release
bundle exec rake version:tag
git push origin v0.1.1.0
```

See [versioning.md](versioning.md) for comprehensive guide.

---

## Common Issues

### Deployment Fails at "Wait for App Runner"

**Symptom:** Workflow times out waiting for RUNNING status

**Check:**
1. View App Runner logs in AWS Console
2. Look for application startup errors in CloudWatch
3. Verify database connectivity

**Common causes:**
- Database migrations failing
- Missing environment variables
- Application startup errors

### Smoke Tests Fail

**Symptom:** `/up` or home page returns errors after deployment

**Check:**
1. CloudWatch logs for application errors
2. Database migration status
3. Environment variables in App Runner configuration

**Fix:**
```bash
# Check logs
rails aws:logs

# Verify service status
rails aws:status
```

### Terraform Apply Fails

**Symptom:** Terraform errors during deployment

**Check:**
1. Verify all `TF_VAR_*` secrets are set in GitHub
2. Check Terraform state in S3 backend
3. Review Terraform error message in GitHub Actions logs

**Fix:** Missing variables are the most common issue. See [GitHub Actions Setup](github-actions-setup.md) for required secrets.

### ECR Push Fails

**Symptom:** Error pushing Docker image to ECR

**Check:**
1. AWS credentials in GitHub secrets
2. ECR repository exists: `thing-spaces-production`
3. IAM user has ECR push permissions

---

## Rollback Procedure

If a deployment causes issues:

### Option 1: Revert the Commit

```bash
# Revert the problematic commit
git revert HEAD

# Push to trigger automatic rollback deployment
git push origin main
```

### Option 2: Manual Terraform Rollback

```bash
# Find previous successful deployment timestamp from GitHub Actions logs
# Example: 20250114-153045

# Rollback to previous version
cd terraform
AWS_PROFILE=app-studio terraform apply -auto-approve \
  -var='deploy_timestamp=20250114-153045' \
  -var='image_tag=20250114-153045'
```

---

## Emergency Procedures

### GitHub Actions Unavailable

If GitHub Actions is down and you need to deploy immediately:

**⚠️ USE ONLY IN EMERGENCIES** - This method is less reliable than GitHub Actions.

```bash
# From project root
./deploy.sh
```

This script will:
- Build Docker image locally
- Push to ECR
- Deploy via Terraform

**Note:** Local builds on ARM64 Macs may have cross-compilation issues. Use GitHub Actions for reliable deployments.

### App Runner Service Unresponsive

```bash
# Force restart via Terraform
cd terraform
AWS_PROFILE=app-studio terraform apply -auto-approve \
  -var='deploy_timestamp='$(date +%Y%m%d-%H%M%S)
```

---

## Infrastructure Management

### View Infrastructure Status

```bash
cd terraform
AWS_PROFILE=app-studio terraform show
```

### Update Environment Variables

Environment variables are managed via Terraform and AWS Secrets Manager.

**For non-sensitive variables:**
1. Update `terraform/main.tf` - `runtime_environment_variables` section
2. Push to main branch (automatic deployment)

**For sensitive variables (secrets):**
```bash
# Update Rails master key
aws --profile app-studio secretsmanager update-secret \
  --secret-id thing-spaces-production-rails-master-key \
  --secret-string "new_master_key"

# Update OAuth credentials
aws --profile app-studio secretsmanager update-secret \
  --secret-id thing-spaces-production-oauth-credentials \
  --secret-string '{"google_client_id":"xxx","google_client_secret":"yyy",...}'
```

### Database Operations

**Migrations:** Run automatically during App Runner deployment (via `docker-entrypoint.sh`).

**Manual migration** (emergency only):
```bash
# Requires App Runner CLI access or bastion host
# This is rarely needed as migrations run automatically
```

---

## Best Practices

### Before Deploying

✅ Test locally with `bin/dev`
✅ Run test suite: `bin/rails test`
✅ Check code quality: `bundle exec rubocop`
✅ Verify migrations run successfully locally
✅ Ensure version auto-incremented (happens on commit)

### After Deploying

✅ Monitor GitHub Actions workflow for errors
✅ Watch smoke tests pass
✅ Check App Runner status: `rails aws:status`
✅ Verify application at https://thingspaces.com
✅ Monitor CloudWatch logs for errors

### Deployment Timing

- **Feature releases:** Deploy during business hours for quick issue response
- **Bug fixes:** Deploy as soon as tested and approved
- **Major changes:** Deploy on Friday afternoon... just kidding, never do that

---

## Additional Resources

- [GitHub Actions Setup Guide](github-actions-setup.md) - One-time configuration
- [Terraform README](../terraform/README.md) - Infrastructure details
- [Architecture Guide](architecture.md) - System architecture overview
- [Versioning Guide](versioning.md) - Version management details
