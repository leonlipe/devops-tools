# Commands

## Sudo ubuntu user
curl -fsSL https://raw.githubusercontent.com/leonlipe/devops-tools/main/ubuntu-sudo.sh | sudo bash

## Add ssh key
curl -fsSL https://raw.githubusercontent.com/leonlipe/devops-tools/main/ubuntu-ssh-key.sh | sudo bash -s -- "ssh-ed25519 AAAA... you@host"

## Setup zsh + oh-my-zsh + powerlevel10k + hostname
# Run as normal user (not root, no sudo). Hostname arg optional, default acuarela-db-prod.
curl -fsSL https://raw.githubusercontent.com/leonlipe/devops-tools/main/setup-zsh.sh | bash -s -- my-hostname

# Or hostname via env var, p10k style: lean (default) | classic | rainbow | pure
curl -fsSL https://raw.githubusercontent.com/leonlipe/devops-tools/main/setup-zsh.sh | HOSTNAME_NEW=my-hostname P10K_STYLE=classic bash
