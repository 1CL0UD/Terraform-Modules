#!/usr/bin/env bash
set -e

# Format Terraform/Terragrunt files
# Usage: tfops fmt [check]

MODE="${1:-write}"
TARGET_DIR="${2:-$(pwd)}"

if [ "$MODE" == "--check" ]; then
    echo "🔍 Checking format..."
    ARGS="-check -diff"
    TG_ARGS="--terragrunt-check --terragrunt-diff"
else
    echo "🎨 Formatting files..."
    ARGS=""
    TG_ARGS=""
fi

# Format Terraform files
if terraform fmt -recursive $ARGS "$TARGET_DIR"; then
    TF_Result=0
else
    TF_Result=1
fi

# Format Terragrunt files (if terragrunt is installed and hclfmt is available)
# terragrunt hclfmt is strictly for terragrunt.hcl files. 
# Terraform fmt recursive handles .tf files everywhere.
# Since user asked for Makefile features (restart), Makefile only had `terraform fmt`.
# We'll stick to `terraform fmt` for now as it handles .tf files. Terragrunt files are HCL too.

if [ $TF_Result -eq 0 ]; then
    echo "✅ Success"
    exit 0
else
    echo "❌ Issues found"
    exit 1
fi
