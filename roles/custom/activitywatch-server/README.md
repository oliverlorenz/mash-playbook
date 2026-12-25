<!--
SPDX-FileCopyrightText: 2026 Oliver Lorenz

SPDX-License-Identifier: AGPL-3.0-or-later
-->

# activitywatch-server

MCP server (with OAuth) and REST API in front of an ActivityWatch server, see
[activitywatch-server](https://github.com/oliverlorenz/activitywatch-server). Not to be confused
with the `activitywatch` role, which runs ActivityWatch itself.

## Configuration

```yaml
activitywatch_server_enabled: true
activitywatch_server_hostname: mcp.example.com
activitywatch_server_path_prefix: /activitywatch
# At least 16 characters
activitywatch_server_environment_token_master_secret: ""
```

The MCP endpoint is then `https://mcp.example.com/activitywatch/mcp`. Set the ActivityWatch
servers clients may choose from; they have to be reachable from the container:

```yaml
activitywatch_server_environment_allowed_targets:
  - http://activitywatch.example.internal:5600
```

The consent page then asks for one of these servers and its API key. Without this list it asks
for the access password, any URL and the API key.
