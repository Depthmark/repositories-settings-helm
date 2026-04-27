# hello-world

![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 0.1.0](https://img.shields.io/badge/AppVersion-0.1.0-informational?style=flat-square)

A minimal hello-world Helm chart template for Depthmark projects. Deploys an nginx container serving a static "Hello World" page.

**Homepage:** <https://github.com/Depthmark/template-helm>

## Source Code

* <https://github.com/Depthmark/template-helm>

## Prerequisites

- Kubernetes 1.19+
- Helm 3.0+

## Installation

### From OCI Registry (recommended)

```bash
helm install hello-world oci://ghcr.io/depthmark/charts/hello-world
```

### From Source

```bash
git clone https://github.com/Depthmark/template-helm.git
cd template-helm
helm install hello-world charts/hello-world
```

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| affinity | object | `{}` | Affinity rules for pod scheduling |
| commonLabels | object | `{}` | Labels to add to all resources |
| fullnameOverride | string | `""` | Override the full release name |
| image.pullPolicy | string | `"IfNotPresent"` | Image pull policy |
| image.registry | string | `""` | Container image registry |
| image.repository | string | `"nginx"` | Container image repository |
| image.tag | string | `"1.27-alpine"` | Image tag (defaults to Chart.appVersion) |
| imagePullSecrets | list | `[]` | Image pull secrets for private registries |
| nameOverride | string | `""` | Override the chart name |
| nodeSelector | object | `{}` | Node selector for pod scheduling |
| podAnnotations | object | `{}` | Pod annotations |
| podLabels | object | `{}` | Pod labels |
| podSecurityContext.fsGroup | int | `101` |  |
| podSecurityContext.runAsGroup | int | `101` |  |
| podSecurityContext.runAsNonRoot | bool | `true` |  |
| podSecurityContext.runAsUser | int | `101` |  |
| podSecurityContext.seccompProfile.type | string | `"RuntimeDefault"` |  |
| replicaCount | int | `1` | Number of replicas |
| resources.limits.cpu | string | `"100m"` |  |
| resources.limits.memory | string | `"64Mi"` |  |
| resources.requests.cpu | string | `"10m"` |  |
| resources.requests.memory | string | `"32Mi"` |  |
| securityContext.allowPrivilegeEscalation | bool | `false` |  |
| securityContext.capabilities.drop[0] | string | `"ALL"` |  |
| securityContext.readOnlyRootFilesystem | bool | `true` |  |
| service.annotations | object | `{}` | Service annotations |
| service.port | int | `80` | Service port |
| service.targetPort | int | `8080` | Container target port |
| service.type | string | `"ClusterIP"` | Service type |
| serviceAccount.annotations | object | `{}` | ServiceAccount annotations (e.g., for IRSA) |
| serviceAccount.automountServiceAccountToken | bool | `false` | Automount the ServiceAccount token |
| serviceAccount.create | bool | `true` | Create a ServiceAccount |
| serviceAccount.name | string | `""` | ServiceAccount name (defaults to fullname) |
| tolerations | list | `[]` | Tolerations for pod scheduling |
| topologySpreadConstraints | list | `[]` | Topology spread constraints |

## Testing

After deploying the chart, run the built-in Helm tests:

```bash
helm test hello-world
```

## Upgrade

```bash
helm upgrade hello-world oci://ghcr.io/depthmark/charts/hello-world
```

## Uninstall

```bash
helm uninstall hello-world
```

## Security

The chart enforces security best practices:
- Runs as non-root user
- Read-only root filesystem
- No privilege escalation
- Dropped Linux capabilities
