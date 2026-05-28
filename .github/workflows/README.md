# GitHub Actions Workflows

This directory contains GitHub Actions workflows for automated CI/CD.

**Last Updated**: 2025-10-14
**Status**: ✅ Workflows configured with native AMD64 builds and Corepack support

## Workflows

### `deploy.yml` - Production Deployment

Automatically deploys to AWS App Runner on every push to `main` branch.

**Features**:
- ✅ Native AMD64 builds (no cross-compilation)
- ✅ Pre-deployment validation
- ✅ Database safety checks
- ✅ Terraform deployment
- ✅ Post-deployment smoke tests
- ✅ Automatic rollback alerts

**Triggers**:
- Push to `main` branch
- Manual workflow dispatch (Actions tab → Run workflow)

## Setup Checklist

Before the workflow can run, you need to configure GitHub secrets:

### Required Secrets

Configure these in: `Settings → Secrets and variables → Actions`

- [ ] `AWS_ACCESS_KEY_ID` - AWS access key for deployment
- [ ] `AWS_SECRET_ACCESS_KEY` - AWS secret key for deployment

### Optional Secrets (if using terraform.tfvars)

If not using `terraform/terraform.tfvars`, add these as secrets:

- [ ] `TF_VAR_database_password`
- [ ] `TF_VAR_rails_master_key`
- [ ] `TF_VAR_google_oauth_client_id`
- [ ] `TF_VAR_google_oauth_client_secret`
- [ ] `TF_VAR_github_oauth_client_id`
- [ ] `TF_VAR_github_oauth_client_secret`

## Quick Start

1. **Configure secrets** (one-time setup):
   - Go to repository Settings → Secrets and variables → Actions
   - Add `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`

2. **Push to main to deploy**:
   ```bash
   git push origin main
   ```

3. **Monitor deployment**:
   - Go to Actions tab
   - Click on the latest workflow run
   - Watch the deployment progress

4. **Verify deployment**:
   - Wait for all steps to complete (green checkmarks)
   - Check the deployment summary at the bottom
   - Visit https://thingspaces.com to verify

## Troubleshooting

### Workflow doesn't run

**Problem**: No workflow appears after pushing to main

**Solution**:
- Verify `.github/workflows/deploy.yml` exists on main branch
- Check repository Settings → Actions → Allow all actions

### AWS credentials error

**Problem**: "ERROR: AWS credentials not valid"

**Solution**:
- Verify secrets are set correctly (no extra spaces)
- Check IAM user has required permissions
- Try regenerating access keys

### Terraform errors

**Problem**: Terraform apply fails

**Solution**:
- Check all required Terraform variables are set
- Verify `terraform/terraform.tfvars` exists (or secrets are set)
- Run `terraform plan` locally to debug

### Deployment timeout

**Problem**: "Deployment took longer than expected"

**Solution**:
- Check App Runner logs in AWS Console
- Verify image was pushed to ECR successfully
- Check for application startup errors in CloudWatch

## Workflow Steps

The deployment workflow performs these steps:

1. **Pre-deployment validation** - Verify AWS credentials, ECR, Terraform
2. **Build Docker image** - Native AMD64 build on GitHub runners
3. **Verify architecture** - Ensure single-arch AMD64 (not multi-arch)
4. **Push to ECR** - Push timestamped and `:latest` tags
5. **Verify ECR manifest** - Ensure no multi-arch manifests
6. **Database safety checks** - Check for automated backups
7. **Terraform apply** - Deploy infrastructure and trigger App Runner
8. **Wait for deployment** - Poll App Runner until RUNNING
9. **Smoke tests** - Test /up and home page endpoints
10. **Deployment summary** - Show results and metrics

## Monitoring

### View deployment logs

1. Go to repository Actions tab
2. Click on workflow run
3. Click on job name to see detailed logs
4. Each step shows real-time output

### Check deployment status

```bash
# From local machine
rails aws:status
rails aws:operations
```

### View application logs

Check CloudWatch logs in AWS Console for application output.

## Security

- Never commit AWS credentials to git
- Use GitHub secrets for all sensitive values
- Rotate access keys every 90 days
- Enable 2FA on GitHub account
- Review workflow changes carefully

## CI/CD Workflow

### `ci.yml` - Continuous Integration

Runs on every push and pull request to `main` branch.

**Test Suite**:
- ✅ Ruby 3.4.6 with bundler caching
- ✅ Node.js 20.9.0 with Corepack-enabled Yarn 4.10.3
- ✅ PostgreSQL 16 service container
- ✅ Parallel test execution
- ✅ Code coverage reporting

**Quality Checks**:
- ✅ RuboCop linting
- ✅ Brakeman security scanning
- ✅ Deployment readiness gate

## Additional Resources

- [Complete Setup Guide](../../docs/github-actions-setup.md)
- [Deployment Documentation](../../docs/deployment.md)
- [AWS App Runner Documentation](https://docs.aws.amazon.com/apprunner/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
