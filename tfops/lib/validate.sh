#!/usr/bin/env bash
set -e

# Validate Terraform/Terragrunt modules
# Usage: tfops validate [path]

TARGET_DIR="${1:-$(pwd)}"
START_DIR="$(pwd)"

echo "🔍 Validating modules in: $TARGET_DIR"
echo ""

MODULES=$(find "$TARGET_DIR" -type f \( -name "main.tf" -o -name "terragrunt.hcl" \) -not -path "*/.terraform/*" -not -path "*/.terragrunt-cache/*" | xargs dirname | sort -u)

if [ -z "$MODULES" ]; then
    echo "❌ No modules found"
    exit 0
fi

FAILED_MODULES=()

for module in $MODULES; do
    module_name=${module#$TARGET_DIR/}
    
    # Skip archived
    if [[ "$module_name" == *"eks-old"* || "$module_name" == *"-old"* ]]; then
        continue
    fi

    echo "📦 Validating $module_name..."
    cd "$module"

    if [ -f "terragrunt.hcl" ]; then
        # For Terragrunt, we run validate
        if terragrunt validate --terragrunt-non-interactive >/dev/null 2>&1; then
            echo "   ✅ Passed"
        else
            echo "   ❌ Failed"
            terragrunt validate --terragrunt-non-interactive
            FAILED_MODULES+=("$module")
        fi
    else
        # For Terraform, we need to init backend=false first if not initialized
        if [ ! -d ".terraform" ]; then
             if ! terraform init -backend=false -upgrade >/dev/null 2>&1; then
                 echo "   ⚠️  Init failed (skipping validation)"
                 FAILED_MODULES+=("$module")
                 cd "$START_DIR"
                 continue
             fi
        fi

        if terraform validate >/dev/null 2>&1; then
            echo "   ✅ Passed"
        else
            echo "   ❌ Failed"
            terraform validate
            FAILED_MODULES+=("$module")
        fi
    fi

    cd "$START_DIR"
done

echo ""
if [ ${#FAILED_MODULES[@]} -eq 0 ]; then
    echo "✅ All modules validated successfully"
else
    echo "❌ Validation failed for:"
    for m in "${FAILED_MODULES[@]}"; do
        echo "   - $m"
    done
    exit 1
fi
