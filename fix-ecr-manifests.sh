#!/bin/bash
#
# Fix ECR Multi-Arch Manifest Issue
# This script removes problematic multi-arch manifests from ECR
#

set -e

ECR_REPO="thing-spaces-production"
AWS_REGION="us-east-1"
AWS_PROFILE="app-studio"

echo "================================"
echo "ECR Manifest Cleanup"
echo "================================"

echo ""
echo "📋 Current images in ECR:"
aws --profile $AWS_PROFILE ecr describe-images \
  --repository-name $ECR_REPO \
  --region $AWS_REGION \
  --output table

echo ""
echo "⚠️  This will delete ALL images with multi-arch manifests"
echo "   Single-arch ARM64 images will be preserved"
echo ""
read -p "Continue? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Aborted."
    exit 0
fi

echo ""
echo "🔍 Scanning for multi-arch manifests..."

# Get all image digests
DIGESTS=$(aws --profile $AWS_PROFILE ecr describe-images \
  --repository-name $ECR_REPO \
  --region $AWS_REGION \
  --query 'imageDetails[*].imageDigest' \
  --output text)

for digest in $DIGESTS; do
    # Check manifest type
    MANIFEST_TYPE=$(aws --profile $AWS_PROFILE ecr describe-images \
      --repository-name $ECR_REPO \
      --region $AWS_REGION \
      --image-ids imageDigest=$digest \
      --query 'imageDetails[0].imageManifestMediaType' \
      --output text)

    if [[ "$MANIFEST_TYPE" == *"index"* ]]; then
        TAGS=$(aws --profile $AWS_PROFILE ecr describe-images \
          --repository-name $ECR_REPO \
          --region $AWS_REGION \
          --image-ids imageDigest=$digest \
          --query 'imageDetails[0].imageTags' \
          --output text)

        echo "   Found multi-arch manifest:"
        echo "   Digest: $digest"
        echo "   Tags: $TAGS"
        echo "   Type: $MANIFEST_TYPE"

        # Delete the image
        aws --profile $AWS_PROFILE ecr batch-delete-image \
          --repository-name $ECR_REPO \
          --region $AWS_REGION \
          --image-ids imageDigest=$digest

        echo "   ✅ Deleted"
        echo ""
    fi
done

echo "================================"
echo "✅ Cleanup Complete"
echo "================================"
echo ""
echo "Run ./deploy.sh to push a clean ARM64-only image"
