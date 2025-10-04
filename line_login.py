#!/usr/bin/env python

import pprint
import random
import string
import sys
import urllib.parse

import requests


def generate_random_string(length):
    letters_and_digits = string.ascii_letters + string.digits
    return "".join(random.choice(letters_and_digits) for i in range(length))


def print_authorize_url(client_id, redirect_uri):
    redirect_uri_enc = urllib.parse.quote(redirect_uri, safe="")
    state = generate_random_string(16)
    nonce = generate_random_string(16)

    print(
        "https://access.line.me/oauth2/v2.1/authorize?response_type=code&"
        f"client_id={client_id}&"
        f"redirect_uri={redirect_uri_enc}&"
        f"state={state}&scope=profile%20openid&nonce={nonce}",
        file=sys.stderr
    )


def get_access_token(code, client_id, client_secret, redirect_uri):
    # Get the access token
    response = requests.post(
        "https://api.line.me/oauth2/v2.1/token",
        data={
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": redirect_uri,
            "client_id": client_id,
            "client_secret": client_secret,
        },
    )

    response.raise_for_status()
    return response


if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("Usage: line_login.py <client_id> <client_secret> <callback_url>", file=sys.stderr)
        sys.exit(1)
    client_id, client_secret, callback_url = sys.argv[1:]

    print_authorize_url(client_id, callback_url)
    # Wait the user to login and get the code
    print("Enter the code: ", end="", file=sys.stderr)
    code = input()
    response = get_access_token(code, client_id, client_secret, callback_url)
    print(response.text)
