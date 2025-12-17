#!/usr/bin/env bash
set -euo pipefail

GROUP_ID="123456"                        # TODO: set your GitLab Group ID
API_URL="https://gitlab.com/api/v4"
TOKEN="${GITLAB_TOKEN:?ERROR: GITLAB_TOKEN is not set}"
OUTPUT_FILE="results.json"

echo "[]" > "$OUTPUT_FILE"

# Append result to JSON file
add_result() {
    local project="$1"
    local status="$2"
    local user_value="$3"
r
    jq ". += [{\"project\":\"$project\",\"status\":\"$status\",\"user\":\"$user_value\"}]" \
        "$OUTPUT_FILE" > tmp.json && mv tmp.json "$OUTPUT_FILE"
}

echo "🔍 Scanning GitLab group $GROUP_ID..."
echo "-----------------------------------------"

# Get list of repos
projects=$(curl -s --header "PRIVATE-TOKEN: $TOKEN" \
    "$API_URL/groups/$GROUP_ID/projects?per_page=200" | jq -c '.[]')

for project in $projects; do
    id=$(echo "$project" | jq -r '.id')
    name=$(echo "$project" | jq -r '.name_with_namespace')
    branch=$(echo "$project" | jq -r '.default_branch // "main"')

    echo "📦 Checking: $name (branch: $branch)"

    # Download Dockerfile (if exists)
    dockerfile=$(curl -s -f \
        --header "PRIVATE-TOKEN: $TOKEN" \
        "$API_URL/projects/$id/repository/files/Dockerfile/raw?ref=$branch" \
        || true)

    if [[ -z "$dockerfile" ]]; then
        echo "   ✘ No Dockerfile found"
        add_result "$name" "NO_DOCKERFILE" ""
        continue
    fi

    # USER detection (ignore commented lines)
    user_line=$(echo "$dockerfile" | grep -E '^[[:space:]]*USER[[:space:]]+' || true)

    if [[ -n "$user_line" ]]; then
        # Extract username after USER
        user_value=$(echo "$user_line" | awk '{print $2}')
        echo "   ✔ USER instruction found → $user_value"
        add_result "$name" "HAS_USER" "$user_value"
    else
        echo "   ❗ USER instruction missing"
        add_result "$name" "NO_USER" ""
    fi

done

echo
echo "✅ Scan complete! Results saved to $OUTPUT_FILE"
