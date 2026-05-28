# GitHub Actions Deployment Setup

This guide explains how to set up GitHub Actions for automated deployment with native AMD64 builds.

## Why GitHub Actions?

**Problem**: Building Docker images on ARM64 Macs and cross-compiling to AMD64 for AWS App Runner is unreliable.

**Solution**: GitHub Actions runners are AMD64, so they build natively without any emulation or cross-compilation issues.

**Benefits**:
- ✅ **100% Reliable**: Native AMD64 builds, no cross-compilation
- ✅ **Automated**: Deploy on every push to main
- ✅ **Fast**: No emulation overhead
- ✅ **Consistent**: Same architecture from build to deployment
- ✅ **Auditable**: Full deployment history in GitHub

## Architecture Flow

```
Push to main branch
  ↓
GitHub Actions (AMD64 runner)
  ↓
Build Docker image (native AMD64)
  ↓
Push to ECR
  ↓
Terraform Apply
  ↓
App Runner deploys
  ↓
Smoke tests
  ↓
✅ Deployment complete
```

## Required GitHub Secrets

You need to configure 2 secrets in your GitHub repository:

### 1. AWS_ACCESS_KEY_ID

AWS access key for the `app-studio` IAM user with deployment permissions.

**Permissions Required**:
- ECR: Push images, describe repositories
- App Runner: Describe service
- RDS: Describe snapshots
- Terraform state: S3 and DynamoDB access

### 2. AWS_SECRET_ACCESS_KEY

The secret key corresponding to the AWS_ACCESS_KEY_ID.

## Setup Instructions

### Step 1: Create IAM User (if not already created)

1. Go to AWS Console → IAM → Users
2. Click "Create user"
3. User name: `github-actions-deploy`
4. Click "Next"
5. Select "Attach policies directly"
6. Attach these policies:
   - `AWSAppRunnerFullAccess` (or create a custom policy with minimal permissions)
   - `AmazonEC2ContainerRegistryPowerUser`
   - `AmazonRDSReadOnlyAccess`
7. Click "Create user"

### Step 2: Create Access Key

1. Click on the newly created user
2. Go to "Security credentials" tab
3. Click "Create access key"
4. Choose "Application running outside AWS"
5. Click "Next" → "Create access key"
6. **IMPORTANT**: Save both the Access Key ID and Secret Access Key immediately (you won't be able to see the secret again)

### Step 3: Add Secrets to GitHub

1. Go to your GitHub repository: https://github.com/YOUR_USERNAME/ThingSpaces
2. Click "Settings" → "Secrets and variables" → "Actions"
3. Click "New repository secret"
4. Add `AWS_ACCESS_KEY_ID`:
   - Name: `AWS_ACCESS_KEY_ID`
   - Value: (paste the access key ID from Step 2)
   - Click "Add secret"
5. Add `AWS_SECRET_ACCESS_KEY`:
   - Name: `AWS_SECRET_ACCESS_KEY`
   - Value: (paste the secret access key from Step 2)
   - Click "Add secret"

### Step 4: Verify Terraform Variables

The workflow needs all Terraform variables that don't have defaults. Check `terraform/variables.tf` and ensure you have one of:

**Option A: Use terraform.tfvars** (recommended)
Create `terraform/terraform.tfvars` with all required values (this file is gitignored).

**Option B: Set as GitHub Secrets**
For sensitive variables, add them as GitHub secrets with `TF_VAR_` prefix:
- `TF_VAR_database_password`
- `TF_VAR_rails_master_key`
- `TF_VAR_google_oauth_client_id`
- `TF_VAR_google_oauth_client_secret`
- `TF_VAR_github_oauth_client_id`
- `TF_VAR_github_oauth_client_secret`

### Step 5: Test the Workflow

1. Make a small change to your code
2. Commit and push to main:
   ```bash
   git add .
   git commit -m "Test GitHub Actions deployment"
   git push origin main
   ```
3. Go to GitHub → Actions tab
4. Watch the deployment progress
5. Verify at https://thingspaces.com

## Workflow Triggers

The workflow runs on:

1. **Push to main**: Automatic deployment on every merge/push
2. **Manual dispatch**: Go to Actions → Deploy to Production → "Run workflow"

## Workflow Steps

1. **Pre-deployment validation**: Check AWS credentials, ECR, Terraform config
2. **Build Docker image**: Native AMD64 build on GitHub runners
3. **Verify architecture**: Ensure single-arch AMD64 (not multi-arch)
4. **Push to ECR**: Push timestamped and `latest` tags
5. **Verify ECR manifest**: Ensure no multi-arch manifests
6. **Database safety checks**: Check for automated backups
7. **Terraform apply**: Deploy infrastructure and trigger App Runner update
8. **Wait for deployment**: Poll App Runner until RUNNING status
9. **Smoke tests**: Test /up endpoint and home page
10. **Deployment summary**: Show results

## Monitoring Deployments

### View Deployment Status

1. **GitHub Actions tab**: See real-time progress and logs
2. **App Runner console**: Check service status
3. **CloudWatch logs**: View application logs

### Check Deployment History

```bash
# From local machine
rails aws:operations

# From GitHub Actions logs
# Each workflow run shows full deployment details
```

## Troubleshooting

### Deployment Fails at "Wait for App Runner"

**Symptom**: Workflow times out waiting for RUNNING status

**Cause**: App Runner failed to pull image or start container

**Solution**:
1. Check App Runner logs in AWS Console
2. Verify image was pushed correctly to ECR
3. Check for application startup errors

### ECR Push Fails

**Symptom**: Error pushing to ECR

**Cause**: AWS credentials invalid or insufficient permissions

**Solution**:
1. Verify GitHub secrets are set correctly
2. Check IAM user has ECR permissions
3. Verify ECR repository exists

### Terraform Apply Fails

**Symptom**: Terraform errors during deployment

**Cause**: Missing variables or state issues

**Solution**:
1. Verify all TF_VAR_* secrets are set
2. Check terraform/terraform.tfvars exists (if using Option A)
3. Run `terraform plan` locally to debug

### Smoke Tests Fail

**Symptom**: /up or home page returns errors

**Cause**: Application startup issues

**Solution**:
1. Check CloudWatch logs for errors
2. Verify database migrations ran successfully
3. Check environment variables in App Runner

## Rollback Procedure

If a deployment fails, GitHub Actions will show the error. To rollback:

1. Find the previous successful deployment timestamp from Actions logs
2. Run locally:
   ```bash
   cd terraform
   terraform apply -auto-approve -var='deploy_timestamp=PREVIOUS_TIMESTAMP'
   ```

## Best Practices

1. **Always push to main from clean state**: Commit all changes before pushing
2. **Watch the deployment**: Monitor GitHub Actions logs for issues
3. **Test locally first**: Use `bin/dev` to verify changes before deploying
4. **Use semantic commits**: Clear commit messages help track deployments
5. **Monitor smoke tests**: Ensure they pass before considering deployment successful

## Security Notes

- **Never commit AWS credentials**: Use GitHub secrets only
- **Rotate access keys regularly**: Change IAM user credentials every 90 days
- **Use minimal IAM permissions**: Grant only what's needed for deployment
- **Enable 2FA on GitHub**: Protect repository settings and secrets
- **Review workflow changes**: Any changes to `.github/workflows/` should be reviewed carefully

## Additional Resources

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [AWS App Runner Documentation](https://docs.aws.amazon.com/apprunner/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Project Deployment Guide](deployment.md)
