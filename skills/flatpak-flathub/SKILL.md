---
name: kde-flatpak-flathub
description: Package a KDE app as a Flatpak on the KDE runtime, set sandbox permissions for tray/notifications/portals, and publish to Flathub or KDE nightlies. Use when writing a manifest, debugging sandbox issues, or preparing Flathub submission.
---

# Flatpak and Flathub

Docs: `develop.kde.org/docs/packaging/flatpak` (sources in develop-kde-org
`content/docs/packaging/flatpak/*.md`). Flathub master manifests checked 2026-12-14.

## Runtime

`org.kde.Platform` / `org.kde.Sdk`. **Version drift:** the docs sample uses `"6.8"`, but
`flathub/org.kde.kcalc` and `flathub/org.kde.neochat` master use `"6.11"`. Always read the
current value from a recent KDE app on Flathub before writing yours.

## Manifest (JSON; KDE team uses JSON)

```json
{
  "id": "org.kde.myapp",
  "runtime": "org.kde.Platform",
  "runtime-version": "6.11",
  "sdk": "org.kde.Sdk",
  "command": "myapp",
  "rename-icon": "myapp-icon-name-if-needed",
  "finish-args": ["--device=dri", "--share=ipc", "--socket=fallback-x11", "--socket=wayland"],
  "modules": [ { "name": "myapp", "buildsystem": "cmake-ninja",
                 "sources": [ { "type": "archive", "url": "https://download.kde.org/stable/myapp/...tar.xz", "sha256": "..." } ] } ]
}
```
(KCalc's real finish-args exactly as above.) Extra deps first as modules; set
`cleanup` (`/include`, `/lib/cmake`, `/lib/pkgconfig`, `/share/man`...), `config-opts`.
Use release tarballs from download.kde.org (or `git` + `commit`) for stable;
`desktop-file-name-suffix` only for nightlies.

## Permissions (minimize; Flathub reviews them)

| Need | finish-arg (seen in NeoChat manifest) |
|------|---------------------------------------|
| Network | `--share=network` |
| GPU | `--device=dri` |
| Audio | `--socket=pulseaudio` |
| Tray | `--talk-name=org.kde.StatusNotifierWatcher` |
| Notifications | `--talk-name=org.freedesktop.Notifications` |
| Secrets / wallet | `--talk-name=org.freedesktop.secrets`, `org.kde.kwalletd6` |
| Job progress | `--talk-name=org.kde.kuiserver` |
| Files | prefer portals (xdg-desktop-portal-kde); avoid `--filesystem=home` |

## Build and test

```bash
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak-builder build --user --install-deps-from=flathub --force-clean --ccache --install org.kde.myapp.json
flatpak run org.kde.myapp
flatpak run --env=LC_ALL=de_DE org.kde.myapp    # locale test (.Locale extension)
```

## Publish

- Nightlies: manifest named `.flatpak-manifest.json` at repo root + KDE flatpak CI template +
  MR adding the project to `flatpaksigner-projects.yaml` in `sysadmin/ci-utilities` (docs).
- Flathub: PR per Flathub CONTRIBUTING; app ID, metainfo with screenshots, minimal
  permissions, `bot, build org.kde.yourapp` in the PR to test. Needs metainfo
  (`skills/about-and-metadata`) and a valid icon.

## Gotchas

Window icon blank -> app ID mismatch with desktop file; missing tray -> no
StatusNotifierWatcher talk-name; file dialogs need portals; `kde-builder`/old
`flatpak-kde-applications` Jenkins path is deprecated.
