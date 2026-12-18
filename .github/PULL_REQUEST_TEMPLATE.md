## Checklist

- [ ] `helm lint --strict charts/<chart>` passes locally
- [ ] `helm template ... | kubeconform -strict -summary` passes both with default values and with optional features enabled (metrics, ingress, autoscaling, service account)
- [ ] chart `version` in `Chart.yaml` is bumped
- [ ] root README table and chart README changelog are updated
- [ ] third-party actions are referenced by tag or commit, not by branch
- [ ] no secrets or credentials committed

## Description

