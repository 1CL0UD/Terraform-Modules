#!/usr/bin/env bash
set -e

# Initialize Terraform/Terragrunt modules
# Usage: tfops init [path]

TARGET_DIR="${1:-$(pwd)}"
START_DIR="$(pwd)"

echo "🚀 Initializing modules in: $TARGET_DIR"
echo ""

# Find all directories containing main.tf or terragrunt.hcl
# Sort by depth to init parents first (though parallel usually fine for init)
# Exclude .terraform directories and hidden files
MODULES=$(find "$TARGET_DIR" -type f \( -name "main.tf" -o -name "terragrunt.hcl" \) -not -path "*/.terraform/*" -not -path "*/.terragrunt-cache/*" | xargs dirname | sort -u)

if [ -z "$MODULES" ]; then
    echo "❌ No modules found"
    exit 0
fi

FAILED_MODULES=()

for module in $MODULES; do
    module_name=${module#$TARGET_DIR/}
    if [ "$module_name" = "$TARGET_DIR" ]; then module_name="."; fi

    # Skip archived modules (custom logic from original Makefile)
    if [[ "$module_name" == *"eks-old"* || "$module_name" == *"-old"* ]]; then
        echo "⏭️  Skipping $module_name (archived)"
        continue
    fi

    echo "📦 Initializing $module_name..."
    cd "$module"

    if [ -f "terragrunt.hcl" ]; then
        CMD="terragrunt"
        # Terragrunt handles init automatically during plan/apply usually, but explicit init is good
        # Use non-interactive mode
        if terragrunt init -upgrade --terragrunt-non-interactive >/dev/null 2>&1; then
            echo "   ✅ Success (Terragrunt)"
        else
            echo "   ❌ Failed (Terragrunt)"
            FAILED_MODULES+=("$module")
        fi
    else
        CMD="terraform"
        if terraform init -upgrade >/dev/null 2>&1; then
            echo "   ✅ Success (Terraform)"
        else
            echo "   ❌ Failed (Terraform)"
            FAILED_MODULES+=("$module")
        fi
    fi

    cd "$START_DIR"
done

echo ""
if [ ${#FAILED_MODULES[@]} -eq 0 ]; then
    echo "✅ All modules initialized successfully"
else
    echo "❌ Failed modules:"
    for m in "${FAILED_MODULES[@]}"; do
        echo "   - $m"
    done
    exit 1
fi
