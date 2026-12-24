# SPDX-FileCopyrightText: 2026 Oliver Lorenz
#
# SPDX-License-Identifier: AGPL-3.0-or-later

FROM docker.io/debian:trixie-slim AS fetch
ARG RELEASE_URL
ARG RELEASE_SHA256
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip
RUN curl -fsSL -o /aw.zip "$RELEASE_URL" \
 && echo "$RELEASE_SHA256  /aw.zip" | sha256sum -c - \
 && unzip -q /aw.zip 'activitywatch/aw-server-rust/*' -d /x

FROM docker.io/debian:trixie-slim
COPY --from=fetch /x/activitywatch/aw-server-rust/aw-server-rust /x/activitywatch/aw-server-rust/aw-sync /usr/local/bin/
COPY entrypoint.sh /entrypoint.sh
RUN chmod 0755 /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
