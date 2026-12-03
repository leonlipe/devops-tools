#!/usr/bin/env bash
set -euo pipefail

USER_NAME="ubuntu"
SUDOERS_FILE="/etc/sudoers.d/90-${USER_NAME}"

# Must run as root
if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo $0)" >&2
  exit 1
fi

# Create the user if it doesn't exist
if id "$USER_NAME" &>/dev/null; then
  echo "User $USER_NAME already exists"
else
  useradd -m -s /bin/bash "$USER_NAME"
  echo "Created user $USER_NAME"
fi

# Add to the admin group (sudo on Debian/Ubuntu, wheel on RHEL/Fedora)
if getent group sudo >/dev/null; then
  usermod -aG sudo "$USER_NAME"
elif getent group wheel >/dev/null; then
  usermod -aG wheel "$USER_NAME"
fi

# Passwordless sudo for all commands
echo "${USER_NAME} ALL=(ALL) NOPASSWD:ALL" >"$SUDOERS_FILE"
chmod 0440 "$SUDOERS_FILE"

# Check the sudoers syntax and remove the file if it's invalid
if ! visudo -cf "$SUDOERS_FILE"; then
  rm -f "$SUDOERS_FILE"
  echo "Invalid sudoers file, removed it" >&2
  exit 1
fi

echo "Done: $USER_NAME has passwordless sudo"
