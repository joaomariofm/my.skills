#!/usr/bin/env bash
# reply-to-thread.sh
# Replies to a PR review thread by posting a reply on the thread's first comment.
# Usage: reply-to-thread.sh <OWNER> <REPO> <PR_NUMBER> <FIRST_COMMENT_DATABASE_ID> "<BODY>"
set -euo pipefail

OWNER=${1:-}
REPO=${2:-}
PR_NUMBER=${3:-}
FIRST_COMMENT_ID=${4:-}
BODY=${5:-}

if [ -z "$OWNER" ] || [ -z "$REPO" ] || [ -z "$PR_NUMBER" ] || [ -z "$FIRST_COMMENT_ID" ] || [ -z "$BODY" ]; then
  echo "Usage: $0 <OWNER> <REPO> <PR_NUMBER> <FIRST_COMMENT_DATABASE_ID> \"<BODY>\"" >&2
  exit 1
fi

# Sanitize body: remove control characters except newline
SAFE_BODY=$(echo "$BODY" | tr -d '\000-\010\013\014\016-\037')

gh api -X POST \
  "/repos/${OWNER}/${REPO}/pulls/${PR_NUMBER}/comments/${FIRST_COMMENT_ID}/replies" \
  -f body="$SAFE_BODY"
