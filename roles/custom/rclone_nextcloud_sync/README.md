<!--
SPDX-FileCopyrightText: 2026 Oliver Lorenz

SPDX-License-Identifier: AGPL-3.0-or-later
-->

# rclone-nextcloud-sync Ansible role

Manages the host-crontab `rclone` jobs that mirror data to/from Nextcloud -
the paperless documents (per-person mirror) and consume-folder, and the Music
Assistant/Navidrome library (`music`, `hoerspiele`, `audiobooks`) - plus log
rotation for the log files those jobs write to.

These jobs run on the host itself rather than in a container, since they need
direct filesystem access to `paperless_media_path`/`paperless_consume_path`
and `music_assistant_library_path`, and to this host's own `rclone.conf`. The
`rclone.conf` remotes (`nextcloud-scan`,
`nextcloud.oliverlorenz.com-jellyfin`) are provisioned out-of-band and are not
managed by this role or this playbook.

## Incident (2026-10-04, homeserver.oliverlorenz.com)

Load average hit ~150 and the root disk filled to 100%. Root cause, in order:

1. The `rclone-music-{music,hoerspiele,audiobooks}.log` files (fed by
   `--log-file`, appending forever, no rotation) had grown to ~38 GB
   combined, filling the root disk.
2. With the disk full, the paperless archive-sync cron job could no longer
   write/complete. That job had no `flock` guard, so cron kept starting a new
   instance every minute on top of the one still stuck from a minute before.
3. 142 stacked `rclone` processes accumulated over several hours, driving
   load average to ~150 and exhausting RAM/swap.

Fix applied directly on the host at the time: truncated the three oversized
logs (freed ~33 GB immediately), killed the stacked processes, and added
`flock -n` to the two paperless cron lines. This role codifies that fix as
IaC - flock-guarding is now mandatory for every job it manages, and the
logrotate policy below prevents the log growth that triggered the whole
chain - so a future reprovision of this host doesn't silently regress back
to the unguarded, unrotated state.

## Usage

Enable it per host in `inventory/host_vars/<host>/vars.yml`:

```yaml
rclone_nextcloud_sync_enabled: true
```

See `defaults/main.yml` for the full set of jobs, schedules, remotes and the
logrotate policy (rotation count, size threshold).

### Migration note for a host with pre-existing manual cron entries

`ansible.builtin.cron` identifies the entries it owns by a `# Ansible: <name>`
comment it writes above each line. It cannot recognise or take over a
differently-formatted crontab line that predates this role - enabling the
role will *add* its own marked entries alongside any old unmarked ones rather
than replacing them, which means each job would run twice.

Before the first run of this role on such a host, remove the old manual
lines once (`sudo crontab -e`, or `sudo crontab -r` if root's crontab
contains nothing else) - after that, this role owns and reconciles them on
every run.

Setting `rclone_nextcloud_sync_enabled: false` removes every cron job and the
logrotate drop-in this role manages.
