# OpenShift SCC Troubleshooting (Ops Approach)

## The Problem
In production middleware environments, operations teams often **cannot modify vendor Dockerfiles**. When a container image requires specific privileges (e.g., binding to port `80` or running with a fixed UID), OpenShift blocks it under the default `restricted-v2` Security Context Constraint (SCC), resulting in:

`Error creating: pods "..." is forbidden: unable to validate against any security context constraint`

## Root Cause
By default, pods run under the `default` ServiceAccount with `restricted-v2`:
- Arbitrary non-root UID enforced
- Privileged ports (`< 1024`) and fixed `runAsUser` rejected

## Diagnosis Commands
```bash
oc get pods -n <namespace>
oc describe replicaset -l app=middleware-app -n <namespace>
oc get pod <pod-name> -o yaml | grep -i scc
```

## The Solution
- Never grant extra SCCs to the default ServiceAccount.
- Create a dedicated ServiceAccount (02-fix-sa-scc/serviceaccount.yaml).
- Bind the minimal required SCC to that ServiceAccount only (02-fix-sa-scc/apply-scc.sh).
- Update the Deployment to reference serviceAccountName: middleware-sa.
- For stricter production governance, replace anyuid with a scoped custom SCC (03-custom-scc/scc-middleware.yaml) that blocks privileged mode and limits Linux capabilities.

## Repository Structure
- 01-broken/ — Deployment reproducing the SCC rejection.
- 02-fix-sa-scc/ — Dedicated ServiceAccount, updated Deployment, and apply/verify script.
- 03-custom-scc/ — Least-privilege custom SCC alternative for production.
