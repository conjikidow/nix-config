#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Riki Nakamura
#
# SPDX-License-Identifier: MIT OR Apache-2.0

set -euo pipefail

apt_keyrings_dir='/etc/apt/keyrings'
apt_sources_dir='/etc/apt/sources.list.d'
slack_keyring_path="${apt_keyrings_dir}/slack.asc"
vscode_keyring_path='/usr/share/keyrings/microsoft.gpg'
download_dir=''

require_command() {
  local command_name="$1"

  if ! command -v "${command_name}" > /dev/null 2>&1; then
    echo "Required command not found: ${command_name}." >&2
    exit 1
  fi
}

download() {
  local url="$1"
  local output_path="$2"

  if command -v curl > /dev/null 2>&1; then
    curl --fail --location --proto '=https' --tlsv1.2 --show-error --silent --output "${output_path}" "${url}"
  elif command -v wget > /dev/null 2>&1; then
    wget --no-verbose --output-document="${output_path}" "${url}"
  else
    echo 'Required command not found: curl or wget.' >&2
    exit 1
  fi
}

is_ubuntu() {
  (
    unset ID

    if [[ -r /etc/os-release ]]; then
      # shellcheck source=/dev/null
      . /etc/os-release
    fi

    [[ ${ID-} == 'ubuntu' ]]
  )
}

is_installed() {
  local package_name="$1"
  local status=''

  status="$(dpkg-query --show --showformat="\${db:Status-Status}" "${package_name}" 2> /dev/null)" || return 1
  [[ ${status} == 'installed' ]]
}

check_host() {
  local architecture=''

  if [[ ${EUID} -eq 0 ]]; then
    echo 'Run this script as your normal user; it calls sudo where needed.' >&2
    exit 1
  fi

  if ! is_ubuntu; then
    echo 'This script supports only Ubuntu.' >&2
    exit 1
  fi

  require_command sudo
  require_command apt-get
  require_command gpg
  require_command dpkg
  require_command dpkg-query

  architecture="$(dpkg --print-architecture)"
  if [[ ${architecture} != 'amd64' ]]; then
    echo "This script supports only amd64, not ${architecture}." >&2
    exit 1
  fi
}

enable_apt_source() {
  local sources_path="$1"

  if [[ -f ${sources_path} ]] && grep -Eq '^Enabled:[[:space:]]*no[[:space:]]*$' "${sources_path}"; then
    sudo sed -i -E '/^Enabled:[[:space:]]*no[[:space:]]*$/d' "${sources_path}"
  fi
}

install_apt_key() {
  local key_url="$1"
  local keyring_path="$2"
  local key_path="${download_dir}/${keyring_path##*/}"

  download "${key_url}" "${key_path}"

  if [[ ${keyring_path} == *.gpg ]] && grep -q -- '-----BEGIN PGP PUBLIC KEY BLOCK-----' "${key_path}"; then
    gpg --dearmor < "${key_path}" > "${key_path}.binary"
    mv -- "${key_path}.binary" "${key_path}"
  fi

  sudo install -m 0755 -d "${keyring_path%/*}"
  sudo install -m 0644 "${key_path}" "${keyring_path}"
}

write_apt_source() {
  local name="$1"
  local keyring_path="$2"
  local uris="$3"
  local suites="$4"

  sudo tee "${apt_sources_dir}/${name}.sources" > /dev/null << EOF
Types: deb
URIs: ${uris}
Suites: ${suites}
Components: main
Architectures: amd64
Signed-By: ${keyring_path}
EOF
  sudo rm -f -- "${apt_sources_dir}/${name}.list"
}

configure_slack_repository() {
  printf '%s\n' 'repo_add_once="false"' 'repo_reenable_on_distupgrade="false"' \
    | sudo tee /etc/default/slack > /dev/null

  install_apt_key https://packagecloud.io/slacktechnologies/slack/gpgkey "${slack_keyring_path}"
  write_apt_source slack "${slack_keyring_path}" https://packagecloud.io/slacktechnologies/slack/debian/ jessie
}

configure_vscode_repository() {
  install_apt_key https://packages.microsoft.com/keys/microsoft.asc "${vscode_keyring_path}"
  write_apt_source vscode "${vscode_keyring_path}" https://packages.microsoft.com/repos/code stable
}

install_google_chrome() {
  local deb_path="${download_dir}/google-chrome-stable.deb"

  if is_installed google-chrome-stable; then
    return
  fi

  download https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb "${deb_path}"
  sudo apt-get --yes install "${deb_path}"
}

install_system_packages() {
  check_host

  download_dir="$(mktemp -d)"
  trap 'rm -rf -- "${download_dir}"' EXIT
  chmod 0755 "${download_dir}"

  configure_slack_repository
  configure_vscode_repository
  enable_apt_source "${apt_sources_dir}/google-chrome.sources"

  sudo apt-get update
  sudo apt-get --yes install ubuntu-restricted-addons slack-desktop code

  install_google_chrome
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  install_system_packages
fi
