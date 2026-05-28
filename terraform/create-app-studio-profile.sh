#!/bin/bash
# Create AWS CLI profile for App Studio account (320214163020)

echo "==================================="
echo "App Studio AWS Profile Setup"
echo "Account: 320214163020"
echo "==================================="
echo
echo "You need to create access keys for the IAM user 'admin'."
echo
echo "Steps:"
echo "1. Go to: https://320214163020.signin.aws.amazon.com/console"
echo "2. Login with:"
echo "   Username: admin"
echo "   Password: Ilove2aws!"
echo
echo "3. Go to IAM > Users > admin > Security credentials"
echo "4. Click 'Create access key'"
echo "5. Choose 'Command Line Interface (CLI)'"
echo "6. Copy the Access Key ID and Secret Access Key"
echo
echo "Then come back here and paste them when prompted."
echo
echo "==================================="
echo

# Prompt for access keys
read -p "Have you created the access keys? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  echo "Please create access keys first, then run this script again."
  exit 1
fi

echo
read -p "Enter Access Key ID: " ACCESS_KEY_ID
read -s -p "Enter Secret Access Key: " SECRET_ACCESS_KEY
echo
echo

# Create/update AWS credentials file
mkdir -p ~/.aws

# Check if credentials file exists
if [ ! -f ~/.aws/credentials ]; then
  touch ~/.aws/credentials
fi

# Add app-studio profile to credentials
if grep -q "\[app-studio\]" ~/.aws/credentials; then
  echo "Updating existing app-studio profile in ~/.aws/credentials"
  # Remove old app-studio section
  sed -i.bak '/\[app-studio\]/,/^$/d' ~/.aws/credentials
else
  echo "Adding app-studio profile to ~/.aws/credentials"
fi

cat >> ~/.aws/credentials << EOF

[app-studio]
aws_access_key_id = $ACCESS_KEY_ID
aws_secret_access_key = $SECRET_ACCESS_KEY
EOF

# Update config file
if [ ! -f ~/.aws/config ]; then
  touch ~/.aws/config
fi

if grep -q "\[profile app-studio\]" ~/.aws/config; then
  echo "Updating existing app-studio profile in ~/.aws/config"
  sed -i.bak '/\[profile app-studio\]/,/^$/d' ~/.aws/config
else
  echo "Adding app-studio profile to ~/.aws/config"
fi

cat >> ~/.aws/config << EOF

[profile app-studio]
region = us-east-1
output = json
EOF

echo
echo "✅ Profile created successfully!"
echo
echo "Testing profile..."
echo

# Test the profile
ACCOUNT_ID=$(aws sts get-caller-identity --profile app-studio --query Account --output text 2>/dev/null || echo "")

if [ "$ACCOUNT_ID" == "320214163020" ]; then
  echo "✅ SUCCESS! Connected to account: $ACCOUNT_ID"
  echo
  echo "You can now use: export AWS_PROFILE=app-studio"
else
  echo "❌ Failed to connect. Account returned: $ACCOUNT_ID"
  echo "Please verify your access keys are correct."
  exit 1
fi
