#!/bin/bash

# Changes to this file will be overwritten if you update the ih-core formula

# ih writes its GKE contexts to ~/.kube/ih and never to ~/.kube/config. kubectl
# takes current-context from the first file in KUBECONFIG that sets one, so the
# ih file goes first. Skipped without ih, because kubectl and gcloud write new
# contexts to the first file listed.
if command -v ih >/dev/null 2>&1; then
  case ":${KUBECONFIG:-}:" in
    *":${HOME}/.kube/ih:"*) ;;
    ::) export KUBECONFIG="${HOME}/.kube/ih:${HOME}/.kube/config" ;;
    *) export KUBECONFIG="${HOME}/.kube/ih:${KUBECONFIG}" ;;
  esac
fi
