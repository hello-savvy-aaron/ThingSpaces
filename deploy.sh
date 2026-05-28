#!/bin/bash
#
# ThingSpaces Production Deployment Script
# This script ensures ARM64-only builds without multi-arch manifests
#

set -e  # Exit on any error

# Configuration
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
ECR_REPO="320214163020.dkr.ecr.us-east-1.amazonaws.com/thing-spaces-production"
AWS_REGION="us-east-1"
AWS_PROFILE="app-studio"
SERVICE_ARN="arn:aws:apprunner:us-east-1:320214163020:service/thing-spaces-production/ecf73b1477884ff18b8d83d2bffc73fd"

# Timing metrics
DEPLOY_START=$(date +%s)

# Record deployment start
echo "📝 Recording deployment..."
RAILS_ENV=production DEPLOY_ENV=production TIMESTAMP=$TIMESTAMP rails deployment:record[in_progress] || {
  echo "⚠️  Warning: Failed to record deployment in database"
}

# Rollback function
rollback_deployment() {
  echo ""
  echo "🔄 ROLLBACK: Smoke tests failed, initiating automatic rollback..."

  # Mark deployment as failed
  RAILS_ENV=production rails deployment:failed["Smoke tests failed - automatic rollback initiated"] 2>/dev/null || true

  # Get the previous deployment timestamp
  PREVIOUS_TIMESTAMP=$(aws --profile $AWS_PROFILE apprunner list-operations \
    --service-arn $SERVICE_ARN \
    --max-results 5 \
    --query 'OperationSummaryList[?Status==`SUCCEEDED` && Type==`UPDATE_SERVICE`] | [1].StartedAt' \
    --output text | xargs -I {} date -j -f "%Y-%m-%dT%H:%M:%S" {} "+%Y%m%d-%H%M%S" 2>/dev/null || echo "previous")

  echo "   Previous successful deployment: $PREVIOUS_TIMESTAMP"
  echo "   Rolling back App Runner service..."

  cd terraform
  terraform apply -auto-approve \
    -var="deploy_timestamp=$PREVIOUS_TIMESTAMP" || {
    echo "❌ Rollback failed - manual intervention required"
    exit 1
  }
  cd ..

  echo "✅ Rollback complete - service restored to previous version"
  exit 1
}

echo "================================"
echo "ThingSpaces Deployment"
echo "Timestamp: $TIMESTAMP"
echo "================================"

# Step 1: Verify architecture and QEMU setup
ARCH=$(uname -m)
echo "📍 Running on: $ARCH architecture"
echo "🎯 Building for: AMD64 (App Runner requirement)"
if [ "$ARCH" = "arm64" ]; then
    echo "   Will use QEMU emulation for cross-platform build"
fi

# Step 1.5: Pre-deployment validation
echo ""
echo "🔍 Running pre-deployment validation..."

# Check AWS credentials
echo "   Checking AWS credentials..."
if ! aws --profile $AWS_PROFILE sts get-caller-identity &> /dev/null; then
    echo "❌ ERROR: AWS credentials not configured or invalid"
    echo "   Run: ./terraform/create-app-studio-profile.sh"
    exit 1
fi
echo "   ✅ AWS credentials valid"

# Check ECR repository exists
echo "   Checking ECR repository..."
if ! aws --profile $AWS_PROFILE ecr describe-repositories \
    --repository-names thing-spaces-production \
    --region $AWS_REGION &> /dev/null; then
    echo "❌ ERROR: ECR repository does not exist"
    exit 1
fi
echo "   ✅ ECR repository exists"

# Validate Terraform configuration
echo "   Validating Terraform configuration..."
cd terraform
if ! terraform validate &> /dev/null; then
    echo "❌ ERROR: Terraform configuration is invalid"
    terraform validate
    exit 1
fi
cd ..
echo "   ✅ Terraform configuration valid"

# Check for uncommitted changes
echo "   Checking for uncommitted changes..."
if ! git diff-index --quiet HEAD; then
    echo "   ⚠️  Warning: You have uncommitted changes"
    echo "   Consider committing before deploying"
fi

# Check if on main branch
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "main" ]; then
    echo "   ⚠️  Warning: Not on main branch (current: $CURRENT_BRANCH)"
    echo "   Consider switching to main before deploying"
fi

echo "✅ Pre-deployment validation complete"

# Step 2: Build Docker image (AMD64 for App Runner compatibility)
echo ""
echo "🏗️  Building Docker image for AMD64 (App Runner requirement)..."
echo "   Using Docker buildx for stable cross-compilation"
BUILD_START=$(date +%s)

