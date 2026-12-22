<!--
SPDX-FileCopyrightText: 2026 Oliver Lorenz

SPDX-License-Identifier: AGPL-3.0-or-later
-->

# scan-ftp Ansible role

Upload-only FTP inbox (`vsftpd` on the host) for the Brother MFC-L2750DW, which scans straight
into the Paperless consume directory. There is one directory per person; Paperless workflows
matching `*/consume/<name>/scan/*` set the document owner.

Plain FTP: the server only listens on the host's LAN address. The only account is a virtual
user; it cannot download, delete or rename, and its uploads belong to the `mash` user.

```yaml
scan_ftp_enabled: true
scan_ftp_password: "..."
scan_ftp_directories: [fatima, fatima/scan]
```

In the printer profile: host = LAN address of this server (reserve it in the router), port 21,
passive mode on, store directory `<name>/scan`.
