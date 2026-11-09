#!/usr/bin/env bash
# resolve-thread.sh
# Resolves a review thread by its GraphQL node ID.
# Usage: resolve-thread.sh <THREAD_NODE_ID>
set -euo pipefail

THREAD_ID=${1:-}

if [ -z "$THREAD_ID" ]; then
  echo "Usage: $0 <THREAD_NODE_ID>" >&2
  exit 1
fi

gh api graphql -f query='
mutation($threadId: ID!) {
  resolveReviewThread(input: {threadId: $threadId}) {
    thread { isResolved }
  }
}' -F threadId="$THREAD_ID"
