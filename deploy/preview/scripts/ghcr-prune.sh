#!/usr/bin/env bash
# Deletes preview image versions from GHCR so private-package storage stays under the free quota.
#   ghcr-prune.sh pr <n>          every version tagged pr-<n>-* (the pull request closed)
#   ghcr-prune.sh older <days>    every version whose tags are all preview tags (pr-* or stg-*), older than <days>
# Never touches a version that also carries a production tag (a commit sha or images-*). Needs GH_TOKEN with
# packages: write and admin on the packages (docs/azure/setup-checklist.md).
set -euo pipefail
org="Skilient"; mode="$1"; arg="$2"
for pkg in web services preview-seed; do
  versions=$(gh api --paginate "/orgs/$org/packages/container/$pkg/versions" 2>/dev/null || echo '[]')
  if [ "$mode" = pr ]; then
    ids=$(jq -r --arg p "pr-$arg-" '.[] | select((.metadata.container.tags | length) > 0 and all(.metadata.container.tags[]; startswith($p))) | .id' <<<"$versions")
  else
    cutoff=$(date -u -d "-$arg days" +%Y-%m-%dT%H:%M:%SZ)
    ids=$(jq -r --arg c "$cutoff" '.[] | select(.updated_at < $c and (.metadata.container.tags | length) > 0 and all(.metadata.container.tags[]; test("^(pr-[0-9]+|stg)-"))) | .id' <<<"$versions")
  fi
  for id in $ids; do
    gh api -X DELETE "/orgs/$org/packages/container/$pkg/versions/$id" && echo "deleted $pkg version $id"
  done
done
