#!/usr/bin/env bash
# fetch-threads.sh
# Fetches unresolved review threads for a PR via GitHub GraphQL.
# Usage: fetch-threads.sh <OWNER> <REPO> <PR_NUMBER>
# Outputs JSON array of threads.
set -euo pipefail

OWNER=${1:-}
REPO=${2:-}
PR_NUMBER=${3:-}

if [ -z "$OWNER" ] || [ -z "$REPO" ] || [ -z "$PR_NUMBER" ]; then
  echo "Usage: $0 <OWNER> <REPO> <PR_NUMBER>" >&2
  exit 1
fi

gh api graphql -f query='
query($owner: String!, $repo: String!, $number: Int!) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $number) {
      reviewThreads(first: 100) {
        nodes {
          id
          isResolved
          isOutdated
          path
          line
          originalLine
          comments(first: 50) {
            nodes {
              databaseId
              body
              author { login }
              createdAt
              path
              line
              originalLine
            }
          }
        }
      }
    }
  }
}' -F owner="$OWNER" -F repo="$REPO" -F number="$PR_NUMBER" \
  | jq '[.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved == false)]'
