#!/usr/bin/env bash
set -euo pipefail

# Clean Terraform/Terragrunt artifacts
# Usage: tfops clean [path]

TARGET_DIR="${1:-$(pwd)}"

echo "🧹 Cleaning up Terraform & Terragrunt artifacts..."
echo "   Target: $TARGET_DIR"
echo ""

# Find and remove .terraform directories
echo "Removing .terraform directories..."
find "$TARGET_DIR" -type d -name ".terraform" -prune -exec rm -rf {} + 2>/dev/null || true

# Find and remove .terragrunt-cache directories
echo "Removing .terragrunt-cache directories..."
find "$TARGET_DIR" -type d -name ".terragrunt-cache" -prune -exec rm -rf {} + 2>/dev/null || true

# Find and remove lock files
echo "Removing .terraform.lock.hcl files..."
find "$TARGET_DIR" -type f -name ".terraform.lock.hcl" -delete

# Find and remove state files (local only)
echo "Removing *.tfstate* files (local only)..."
find "$TARGET_DIR" -type f -name "*.tfstate*" -delete

# Find and remove lock info files
echo "Removing .terraform.tfstate.lock.info files..."
find "$TARGET_DIR" -type f -name ".terraform.tfstate.lock.info" -delete

echo ""
echo "✅ Cleanup complete"
