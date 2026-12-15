#!/bin/bash

IH_PRIVATE_TAP="consultingmd/ih-private"
IH_PRIVATE_TAP_URL="git@github.com:ConsultingMD/homebrew-ih-private.git"

function ih::setup::core.private-tap::help() {
  echo 'Tap the private ConsultingMD/homebrew-ih-private repository (engineers only)

    This step will:
    - Tap consultingmd/ih-private over SSH for engineers
    - Untap it for anyone confirmed not to be an engineer

    ih-setup loads the steps in that tap on its next run.'
}

function ih::setup::core.private-tap::is-tapped() {
  brew tap | grep -qx "$IH_PRIVATE_TAP"
}

# Untap only on a confirmed "not-engineer". is-engineer also fails when the
# GitHub check can't run, and that must not remove the tap.
function ih::setup::core.private-tap::confirmed-not-engineer() {
  [ "$(cat "$IH_USER_ROLE_MARKER" 2>/dev/null)" = "not-engineer" ]
}

function ih::setup::core.private-tap::test() {
  if ih::user::is-engineer; then
    ih::setup::core.private-tap::is-tapped
    return
  fi

  # Someone who left the engineering team can't fetch the tap, and brew update then fails.
  if ih::setup::core.private-tap::confirmed-not-engineer && ih::setup::core.private-tap::is-tapped; then
    return 1
  fi
  return 0
}

function ih::setup::core.private-tap::deps() {
  # core.github sets up the SSH key the tap clone uses.
  echo "core.github"
}

function ih::setup::core.private-tap::install() {
  if ! ih::user::is-engineer; then
    if ih::setup::core.private-tap::confirmed-not-engineer && ih::setup::core.private-tap::is-tapped; then
      ih::log::info "Removing $IH_PRIVATE_TAP: you are not on the engineering team"
      brew untap "$IH_PRIVATE_TAP" || return 1
    else
      ih::log::info "Skipping private tap: not required for non-engineers"
    fi
    return 0
  fi

  if ih::setup::core.private-tap::is-tapped; then
    return 0
  fi

  brew tap "$IH_PRIVATE_TAP" "$IH_PRIVATE_TAP_URL" || return 1

  # ih-setup loaded its steps before this one ran, so the tap's steps need another run.
  if [ -d "$IH_PRIVATE_TAP_DIR/lib" ]; then
    ih::log::info "Run 'ih-setup install' again to install the steps from $IH_PRIVATE_TAP"
  fi
}