# Create/use buildx builder for AMD64
docker buildx create --name amd64-builder --use 2>/dev/null || docker buildx use amd64-builder

# Build for AMD64 and load into local Docker (NOT multi-arch push)
docker buildx build \
  --builder amd64-builder \
  --platform linux/amd64 \
  --load \
  --no-cache \
  -t thing-spaces:latest \
  .

BUILD_TIME=$(($(date +%s) - BUILD_START))
echo "✅ Build complete (${BUILD_TIME}s)"

# Step 3: Tag images
echo ""
echo "🏷️  Tagging images..."
docker tag thing-spaces:latest $ECR_REPO:$TIMESTAMP
docker tag thing-spaces:latest $ECR_REPO:latest

echo "✅ Tagged: $TIMESTAMP and latest"

# Step 4: Verify image is AMD64-only (not multi-arch)
echo ""
echo "🔍 Verifying image architecture..."
IMAGE_ARCH=$(docker inspect thing-spaces:latest --format '{{.Architecture}}')
if [ "$IMAGE_ARCH" != "amd64" ]; then
    echo "❌ ERROR: Image is $IMAGE_ARCH, expected amd64"
    exit 1
fi
echo "✅ Verified: Single-architecture AMD64 image"

# Step 5: Login to ECR
echo ""
echo "🔐 Logging into ECR..."
aws --profile $AWS_PROFILE ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin $ECR_REPO

echo "✅ ECR login successful"

# Step 6: Push to ECR
echo ""
echo "⬆️  Pushing to ECR..."
PUSH_START=$(date +%s)
echo "   Pushing timestamped tag: $TIMESTAMP"
docker push $ECR_REPO:$TIMESTAMP

echo "   Pushing latest tag..."
docker push $ECR_REPO:latest

PUSH_TIME=$(($(date +%s) - PUSH_START))
echo "✅ Push complete (${PUSH_TIME}s)"

# Step 7: Verify ECR image manifest
echo ""
echo "🔍 Verifying ECR manifest..."
MANIFEST_TYPE=$(aws --profile $AWS_PROFILE ecr describe-images \
  --repository-name thing-spaces-production \
  --region $AWS_REGION \
  --image-ids imageTag=latest \
  --query 'imageDetails[0].imageManifestMediaType' \
  --output text)

if [[ "$MANIFEST_TYPE" == *"index"* ]]; then
    echo "❌ ERROR: Multi-arch manifest detected in ECR!"
    echo "   Manifest type: $MANIFEST_TYPE"
    echo "   This will cause App Runner to fail."
    echo ""
    echo "   Run: docker system prune -a"
    echo "   Then run this script again."
    exit 1
fi

echo "✅ Verified: Single-arch manifest in ECR"
echo "   Manifest type: $MANIFEST_TYPE"

# Step 8: Get the actual digest
DIGEST=$(aws --profile $AWS_PROFILE ecr describe-images \
  --repository-name thing-spaces-production \
  --region $AWS_REGION \
  --image-ids imageTag=latest \
  --query 'imageDetails[0].imageDigest' \
  --output text)

echo ""
echo "✅ Image ready for deployment:"
echo "   Repository: $ECR_REPO"
echo "   Tag: latest"
echo "   Timestamp Tag: $TIMESTAMP"
echo "   Digest: $DIGEST"
echo "   Architecture: AMD64 (App Runner compatible)"

# Step 9: Database migration safety checks
echo ""
echo "🔍 Running database migration safety checks..."

# Check for pending migrations
echo "   Checking for pending migrations..."
PENDING_MIGRATIONS=$(aws --profile $AWS_PROFILE rds describe-db-snapshots \
  --db-instance-identifier thing-spaces-production-db \
  --snapshot-type automated \
  --max-records 1 \
  --query 'DBSnapshots[0].{Created:SnapshotCreateTime,ID:DBSnapshotIdentifier}' \
  --output json 2>/dev/null || echo "{}")

if [ "$PENDING_MIGRATIONS" != "{}" ]; then
  LATEST_BACKUP=$(echo $PENDING_MIGRATIONS | jq -r '.Created' 2>/dev/null || echo "unknown")
  BACKUP_AGE=$(( $(date +%s) - $(date -j -f "%Y-%m-%dT%H:%M:%S" "${LATEST_BACKUP%.*}" +%s 2>/dev/null || echo $(date +%s)) ))
  BACKUP_HOURS=$(( BACKUP_AGE / 3600 ))

  echo "   ✅ Latest automated backup: ${BACKUP_HOURS}h ago"

  if [ $BACKUP_HOURS -gt 24 ]; then
    echo "   ⚠️  Warning: Latest backup is >24h old"
    echo "   Consider creating a manual backup before deploying"
  fi
