#!/bin/bash

IH_PRIVATE_TAP="consultingmd/ih-private"
IH_PRIVATE_TAP_URL="git@github.com:ConsultingMD/homebrew-ih-private.git"

function ih::setup::core.private-tap::help() {
  echo 'Tap the private ConsultingMD/homebrew-ih-private repository (engineers only)

    This step will:
    - Tap consultingmd/ih-private over SSH
    - Activate the private domain, so ih-setup runs the steps in that tap

    ih-setup loads the private steps on its next run.'
}

function ih::setup::core.private-tap::test() {
  if ! ih::user::is-engineer; then
    ih::log::debug "Skipping private tap check: user is not an engineer"
    return 0
  fi

  if ! brew tap | grep -qx "$IH_PRIVATE_TAP"; then
    ih::log::debug "$IH_PRIVATE_TAP is not tapped"
    return 1
  fi

  [ -d "${IH_SETUP_DOMAINS_DIR}/private" ]
}

function ih::setup::core.private-tap::deps() {
  # core.github sets up the SSH key the tap clone uses.
  echo "core.github"
}

function ih::setup::core.private-tap::install() {
  if ! ih::user::is-engineer; then
    ih::log::info "Skipping private tap: not required for non-engineers"
    return 0
  fi

  if ! brew tap | grep -qx "$IH_PRIVATE_TAP"; then
    brew tap "$IH_PRIVATE_TAP" "$IH_PRIVATE_TAP_URL" || return 1
  fi

  if brew trust --help >/dev/null 2>&1; then
    brew trust "$IH_PRIVATE_TAP" || ih::log::warn "Could not trust tap $IH_PRIVATE_TAP"
  fi

  # A domain is active when it has a directory here; see IH_SETUP_ACTIVE_DOMAINS in bin/ih-setup.
  mkdir -p "${IH_SETUP_DOMAINS_DIR}/private"
}
