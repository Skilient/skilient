#!/usr/bin/env bash
# Cloudflare records for one preview hostname (docs/azure/preview-envs.md).
#   dns.sh upsert <hostname> <container app fqdn> <custom domain verification id>
#   dns.sh delete <hostname>
# Needs CF_API_TOKEN (DNS edit on the zone only; read from the preview Key Vault) and CF_ZONE_ID.
# The CNAME is proxied (Cloudflare Access and the origin certificate sit in front); the asuid TXT record lets
# Container Apps confirm the hostname is ours before it binds it.
set -euo pipefail
: "${CF_API_TOKEN:?}" "${CF_ZONE_ID:?}"
action="$1"; host="$2"
api="https://api.cloudflare.com/client/v4/zones/$CF_ZONE_ID/dns_records"
auth=(-H "Authorization: Bearer $CF_API_TOKEN" -H "Content-Type: application/json")

if ! [[ "$host" =~ ^(pr-[0-9]+|staging)(-rt)?\.skilient\.com$ ]]; then
  echo "::error::refusing to touch $host: not a preview hostname"; exit 1
fi

record_id() { # type name
  curl -fsS "${auth[@]}" "$api?type=$1&name=$2" | jq -r '.result[0].id // empty'
}

put() { # type name content proxied
  local id body
  id=$(record_id "$1" "$2")
  body=$(jq -nc --arg t "$1" --arg n "$2" --arg c "$3" --argjson p "$4" '{type:$t,name:$n,content:$c,proxied:$p,ttl:1}')
  if [ -n "$id" ]; then curl -fsS -X PUT "${auth[@]}" "$api/$id" --data "$body" >/dev/null
  else curl -fsS -X POST "${auth[@]}" "$api" --data "$body" >/dev/null; fi
  echo "dns $1 $2 set"
}

drop() { # type name
  local id
  id=$(record_id "$1" "$2")
  if [ -n "$id" ]; then curl -fsS -X DELETE "${auth[@]}" "$api/$id" >/dev/null && echo "dns $1 $2 deleted"; fi
}

case "$action" in
  upsert) put CNAME "$host" "$3" true; put TXT "asuid.$host" "$4" false ;;
  delete) drop CNAME "$host"; drop TXT "asuid.$host" ;;
  *) echo "usage: dns.sh upsert|delete <hostname> ..."; exit 2 ;;
esac
