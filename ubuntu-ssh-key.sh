#!/usr/bin/env bash
# Add an SSH public key to the ubuntu user's authorized_keys.
#
# Usage:
#   sudo bash ubuntu-ssh-key.sh "ssh-ed25519 AAAA... you@host"
#   curl -fsSL https://raw.githubusercontent.com/leonlipe/devops-tools/main/ubuntu-ssh-key.sh \
#     | sudo bash -s -- "ssh-ed25519 AAAA... you@host"
#
# Optional: TARGET_USER=otheruser to use a user other than ubuntu.
set -euo pipefail

TARGET_USER="${TARGET_USER:-ubuntu}"
PUBKEY="$*"

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo)" >&2
  exit 1
fi

if [[ -z "$PUBKEY" ]]; then
  echo "Usage: $0 \"ssh-ed25519 AAAA... you@host\"" >&2
  exit 1
fi

if ! id "$TARGET_USER" &>/dev/null; then
  echo "User $TARGET_USER does not exist" >&2
  exit 1
fi

# Basic format check
if ! [[ "$PUBKEY" =~ ^(ssh-(ed25519|rsa|dss)|ecdsa-sha2-nistp(256|384|521)|sk-(ssh-ed25519|ecdsa-sha2-nistp256)@openssh\.com)\ [A-Za-z0-9+/=]+ ]]; then
  echo "That doesn't look like a valid SSH public key" >&2
  exit 1
fi

# Stronger check if ssh-keygen is available
if command -v ssh-keygen &>/dev/null; then
  if ! ssh-keygen -l -f <(echo "$PUBKEY") &>/dev/null; then
    echo "ssh-keygen rejected the key" >&2
    exit 1
  fi
fi

HOME_DIR="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
SSH_DIR="$HOME_DIR/.ssh"
AUTH_KEYS="$SSH_DIR/authorized_keys"

mkdir -p "$SSH_DIR"
touch "$AUTH_KEYS"

# Don't add the same key twice
if grep -qxF "$PUBKEY" "$AUTH_KEYS"; then
  echo "Key already present in $AUTH_KEYS"
else
  echo "$PUBKEY" >> "$AUTH_KEYS"
  echo "Key added to $AUTH_KEYS"
fi

chown -R "$TARGET_USER:$TARGET_USER" "$SSH_DIR"
chmod 700 "$SSH_DIR"
chmod 600 "$AUTH_KEYS"