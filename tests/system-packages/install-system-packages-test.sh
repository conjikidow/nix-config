#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Riki Nakamura
#
# SPDX-License-Identifier: MIT OR Apache-2.0

set -euo pipefail

repository_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
script_path="${repository_dir}/scripts/install-system-packages.sh"

# shellcheck source=SCRIPTDIR/../../scripts/install-system-packages.sh
source "${script_path}"

run_test() {
  printf -- '-- %s\n' "$1"
  "$@"
}

test_first_run() {
  "${script_path}"
}

test_second_run() {
  "${script_path}"
}

test_packages_installed() {
  local package_name=''

  for package_name in "${system_packages[@]}" google-chrome-stable; do
    if ! is_installed "${package_name}"; then
      echo "Package not installed: ${package_name}." >&2
      return 1
    fi
  done
}

test_ssh_password_authentication_disabled() {
  local sshd_settings=''
  local setting=''

  sshd_settings="$(sudo sshd -T)"

  for setting in 'passwordauthentication no' 'kbdinteractiveauthentication no'; do
    if ! grep -qxF "${setting}" <<< "${sshd_settings}"; then
      echo "sshd setting not in effect: ${setting}." >&2
      return 1
    fi
  done
}

test_user_groups() {
  local user_name=''
  local configured_groups=''
  local group_name=''

  user_name="$(id -un)"
  configured_groups=" $(id -nG "${user_name}") "

  for group_name in "${user_groups[@]}"; do
    if [[ ${configured_groups} != *" ${group_name} "* ]]; then
      echo "${user_name} is not in the ${group_name} group." >&2
      return 1
    fi
  done
}

main() {
  run_test test_first_run
  run_test test_packages_installed
  run_test test_ssh_password_authentication_disabled
  run_test test_user_groups
  run_test test_second_run
  run_test test_packages_installed
  run_test test_ssh_password_authentication_disabled
  run_test test_user_groups
}

main "$@"
