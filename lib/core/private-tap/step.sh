#!/bin/bash

IH_PRIVATE_TAP="consultingmd/ih-private"
IH_PRIVATE_TAP_REPO="ConsultingMD/homebrew-ih-private"
IH_PRIVATE_TAP_URL="git@github.com:${IH_PRIVATE_TAP_REPO}.git"

function ih::setup::core.private-tap::help() {
  echo 'Tap the private ConsultingMD/homebrew-ih-private repository

    This step will:
    - Tap consultingmd/ih-private over SSH if you can read the repository
    - Untap it if GitHub confirms you no longer can'
}

function ih::setup::core.private-tap::is-tapped() {
  brew tap | grep -qx "$IH_PRIVATE_TAP"
}

# Repository access, not a team list, decides who gets the tap, so granting a team
# read on the repository is the only change needed. Prints "yes", "no" (GitHub
# returned 404) or "unknown" (gh missing, logged out or offline). Only "no" untaps.
function ih::setup::core.private-tap::access() {
  local OUT
  if ! command -v gh >/dev/null 2>&1; then
    echo unknown
  elif OUT=$(gh api "repos/$IH_PRIVATE_TAP_REPO" --jq .full_name 2>&1); then
    echo yes
  elif [[ $OUT == *"HTTP 404"* ]]; then
    echo no
  else
    echo unknown
  fi
}

function ih::setup::core.private-tap::test() {
  case "$(ih::setup::core.private-tap::access)" in
    yes) ih::setup::core.private-tap::is-tapped ;;
    # Someone who lost access can't fetch the tap, and brew update then fails.
    no) ! ih::setup::core.private-tap::is-tapped ;;
    *) return 0 ;;
  esac
}

function ih::setup::core.private-tap::deps() {
  # core.github sets up the SSH key the tap clone uses.
  echo "core.github"
}

function ih::setup::core.private-tap::install() {
  case "$(ih::setup::core.private-tap::access)" in
    yes)
      ih::setup::core.private-tap::is-tapped && return 0
      brew tap "$IH_PRIVATE_TAP" "$IH_PRIVATE_TAP_URL"
      ;;
    no)
      if ih::setup::core.private-tap::is-tapped; then
        ih::log::info "Removing $IH_PRIVATE_TAP: you no longer have access to $IH_PRIVATE_TAP_REPO"
        brew untap "$IH_PRIVATE_TAP"
      fi
      ;;
    *)
      ih::log::warn "Could not check access to $IH_PRIVATE_TAP_REPO; skipping the private tap. Run 'gh auth status' and retry."
      ;;
  esac
}
