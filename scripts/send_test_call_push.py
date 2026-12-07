#!/usr/bin/env python3
"""Sends a test call push to an Android device, in place of the backend.

Usage:
  python3 scripts/send_test_call_push.py <service-account.json> <fcm-token> [callId] [--cancel]

Keep the service account file outside the project. Pass the id of a real
pending call to test accepting it; without one the phone only rings.
"""
import base64
import datetime
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid


def b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=")


def post(url, body, headers):
    request = urllib.request.Request(url, data=body, headers=headers)
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        sys.exit(f"{error.code}: {error.read().decode()}")


def access_token(account):
    now = int(time.time())
    claims = {
        "iss": account["client_email"],
        "scope": "https://www.googleapis.com/auth/firebase.messaging",
        "aud": account["token_uri"],
        "iat": now,
        "exp": now + 600,
    }
    unsigned = b64(b'{"alg":"RS256","typ":"JWT"}') + b"." + b64(json.dumps(claims).encode())
    # openssl signs, so no Python packages are needed. The key file is
    # readable only by this user and removed right after.
    with tempfile.NamedTemporaryFile("w", delete=False) as key:
        key.write(account["private_key"])
    try:
        signature = subprocess.run(
            ["openssl", "dgst", "-sha256", "-sign", key.name],
            input=unsigned, capture_output=True, check=True,
        ).stdout
    finally:
        os.unlink(key.name)
    form = urllib.parse.urlencode({
        "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
        "assertion": (unsigned + b"." + b64(signature)).decode(),
    }).encode()
    return post(account["token_uri"], form, {})["access_token"]


def main():
    cancel = "--cancel" in sys.argv
    args = [a for a in sys.argv[1:] if a != "--cancel"]
    if len(args) < 2:
        sys.exit(__doc__)
    with open(args[0]) as file:
        account = json.load(file)
    call_id = args[2] if len(args) > 2 else str(uuid.uuid4())
    data = {"type": "CallCancelled" if cancel else "IncomingCall", "callId": call_id}
    if not cancel:
        expires = datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(seconds=60)
        data.update(patientName="مريض تجريبي", callType="Video",
                    expiresAt=expires.strftime("%Y-%m-%dT%H:%M:%SZ"))
    message = {"message": {
        "token": args[1],
        "android": {"priority": "HIGH", "ttl": "60s"},
        "data": data,
    }}
    result = post(
        f"https://fcm.googleapis.com/v1/projects/{account['project_id']}/messages:send",
        json.dumps(message).encode(),
        {"Authorization": f"Bearer {access_token(account)}", "Content-Type": "application/json"},
    )
    print("Sent:", result.get("name"), "callId:", call_id)


if __name__ == "__main__":
    main()
