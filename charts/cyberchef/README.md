# cyberchef

Helm chart for deploying [cyberchef](https://github.com/gchq/CyberChef).

This chart is not maintained by the upstream project and any issues with the chart should be raised [here](https://github.com/Wu-Wu/charts/issues/new).

## Source code

- https://github.com/gchq/CyberChef

## TL;DR
```
helm repo add wu-wu https://charts.zyxmasta.net
helm repo update
helm install cyberchef wu-wu/cyberchef
```

## Installing the Chart
To install the chart with the release name `cyberchef`
```
helm install cyberchef wu-wu/cyberchef
```

## Uninstalling the Chart
To uninstall the `cyberchef` deployment
```
helm uninstall cyberchef
```

## Parameters

### Global parameters

| Name               | Description                                   | Value |
| ------------------ | --------------------------------------------- | ----- |
| `replicaCount`     | Number of replicas of the cyberchef Deployment | `1`   |
| `affinity`         | Affinity for pod assignment                   | `{}`  |
| `nodeSelector`     | Node labels for pod assignment                | `{}`  |
| `tolerations`      | Tolerations for pod assignment                | `[]`  |
| `podAnnotations`   | Additional annotations for the Pod resource   | `{}`  |
| `podLabels`        | Additional labels for the Pod resource        | `{}`  |
| `imagePullSecrets` | Docker registry pull secrets                  | `[]`  |
| `nameOverride`     | Name override                                 | `""`  |
| `fullnameOverride` | Full name override                            | `""`  |

### Image parameters

| Name               | Description                                                      | Value                         |
| ------------------ | ---------------------------------------------------------------- | ----------------------------- |
| `image.repository` | Container image repository                                       | `ghcr.io/gchq/cyberchef` |
| `image.pullPolicy` | Container image pull policy                                      | `IfNotPresent`                |
| `image.tag`        | Overrides the image tag whose default is the chart appVersion    | `""`                          |

### Metrics parameters
| Name                                               | Description                               | Default Value                                              |
|----------------------------------------------------|-------------------------------------------|------------------------------------------------------------|
| `metrics.enabled`                                  | Enables metrics                           | `false`                                                    |
| `metrics.containerName`                            | Nginx Prometheus exporter container name  | `nginx-prometheus-exporter`                                |
| `metrics.image.repository`                         | Metrics Docker image repository           | `nginx/nginx-prometheus-exporter`                          |
| `metrics.image.pullPolicy`                         | Metrics Docker image pull policy          | `IfNotPresent`                                             |
| `metrics.image.tag`                                | Overrides the metrics image tag           | `"1.5.1"`                                                  |
| `metrics.args`                                     | Metrics container command arguments       | `["--nginx.scrape-uri=http://localhost:8081/stub_status"]` |
| `metrics.port`                                     | Metrics port number                       | `9113`                                                     |
| `metrics.portName`                                 | Metrics port name                         | `metrics`                                                  |
| `metrics.resources.requests.cpu`                   | Minimum CPU requested                     |                                                            |
| `metrics.resources.requests.memory`                | Minimum memory requested                  |                                                            |
| `metrics.resources.limits.cpu`                     | Maximum CPU allowed                       |                                                            |
| `metrics.resources.limits.memory`                  | Maximum memory allowed                    |                                                            |
| `metrics.securityContext.capabilities.drop`        | Capabilities to drop                      |                                                            |
| `metrics.securityContext.readOnlyRootFilesystem`   | If root filesystem should be read-only    |                                                            |
| `metrics.securityContext.runAsNonRoot`             | If container should be run as non-root    |                                                            |
| `metrics.securityContext.runAsUser`                | User to run container as                  |                                                            |
| `metrics.securityContext.runAsGroup`               | Group to run container as                 |                                                            |
| `metrics.securityContext.allowPrivilegeEscalation` | If privilege escalation should be allowed |                                                            |
| `metrics.securityContext.seccompProfile.type`      | seccomp profile type                      |                                                            |

### Service account parameters

| Name                         | Description                                                                                                            | Value   |
| ---------------------------- | ---------------------------------------------------------------------------------------------------------------------- | ------- |
| `serviceAccount.create`      | Specifies whether a service account should be created                                                                  | `false` |
| `serviceAccount.automount`   | Automatically mount a ServiceAccount's API credentials?                                                                | `true`  |
| `serviceAccount.annotations` | Additional annotations for the ServiceAccount resource                                                                 | `{}`    |
| `serviceAccount.name`        | The name of the service account to use. If not set and create is true, a name is generated using the fullname template | `""`    |

### Security context parameters

| Name                                       | Description                                     | Value            |
| ------------------------------------------ | ----------------------------------------------- | ---------------- |
| `securityContext.capabilities.drop`        | Capabilities to drop                            | `["ALL"]`        |
| `securityContext.readOnlyRootFilesystem`   | If root filesystem should be read-only          | `true`           |
| `securityContext.runAsNonRoot`             | If container should be run as non-root          | `true`           |
| `securityContext.runAsUser`                | User to run container as                        | `10099`          |
| `securityContext.runAsGroup`               | Group to run container as                       | `10099`          |
| `securityContext.allowPrivilegeEscalation` | If privilege escalation should be allowed       | `false`          |
| `securityContext.seccompProfile.type`      | seccomp profile type                            | `RuntimeDefault` |

### Service parameters

| Name           | Description            | Value         |
| -------------- | ---------------------- | ------------- |
| `service.type` | Service type to create | `ClusterIP`   |
| `service.port` | Service port to use    | `8080`        |

### Ingress parameters

| Name                  | Description                                                              | Value   |
| --------------------- | ------------------------------------------------------------------------ | ------- |
| `ingress.enabled`     | Enable ingress record generation                                         | `false` |
| `ingress.className`   | IngressClass that will be be used to implement the Ingress               | `""`    |
| `ingress.annotations` | Additional annotations for the Ingress resource                          | `{}`    |
| `ingress.hosts`       | An array with hostname(s) to be covered with the ingress record          | `[]`    |
| `ingress.tls`         | TLS configuration for hostname(s) to be covered with this ingress record | `[]`    |

### Resources parameters

| Name                        | Description              | Value  |
| --------------------------- | ------------------------ | ------ |
| `resources.requests.cpu`    | Minimum CPU requested    |        |
| `resources.requests.memory` | Minimum memory requested |        |
| `resources.limits.cpu`      | Maximum CPU allowed      |        |
| `resources.limits.memory`   | Maximum memory allowed   |        |

### Autoscaling parameters

| Name                                            | Description                          | Value   |
| ----------------------------------------------- | ------------------------------------ | ------- |
| `autoscaling.enabled`                           | Enable Horizontal POD autoscaling    | `false` |
| `autoscaling.minReplicas`                       | Minimum number of replicas           | `1`     |
| `autoscaling.maxReplicas`                       | Maximum number of replicas           | `100`   |
| `autoscaling.targetCPUUtilizationPercentage`    | Target CPU utilization percentage    | `80`    |
| `autoscaling.targetMemoryUtilizationPercentage` | Target Memory utilization percentage | `80`    |

### Nginx configuration parameters
| Name                          | Description                                               | Value |
|-------------------------------|-----------------------------------------------------------|-------|
| `nginxConf.existingConfigmap` | Provide an existing ConfigMap for the Nginx configuration | `""`  |
| `nginxConf.cachePath`         | Provide a cache path override (useful for other cyberchef images such as Chainguard) | `/var/cache/nginx` |

### Extra volumes parameter
| Name           | Description                            | Value |
|----------------|----------------------------------------|-------|
| `extraVolumes` | Provide extra volumes for the main pod | `[]`  |

### Extra containers parameter
| Name              | Description                               | Value |
|-------------------|-------------------------------------------|-------|
| `extraContainers` | Provide extra containers for the main pod | `[]`  |

## Changelog

### 0.1.0
- Update the CyberChef image to 11.7.0; upstream 11.x ships nginx-unprivileged
  and serves port 8080, which matches the chart's default nginx configuration

### 0.0.2
- Modernize the ingress template: `networking.k8s.io/v1` only, `pathType` defaults to `Prefix`
- Roll out the Deployment automatically on nginx ConfigMap changes (`checksum/conf` pod annotation)
- Pin the busybox image in the helm test pod

### 0.0.1
- Initial release
