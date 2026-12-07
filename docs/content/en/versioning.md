---
title: Versioning
description: How to pin the chart, what its version and its appVersion mean, how a release is produced, and how these pages reach the site.
weight: 9
translationKey: helm-chart-versioning
---

## Choose a reference {#choose-a-reference}

| Reference | Example | Use when |
| --- | --- | --- |
| Chart version | `--version 0.1.1` | By default. You review each upgrade. |
| Chart digest | `oci://ghcr.io/depthmark/charts/repo-settings@sha256:...` | A policy engine verifies the chart artifact, or you need a reference nobody can move. |
| No version | none | Never. Helm installs the newest chart, so what runs depends on the day you ran the command. |

The chart deploys a GitHub App that changes repository settings across an organization. Pin it like any other privileged dependency, in your values and in the CD tool that applies them.

While the major version is `0`, a breaking change raises the minor version. Read the [chart changelog](https://github.com/Depthmark/repositories-settings-helm/blob/main/charts/repo-settings/CHANGELOG.md) for every version you cross, not only the one you land on.

## Chart version and app version {#chart-version-and-app-version}

| Field of `Chart.yaml` | Meaning |
| --- | --- |
| `version` | The chart's own version. It changes when a template or a value changes, even when the service did not. |
| `appVersion` | The repositories-settings release the chart was tested with, and the default for `image.tag`. |

Pin the chart with `--version`. Pin the service separately with `image.digest` when the two must move independently, and check the service's [changelog](https://github.com/Depthmark/repositories-settings/blob/main/CHANGELOG.md) before you run an image other than the chart's `appVersion`.

## How a release is produced {#how-a-release-is-produced}

1. Pull requests are squash merged into `main` with a conventional commit title, such as `feat:` or `fix:`.
2. Release Please keeps a release pull request open with the next `Chart.yaml` version and its changelog.
3. Merging it creates the GitHub release and its tag, `repo-settings-vX.Y.Z`.
4. The release workflow packages the chart, pushes it to `ghcr.io/depthmark/charts/repo-settings`, and signs it with cosign, keyless, through the GitHub Actions identity of the release.

## How these pages reach the site {#how-these-pages-reach-the-site}

These pages live in the chart's repository, under `docs/content/`, next to the chart they describe. The repository root is a [Hugo module](https://gohugo.io/hugo-modules/) that the repositories-settings site imports and mounts at `/integrations/helm-chart/`.

The chart's tags, such as `repo-settings-v0.1.1`, carry the component name, so Go does not read them as module versions. The site therefore pins a commit of the chart's `main`, which Go records as a pseudo-version and which no later push can change. A page change here reaches the site in two merges: one here, then one in the site's repository that moves the pin. That second merge builds the pages and checks their links.
