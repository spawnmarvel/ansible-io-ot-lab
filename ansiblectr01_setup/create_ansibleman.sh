#!/usr/bin/env bash
# Version: 1.0.0
# Create ansibleman user with passwordless sudo and optional SSH key.

set -euo pipefail

USER_NAME="ansibleman"
SUDOERS_FILE="/etc/sudoers.d/${USER_NAME}"
SSH_PUBKEY="${ANSIBLEMAN_SSH_PUBKEY:-}"
SSH_PUBKEY_FILE="${ANSIBLEMAN_SSH_PUBKEY_FILE:-}"

if [ "$(id -u)" -ne 0 ]; then
  echo "ERROR: Run this script as root or with sudo." >&2
  exit 1
fi

if id "${USER_NAME}" >/dev/null 2>&1; then
  echo "User ${USER_NAME} already exists."
else
  useradd --create-home --shell /bin/bash "${USER_NAME}"
  passwd --lock "${USER_NAME}" >/dev/null
  echo "Created user ${USER_NAME} with locked password."
fi

if [ ! -f "${SUDOERS_FILE}" ]; then
  echo "${USER_NAME} ALL=(ALL) NOPASSWD:ALL" > "${SUDOERS_FILE}"
  chmod 0440 "${SUDOERS_FILE}"
  visudo -cf "${SUDOERS_FILE}" >/dev/null
  echo "Configured passwordless sudo in ${SUDOERS_FILE}."
else
  visudo -cf "${SUDOERS_FILE}" >/dev/null
  echo "Sudoers file ${SUDOERS_FILE} already valid."
fi

SSH_DIR="/home/${USER_NAME}/.ssh"
AUTH_KEYS="${SSH_DIR}/authorized_keys"

if [ -n "${SSH_PUBKEY_FILE}" ] && [ -f "${SSH_PUBKEY_FILE}" ]; then
  SSH_PUBKEY="$(cat "${SSH_PUBKEY_FILE}")"
fi

if [ -n "${SSH_PUBKEY}" ]; then
  mkdir -p "${SSH_DIR}"
  touch "${AUTH_KEYS}"
  if ! grep -qxF "${SSH_PUBKEY}" "${AUTH_KEYS}"; then
    echo "${SSH_PUBKEY}" >> "${AUTH_KEYS}"
    echo "Added SSH public key for ${USER_NAME}."
  else
    echo "SSH public key already present for ${USER_NAME}."
  fi
  chown -R "${USER_NAME}:${USER_NAME}" "${SSH_DIR}"
  chmod 0700 "${SSH_DIR}"
  chmod 0600 "${AUTH_KEYS}"
else
  echo "No SSH public key supplied; skipping authorized_keys."
fi

echo "Done for ${USER_NAME}."