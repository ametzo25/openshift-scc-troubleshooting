#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="${1:-default}"
SA_NAME="middleware-sa"

echo "Applying ServiceAccount and Deployment in namespace: ${NAMESPACE}"
oc apply -f serviceaccount.yaml -n "${NAMESPACE}"
oc adm policy add-scc-to-user anyuid -z "${SA_NAME}" -n "${NAMESPACE}"
oc apply -f deployment.yaml -n "${NAMESPACE}"

echo "Waiting for rollout..."
oc rollout status deployment/middleware-app -n "${NAMESPACE}" --timeout=60s

echo "Verification:"
oc get pods -l app=middleware-app -n "${NAMESPACE}" -o wide
oc describe pod -l app=middleware-app -n "${NAMESPACE}" | grep -iE "scc|service account" || true
