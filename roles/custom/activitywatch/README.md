<!--
SPDX-FileCopyrightText: 2026 Oliver Lorenz

SPDX-License-Identifier: AGPL-3.0-or-later
-->

# activitywatch

Central ActivityWatch server. Devices write `aw-sync` files into Nextcloud, root's cron
downloads them with `rclone` (one way), and the container imports them.

## Server which runs the service (tailnet only, via tsdproxy)

```yaml
activitywatch_enabled: true
activitywatch_api_key: "…"   # secrets.yml, e.g. `openssl rand -hex 32`
activitywatch_rclone_source: "activitywatch:"   # own remote, e.g. a read-only public share of the folder
activitywatch_cors_origins:
  - "https://activitywatch.{{ base_domain }}"
  - "http://activitywatch.service.{{ base_domain }}"
activitywatch_container_additional_networks_custom:
  - "{{ tsdproxy_container_network }}"
activitywatch_container_labels_additional_labels_custom:
  - tsdproxy.enable=true
  - tsdproxy.name=activitywatch
  - "tsdproxy.port.1=80/http:{{ activitywatch_container_http_port }}/http"
```

## Public reverse proxy (login by tinyauth, API key added by Traefik)

Merge into `traefik_provider_configuration_extension_yaml`, and add a CNAME for the hostname.

```yaml
http:
  routers:
    activitywatch:
      rule: "Host(`activitywatch.{{ base_domain }}`)"
      service: activitywatch
      middlewares: ["{{ tinyauth_identifier }}@docker", activitywatch-key]
      entryPoints: ["{{ traefik_entrypoint_primary }}"]
      tls:
        certResolver: "{{ traefik_certResolver_primary }}"
  middlewares:
    activitywatch-key:
      headers:
        customRequestHeaders:
          Authorization: "Bearer {{ activitywatch_api_key }}"
  services:
    activitywatch:
      loadBalancer:
        servers:
          - url: "http://activitywatch.service.{{ base_domain }}"
```
