#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ ! -f "$SCRIPT_DIR/.env" ]; then
    echo "[-] .env file not found. Copy .env.example to .env and configure it."
    exit 1
fi

source "$SCRIPT_DIR/.env"

for var in API_USER API_TOKEN DOMAIN SUBDOMAIN CPANEL_URL; do
    if [ -z "${!var}" ]; then
        echo "[-] Variable $var not set in .env"
        exit 1
    fi
done

echo "[+] Getting current public IP..."

CURRENT_IP=$(curl -s --max-time 30 https://api.ipify.org)

if [ -z "$CURRENT_IP" ]; then
    echo "[-] Failed to get public IP"
    exit 1
fi

echo "[+] Current machine IP: $CURRENT_IP"

echo "[+] Looking up DNS record..."

DNS_DATA=$(curl -s --max-time 30 \
-H "Authorization: cpanel ${API_USER}:${API_TOKEN}" \
"${CPANEL_URL}/json-api/cpanel?cpanel_jsonapi_user=${API_USER}&cpanel_jsonapi_apiversion=2&cpanel_jsonapi_module=ZoneEdit&cpanel_jsonapi_func=fetchzone_records&domain=${DOMAIN}")

RECORD=$(echo "$DNS_DATA" | jq -r \
".cpanelresult.data[] | select(.name == \"${SUBDOMAIN}.${DOMAIN}.\" and .type == \"A\")")

if [ -z "$RECORD" ]; then
    echo "[-] DNS record not found"
    exit 1
fi

LINE=$(echo "$RECORD" | jq -r '.line')
DNS_IP=$(echo "$RECORD" | jq -r '.address')

echo "[+] Current DNS IP: $DNS_IP"

if [ "$CURRENT_IP" = "$DNS_IP" ]; then
    echo "[+] IP unchanged. Nothing to update."
    exit 0
fi

echo "[+] Updating DNS..."

UPDATE_RESPONSE=$(curl -s --max-time 30 -X POST \
-H "Authorization: cpanel ${API_USER}:${API_TOKEN}" \
-d "domain=${DOMAIN}" \
-d "line=${LINE}" \
-d "name=${SUBDOMAIN}" \
-d "ttl=14400" \
-d "type=A" \
-d "address=${CURRENT_IP}" \
"${CPANEL_URL}/json-api/cpanel?cpanel_jsonapi_user=${API_USER}&cpanel_jsonapi_apiversion=2&cpanel_jsonapi_module=ZoneEdit&cpanel_jsonapi_func=edit_zone_record")

STATUS=$(echo "$UPDATE_RESPONSE" | jq -r '.cpanelresult.data[0].result.status')

if [[ "$STATUS" == "1" ]]; then
    echo "[+] DNS updated successfully to ${CURRENT_IP}"
else
    echo "[-] Failed to update DNS"
    echo "$UPDATE_RESPONSE"
    exit 1
fi
