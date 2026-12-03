#!/usr/bin/env bash
# Install zsh + oh-my-zsh + powerlevel10k (preconfigured) and set hostname.
# Run as the target (non-root) user with sudo rights.
#
# Usage:
#   ./setup-zsh.sh                       # uses default HOSTNAME_NEW
#   ./setup-zsh.sh my-host               # hostname as arg
#   HOSTNAME_NEW=my-host ./setup-zsh.sh  # hostname as env var
#   P10K_STYLE=classic ./setup-zsh.sh    # lean (default) | classic | rainbow | pure

set -euo pipefail

HOSTNAME_NEW="${1:-${HOSTNAME_NEW:-acuarela-db-prod}}"
P10K_STYLE="${P10K_STYLE:-lean}"

if [ "$(id -u)" -eq 0 ]; then
  echo "Run as normal user (with sudo), not root." >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive

echo ">> Installing packages"
sudo apt-get update -y
sudo apt-get install -y zsh git curl

echo ">> Setting hostname: ${HOSTNAME_NEW}"
OLD_HOSTNAME="$(hostname)"
sudo hostnamectl set-hostname "${HOSTNAME_NEW}"
if grep -q "127.0.1.1" /etc/hosts; then
  sudo sed -i "s/^127\.0\.1\.1.*/127.0.1.1 ${HOSTNAME_NEW}/" /etc/hosts
elif [ "${OLD_HOSTNAME}" != "${HOSTNAME_NEW}" ]; then
  echo "127.0.1.1 ${HOSTNAME_NEW}" | sudo tee -a /etc/hosts >/dev/null
fi

echo ">> Installing oh-my-zsh"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=no \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

echo ">> Installing powerlevel10k"
if [ ! -d "$HOME/powerlevel10k" ]; then
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$HOME/powerlevel10k"
fi

echo ">> Writing default p10k config (${P10K_STYLE})"
P10K_SRC="$HOME/powerlevel10k/config/p10k-${P10K_STYLE}.zsh"
if [ ! -f "${P10K_SRC}" ]; then
  echo "Unknown P10K_STYLE '${P10K_STYLE}'. Available:" >&2
  ls "$HOME/powerlevel10k/config" >&2
  exit 1
fi
cp "${P10K_SRC}" "$HOME/.p10k.zsh"

echo ">> Updating ~/.zshrc"
ZSHRC="$HOME/.zshrc"
touch "${ZSHRC}"
if ! grep -q "powerlevel10k.zsh-theme" "${ZSHRC}"; then
  cat >>"${ZSHRC}" <<'EOF'

# Powerlevel10k
POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
source ~/powerlevel10k/powerlevel10k.zsh-theme
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
EOF
fi

echo ">> Setting zsh as default shell"
sudo chsh -s "$(command -v zsh)" "$USER"

echo "Done. Hostname: ${HOSTNAME_NEW}. Re-login to use zsh."
