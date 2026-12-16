#!/bin/bash

CA_DIR="$HOME/.ih/certs"
LEGACY_CERT_SCRIPT="$IH_DEFAULT_DIR/11_certificates.sh"
MOZILLA_PATH="$CA_DIR/mozilla.pem"
SYSTEM_BUNDLE="/etc/ssl/cert.pem"
# Older versions copied these into CA_DIR. Other tools write there too, so remove only these names.
OLD_CA_FILES=(grand_rounds_chained_ca.pem grand_rounds_dlp_ca.pem grand_rounds_root_ca.pem readme.md)

function ih::setup::core.certificates::help() {
  # shellcheck disable=SC2016
  echo 'Point $HOME/.ih/certs/mozilla.pem at the system CA bundle

    Some tools read CA certs from $HOME/.ih/certs instead of the
    System keychain, such as docker-compose files that mount
    mozilla.pem.

    This step will:
        - Point $HOME/.ih/certs/mozilla.pem at /etc/ssl/cert.pem
        - Remove the CA files that older versions copied into
          $HOME/.ih/certs
        - Remove the 11_certificates.sh shell script that older
          versions installed, which set SSL_CERT_FILE and other
          variables to a downloaded bundle
    '
}

# Check if the step has been installed and return 0 if it has.
# Otherwise return 1.
function ih::setup::core.certificates::test() {
  if [ -f "$LEGACY_CERT_SCRIPT" ]; then
    return 1
  fi

  local OLD_CA_FILE
  for OLD_CA_FILE in "${OLD_CA_FILES[@]}"; do
    if [ -e "$CA_DIR/$OLD_CA_FILE" ]; then
      return 1
    fi
  done

  if [ ! -L "$MOZILLA_PATH" ] || [ "$(readlink "$MOZILLA_PATH")" != "$SYSTEM_BUNDLE" ]; then
    return 1
  fi

  return 0
}

# Echo a space-delimited list of steps which must be installed before this one can be.
function ih::setup::core.certificates::deps() {
  echo "core.shell"
}

function ih::setup::core.certificates::install() {
  mkdir -p "$CA_DIR"

  # Device management maintains /etc/ssl/cert.pem and re-links an
  # existing mozilla.pem to it, so a copy here would be replaced.
  if [ ! -L "$MOZILLA_PATH" ] || [ "$(readlink "$MOZILLA_PATH")" != "$SYSTEM_BUNDLE" ]; then
    ih::log::info "Linking $MOZILLA_PATH to $SYSTEM_BUNDLE"
    rm -f "$MOZILLA_PATH"
    ln -s "$SYSTEM_BUNDLE" "$MOZILLA_PATH"
  fi

  local OLD_CA_FILE
  for OLD_CA_FILE in "${OLD_CA_FILES[@]}"; do
    if [ -e "$CA_DIR/$OLD_CA_FILE" ]; then
      ih::log::info "Removing $CA_DIR/$OLD_CA_FILE, which is no longer needed"
      rm -f "$CA_DIR/$OLD_CA_FILE"
    fi
  done

  if [ -f "$LEGACY_CERT_SCRIPT" ]; then
    ih::log::info "Removing $LEGACY_CERT_SCRIPT. Open a new shell to clear SSL_CERT_FILE and the other variables it set."
    rm -f "$LEGACY_CERT_SCRIPT"
  fi
}