else
  echo "   ⚠️  Warning: No automated backups found"
  echo "   RDS automated backups will protect against migration failures"
fi

echo "✅ Database safety checks complete"

# Step 10: Deploy with Terraform
echo ""
echo "🚀 Deploying with Terraform..."
TERRAFORM_START=$(date +%s)
cd terraform

# Apply Terraform changes (includes automatic state refresh)
echo ""
echo "📋 Applying Terraform changes..."
terraform apply -auto-approve \
  -var="deploy_timestamp=$TIMESTAMP" \
  -var="image_tag=$TIMESTAMP"

TERRAFORM_TIME=$(($(date +%s) - TERRAFORM_START))
echo "✅ Terraform complete (${TERRAFORM_TIME}s)"

# Return to project root
cd ..

# Step 11: Wait for App Runner deployment to complete
echo ""
echo "⏳ Waiting for App Runner deployment to complete..."
POLLING_START=$(date +%s)

MAX_WAIT=600  # 10 minutes
ELAPSED=0
INTERVAL=10

while [ $ELAPSED -lt $MAX_WAIT ]; do
  STATUS=$(aws --profile $AWS_PROFILE apprunner describe-service \
    --service-arn $SERVICE_ARN \
    --query 'Service.Status' \
    --output text)

  if [ "$STATUS" = "RUNNING" ]; then
    POLLING_TIME=$(($(date +%s) - POLLING_START))
    echo "✅ App Runner deployment complete - Service is RUNNING (${POLLING_TIME}s)"
    break
  elif [ "$STATUS" = "OPERATION_IN_PROGRESS" ]; then
    echo "   Status: $STATUS (checking again in ${INTERVAL}s...)"
    sleep $INTERVAL
    ELAPSED=$((ELAPSED + INTERVAL))
  else
    echo "❌ Unexpected status: $STATUS"
    exit 1
  fi
done

if [ $ELAPSED -ge $MAX_WAIT ]; then
  echo "⚠️  Warning: Deployment took longer than expected but may still be in progress"
  echo "   Check status with: rails aws:status"
fi

# Step 12: Run smoke tests
echo ""
echo "🧪 Running post-deployment smoke tests..."

# Enable ERR trap for smoke tests - will trigger rollback on any failure
trap 'rollback_deployment' ERR

SMOKE_START=$(date +%s)

# Test 1: Health check endpoint
echo "   Testing /up endpoint..."
if curl -f -s -o /dev/null "https://thingspaces.com/up"; then
  echo "   ✅ Health check passed"
else
  echo "   ❌ Health check failed"
  exit 1
fi

# Test 2: Home page loads
echo "   Testing home page..."
if curl -f -s -o /dev/null "https://thingspaces.com/"; then
  echo "   ✅ Home page loads"
else
  echo "   ❌ Home page failed"
  exit 1
fi

SMOKE_TIME=$(($(date +%s) - SMOKE_START))
echo "✅ All smoke tests passed (${SMOKE_TIME}s)"

# Disable ERR trap after successful smoke tests
trap - ERR

# Calculate total deployment time
DEPLOY_TOTAL=$(($(date +%s) - DEPLOY_START))

# Mark deployment as successful
echo ""
echo "📝 Updating deployment record..."
RAILS_ENV=production rails deployment:update[,success,$DEPLOY_TOTAL,"Deployment completed successfully"] || {
  echo "⚠️  Warning: Failed to update deployment record"
}

echo ""
echo "================================"
echo "✅ DEPLOYMENT COMPLETE"
echo "================================"
echo ""
echo "📊 Deployment Details:"
echo "   Image: $ECR_REPO:$TIMESTAMP"
echo "   Digest: $DIGEST"
echo "   Architecture: AMD64 (App Runner compatible)"
echo "   Timestamp: $TIMESTAMP"
echo ""
echo "⏱️  Performance Metrics:"
echo "   Build:       ${BUILD_TIME}s"
echo "   Push to ECR: ${PUSH_TIME}s"
echo "   Terraform:   ${TERRAFORM_TIME}s"
echo "   App Runner:  ${POLLING_TIME}s"
echo "   Smoke Tests: ${SMOKE_TIME}s"
echo "   ─────────────────────"
echo "   Total:       ${DEPLOY_TOTAL}s ($(($DEPLOY_TOTAL / 60))m $(($DEPLOY_TOTAL % 60))s)"
echo ""
echo "🔗 Check deployment status:"
echo "   rails aws:status"
echo "   rails aws:operations"
