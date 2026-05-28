# S3 Photo Uploads Configuration

## Overview

This document describes the infrastructure setup for production photo uploads using Amazon S3 and Active Storage.

## Architecture

**Storage Flow:**
```
User Upload → Rails Active Storage → AWS S3 Bucket
                                      ↓
                                  (Encrypted, Versioned, Private)
```

**Key Components:**
- **S3 Bucket**: `thing-spaces-production-uploads` (auto-generated name)
- **IAM Role**: App Runner instance role with S3 read/write permissions
- **Active Storage**: Rails 8 built-in file attachment system
- **Authentication**: IAM role-based (no access keys needed)

## Files Modified

### Application Code

1. **Gemfile** - Added AWS SDK gem
   ```ruby
   gem "aws-sdk-s3", require: false
   ```

2. **config/storage.yml** - Configured S3 service
   ```yaml
   amazon:
     service: S3
     region: <%= ENV.fetch("AWS_REGION", "us-east-1") %>
     bucket: <%= ENV.fetch("S3_BUCKET_NAME") %>
   ```

3. **config/environments/production.rb** - Set Active Storage to use S3
   ```ruby
   config.active_storage.service = :amazon
   ```

### Infrastructure (Terraform)

4. **terraform/variables.tf** - Added S3 bucket name variable
   ```hcl
   variable "s3_bucket_name" {
     description = "S3 bucket name for Active Storage uploads"
     type        = string
     default     = ""  # Auto-generated if empty
   }
   ```

5. **terraform/main.tf** - Added resources:
   - S3 bucket with encryption and versioning
   - Public access block (bucket is private)
   - CORS configuration for future direct uploads
   - Lifecycle rules (delete old versions after 30 days)
   - IAM policy granting App Runner S3 access
   - Environment variables for S3 configuration

6. **terraform/outputs.tf** - Added S3 bucket outputs
   - Bucket name
   - Bucket ARN
   - Bucket region

## S3 Bucket Configuration

### Security Features

✅ **Encryption**: AES256 server-side encryption enabled by default
✅ **Private Access**: Block all public access (no public URLs)
✅ **Versioning**: Enabled for accidental deletion protection
✅ **IAM-Based Auth**: No access keys stored in app (uses IAM role)

### Lifecycle Management

- **Old Versions**: Automatically deleted after 30 days
- **Current Files**: Retained indefinitely (manual cleanup needed)

### CORS Configuration

Configured for future direct uploads from browser:
- Allowed origins: `*.amazonaws.com`, `thingspaces.com`, `*.thingspaces.com`
- Allowed methods: GET, PUT, POST, DELETE, HEAD
- Max age: 3000 seconds

## IAM Permissions

App Runner instance role has permissions to:
- `s3:PutObject` - Upload new photos
- `s3:GetObject` - Retrieve photos for display
- `s3:DeleteObject` - Remove photos when user links deleted
- `s3:ListBucket` - List bucket contents

## Deployment Steps

### 1. Install AWS SDK Gem

```bash
bundle install
```

### 2. Apply Terraform Changes

```bash
cd terraform
terraform plan   # Review changes
terraform apply  # Create S3 bucket and IAM policies
```

**Expected Resources Created:**
- 1 S3 bucket
- 1 S3 bucket versioning configuration
- 1 S3 public access block
- 1 S3 encryption configuration
- 1 S3 CORS configuration
- 1 S3 lifecycle rule
- 1 IAM policy for S3 access
- 1 IAM role policy attachment

### 3. Deploy Application

```bash
cd ..
rails aws:deploy
```

The deployment script will:
- Build Docker image with `aws-sdk-s3` gem
- Push to ECR
- Deploy to App Runner with S3 environment variables

## Environment Variables

App Runner automatically receives:

```bash
AWS_REGION=us-east-1
S3_BUCKET_NAME=thing-spaces-production-uploads
```

These are set via Terraform and injected at runtime.

## Verification

### 1. Check Terraform Outputs

```bash
cd terraform
terraform output s3_bucket_name
terraform output s3_bucket_region
```

### 2. Test Upload in Production

1. Visit production site and log in
2. Go to user link generator
3. Upload a photo with a new link
4. Verify photo displays correctly
5. Check S3 console to confirm file was uploaded

### 3. Monitor CloudWatch Logs

```bash
rails aws:logs
```

Look for Active Storage messages:
- ✅ `Uploaded file to key: ...` (success)
- ❌ `Aws::S3::Errors::...` (permission issues)

## Troubleshooting

### Issue: "Access Denied" errors

**Cause**: IAM permissions not applied correctly

**Fix:**
```bash
cd terraform
terraform apply  # Re-apply IAM policies
```

### Issue: "Bucket does not exist"

**Cause**: S3 bucket not created or environment variable missing

**Fix:**
```bash
cd terraform
terraform output s3_bucket_name  # Verify bucket exists
terraform apply                   # Recreate if missing
```

### Issue: Photos not displaying after upload

**Cause**: Rails not configured to use S3 service

**Fix:**
Check `config/environments/production.rb`:
```ruby
config.active_storage.service = :amazon  # Should be :amazon, not :local
```

### Issue: CORS errors when uploading

**Cause**: CORS configuration needs adjustment

**Fix:**
Update allowed origins in `terraform/main.tf`:
```hcl
allowed_origins = ["https://your-actual-domain.com"]
```

## Cost Estimation

**S3 Storage Costs (us-east-1):**
- Storage: $0.023 per GB/month
- PUT requests: $0.005 per 1,000 requests
- GET requests: $0.0004 per 1,000 requests

**Example Monthly Cost:**
- 1,000 photos at 2MB each = 2GB storage = **$0.05/month**
- 5,000 uploads + 50,000 views = **$0.05/month**
- **Total: ~$0.10/month** for low traffic

**Free Tier (first 12 months):**
- 5GB storage
- 20,000 GET requests
- 2,000 PUT requests

## Maintenance

### Manual Cleanup (if needed)

Delete old photos manually:
```bash
aws s3 ls s3://thing-spaces-production-uploads/
aws s3 rm s3://thing-spaces-production-uploads/old-file-key
```

### Backup Strategy

S3 versioning provides automatic backups:
- Accidental deletions can be recovered within 30 days
- Consider cross-region replication for disaster recovery

## Security Considerations

✅ **No Public Access**: All photos private, served through Rails app
✅ **Encryption**: Data encrypted at rest (AES256)
✅ **IAM Roles**: No hardcoded credentials in application
✅ **HTTPS Only**: All uploads and downloads over TLS
✅ **Signed URLs**: Future enhancement for direct browser uploads

## Future Enhancements

1. **Direct Browser Uploads**: Use Active Storage Direct Uploads to bypass Rails server
2. **Image Processing**: Add `image_processing` gem for thumbnails and variants
3. **CDN Integration**: Use CloudFront for faster global delivery
4. **Cross-Region Replication**: Replicate bucket to secondary region for DR

## References

- [Active Storage Overview](https://guides.rubyonrails.org/active_storage_overview.html)
- [AWS SDK for Ruby - S3](https://docs.aws.amazon.com/sdk-for-ruby/v3/api/Aws/S3.html)
- [S3 Security Best Practices](https://docs.aws.amazon.com/AmazonS3/latest/userguide/security-best-practices.html)
- [App Runner IAM Roles](https://docs.aws.amazon.com/apprunner/latest/dg/security-iam-service-with-iam.html)
