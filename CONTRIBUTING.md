# Contributing

Thanks for taking the time to improve the charts!

## Workflow

1. Create a branch from `main`, one topic per branch.
2. Any change to a chart bumps its `version` in `Chart.yaml` (semver), the
   version cell in the root README table and a new section in the chart
   README changelog.
3. Open a pull request against `main`. `main` accepts **squash merges only**
   and both CI checks (`Helm Lint & Schema Validation`,
   `Validate Helm Manifests Against Kubernetes API`) must be green.

## Local checks

Run the same checks the CI runs before opening a PR:

| Change type                  | Check to run                                                                  |
| ---------------------------- | ----------------------------------------------------------------------------- |
| any change under `charts/`   | `helm lint --strict charts/<chart>`                                           |
| template change              | `helm template <chart> \| kubeconform -strict -summary`                       |
| optional features (metrics, ingress, autoscaling, service account) | same command with the corresponding `--set` flags, the CI validates both combinations |
| workflow change              | `actionlint`                                                                  |

If you render manifests with values that reference an existing ConfigMap via
`nginxConf.existingConfigmap`, remember the chart-provided ConfigMap is named
`<release>-cyberchef-nginx-conf` and is skipped when `existingConfigmap` is set.

## Releases

Merging a PR that changes `charts/**` triggers `.github/workflows/release.yaml`:
the changed charts are packaged into a GitHub Release and `index.yaml` is
republished to the `gh-pages` branch. Nothing is published manually.
