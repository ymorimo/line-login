#!/bin/bash

# Generate random string for state and nonce
generate_random_string() {
    local length=$1
    cat /dev/urandom | LC_ALL=C tr -dc 'a-zA-Z0-9' | fold -w ${length} | head -n 1
}

# URL encode function
urlencode() {
    local string="${1}"
    local strlen=${#string}
    local encoded=""
    local pos c o

    for (( pos=0 ; pos<strlen ; pos++ )); do
        c=${string:$pos:1}
        case "$c" in
            [-_.~a-zA-Z0-9] ) o="${c}" ;;
            * ) printf -v o '%%%02x' "'$c"
        esac
        encoded+="${o}"
    done
    echo "${encoded}"
}

# Check arguments
if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <client_id> <client_secret> <callback_url>" >&2
    exit 1
fi

CLIENT_ID="$1"
CLIENT_SECRET="$2"
CALLBACK_URL="$3"

# Generate state and nonce
STATE=$(generate_random_string 16)
NONCE=$(generate_random_string 16)

# URL encode the redirect URI
REDIRECT_URI_ENC=$(urlencode "$CALLBACK_URL")

# Print authorization URL
echo "https://access.line.me/oauth2/v2.1/authorize?response_type=code&client_id=${CLIENT_ID}&redirect_uri=${REDIRECT_URI_ENC}&state=${STATE}&scope=profile%20openid&nonce=${NONCE}" >&2

# Get authorization code from user
echo -n "Enter the code: " >&2
read CODE

# Exchange code for access token
RESPONSE=$(curl -s -X POST "https://api.line.me/oauth2/v2.1/token" \
    -d "grant_type=authorization_code" \
    -d "code=${CODE}" \
    -d "redirect_uri=${CALLBACK_URL}" \
    -d "client_id=${CLIENT_ID}" \
    -d "client_secret=${CLIENT_SECRET}")

# Check if curl command succeeded
if [ $? -ne 0 ]; then
    echo "Error: Failed to get access token" >&2
    exit 1
fi

# Output the response
echo "$RESPONSE"