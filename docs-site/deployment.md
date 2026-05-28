# ThingSpaces Deployment Guide

## The Problem We Solved

The deployment was failing because:
1. **Multi-architecture manifests** in ECR were confusing App Runner
2. The `:latest` tag pointed to an **AMD64 image** instead of ARM64
3. App Runner tried to run AMD64 images, which either failed or ran slowly with emulation
4. Terraform had **hardcoded SHA256 digests** that got out of sync

## The Solution

Build **ARM64-only images** (no multi-arch manifests) and use the `:latest` tag with a timestamp trigger for controlled deployments.

---

## Quick Start

### First Time Setup (One-time only)

1. **Clean up existing multi-arch manifests:**
   \`\`\`bash
   ./fix-ecr-manifests.sh
   \`\`\`

2. **Clean local Docker cache:**
   \`\`\`bash
   docker system prune -a
   \`\`\`
   Type \`y\` to confirm.

### Every Deployment

**Just run this one command:**
\`\`\`bash
./deploy.sh
\`\`\`

That's it! The script will:
- Build ARM64-only Docker image
- Verify it's single-architecture
- Push to ECR with timestamp tag
- Verify ECR manifest is clean
- Deploy via Terraform
- Display deployment status

---

## Architecture Details

### Why ARM64-Only?

- ✅ Your Mac is ARM64 → native builds (fastest)
- ✅ AWS App Runner supports ARM64 natively
- ✅ ARM64 images are 20-30% smaller
- ✅ Better performance, lower costs
- ✅ No emulation overhead

### Why Not Multi-Arch?

Multi-arch manifests (created by \`docker buildx\`) create a "manifest index" that lists multiple architectures. When you push with a tag like \`:latest\`, ECR stores this index.

**The Problem:** App Runner sometimes gets confused by manifest indexes and pulls the wrong architecture (AMD64 instead of ARM64), causing timeouts or slow performance.

**The Solution:** Build single-architecture ARM64 images using regular \`docker build\`, which creates a simple manifest without the complexity of multi-arch indexes.

---

## Troubleshooting

### Deployment Still Timing Out?

**Check if ECR has multi-arch manifests:**
\`\`\`bash
aws --profile app-studio ecr describe-images \\
  --repository-name thing-spaces-production \\
  --region us-east-1 \\
  --image-ids imageTag=latest \\
  --query 'imageDetails[0].imageManifestMediaType' \\
  --output text
\`\`\`

**Should see:**
- ✅ \`application/vnd.docker.distribution.manifest.v2+json\` (single-arch)

**Should NOT see:**
- ❌ \`application/vnd.oci.image.index.v1+json\` (multi-arch)

**If you see multi-arch:**
\`\`\`bash
./fix-ecr-manifests.sh  # Clean ECR
docker system prune -a  # Clean local cache
./deploy.sh             # Redeploy
\`\`\`

---

## Key Learnings

1. **Docker Buildx creates multi-arch manifests by default** - Even if you only build one architecture, buildx still creates a manifest index. Use regular \`docker build\` instead.

2. **App Runner is picky about manifests** - It works best with simple single-architecture manifests, not complex multi-arch indexes.

3. **\`:latest\` tag is fine when clean** - The tag itself isn't the problem; it's the multi-arch manifest stored under that tag.

4. **ARM64 is the right choice** - Building natively on ARM64 for ARM64 deployment is faster and simpler than cross-compilation or multi-arch builds.
