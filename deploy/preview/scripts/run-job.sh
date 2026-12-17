#!/usr/bin/env bash
# Starts a preview Container Apps job and waits for it (docs/azure/preview-envs.md).
#   run-job.sh <resource group> <job name> [timeout seconds]
# Exits 0 when the execution succeeds; prints the job's last log lines and exits 1 when it fails or times out.
set -euo pipefail
rg="$1"; job="$2"; timeout="${3:-900}"

execution=$(az containerapp job start -g "$rg" -n "$job" --query name -o tsv)
echo "started $job ($execution)"
deadline=$(( $(date +%s) + timeout ))
while :; do
  status=$(az containerapp job execution show -g "$rg" -n "$job" --job-execution-name "$execution" --query properties.status -o tsv)
  case "$status" in
    Succeeded) echo "$job succeeded"; exit 0 ;;
    Failed|Stopped|Degraded)
      echo "::error::$job ended $status"
      az containerapp job logs show -g "$rg" -n "$job" --execution "$execution" --container "${job##*-}" --tail 40 2>/dev/null || true
      exit 1 ;;
  esac
  if [ "$(date +%s)" -gt "$deadline" ]; then echo "::error::$job still $status after ${timeout}s"; exit 1; fi
  sleep 10
done
