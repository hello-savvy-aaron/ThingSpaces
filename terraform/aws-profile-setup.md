# AWS CLI Profile Setup for App Studio

## Account Information
- **Account ID**: 320214163020
- **Profile Name**: app-studio

## Setup Instructions

### Option 1: Configure Manually

Run this command and follow the prompts:

```bash
aws configure --profile app-studio
```

You'll be asked for:
- **AWS Access Key ID**: [Your access key for account 320214163020]
- **AWS Secret Access Key**: [Your secret key]
- **Default region**: us-east-1
- **Default output format**: json

### Option 2: Edit Config Files Directly

Add to `~/.aws/config`:
```ini
[profile app-studio]
region = us-east-1
output = json
```

Add to `~/.aws/credentials`:
```ini
[app-studio]
aws_access_key_id = YOUR_ACCESS_KEY_ID
aws_secret_access_key = YOUR_SECRET_ACCESS_KEY
```

## Verify Profile Setup

Test the profile:
```bash
aws sts get-caller-identity --profile app-studio
```

Should return:
```json
{
    "UserId": "...",
    "Account": "320214163020",
    "Arn": "..."
}
```

## Using the Profile

### With Terraform
```bash
export AWS_PROFILE=app-studio
cd terraform
terraform init
terraform plan
```

### With AWS CLI
```bash
aws ec2 describe-vpcs --profile app-studio
```

### Set as Default (Optional)
```bash
export AWS_PROFILE=app-studio
# Add to ~/.zshrc or ~/.bashrc to make permanent
echo 'export AWS_PROFILE=app-studio' >> ~/.zshrc
```
