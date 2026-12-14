---
name: kde-feedback-and-errors
description: Status, error, undo and notification patterns for KDE apps - InlineMessage, passive notifications, KNotification, progress, destructive actions, tray rules. Use when reporting results, handling failures, or confirming/undoing deletion.
---

# Feedback and errors

Source: `reference/hig/status-changes.md`, `getting-input.md`, `simple-by-default.md`.

## Pick the channel

| Event | Channel |
|-------|---------|
| Success of a visible action | Change the UI; no "Done" message (exception: long task user may have forgotten) |
| Minor ignorable info, undo not critical | `showPassiveNotification(text, timeout, actionText, callback)` |
| Needs attention, non-blocking | `Kirigami.InlineMessage` (page-wide: header/footer position) |
| Invalid input | `InlineMessage` + disable confirm; prevent errors via structured input |
| Blocking decision or blocking progress | `Kirigami.PromptDialog` / progress dialog (only then) |
| App in background, actionable | `KNotification` with urgency Low/Normal/Critical; avoid Low |
| App in foreground | Never a system notification |
| System-level change | OSD: Plasma only, never an app |
| Long task | progress (`LoadingPlaceholder`/`BusyIndicator`) + Task Manager badge via `setBadgeNumber` |
| Status monitoring | badges, notifications; tray icon last resort and opt-in |

## Error messages

Ladder: make impossible > "what went wrong + fix action" > "what went wrong + how to proceed" >
(never) description only / technical text / silent failure. Plain language,
actionable, identify third-party failures as such. Phrase impersonally, no "You".

## Destructive actions

- Move to Trash for files; permanent delete only after confirm; label "Delete".
- Reversible removals: remove immediately, show passive notification with "Undo",
  delay the real delete until the notification expires (HIG "deferred deletion").
- Place destructive items in menus/sub-pages, not under a stray click; use
  `edit-delete` (red) vs `trash-empty` (black Move to Trash) per `tokens/icons.md`.
- Confirmation dialogs sparingly; one dialog at a time.

## Notification details

C++ `KNotification("eventid")` needs a `<app>.notifyrc` installed; Tokodon builds
actions with `KNotificationAction` (`notificationhandler.cpp:50,79`); NeoChat adds
reply action (`notificationsmanager.cpp:11-13` includes
`KNotificationReplyAction`). Never use notifications to advertise features.
Flatpak: talk to `org.freedesktop.Notifications` (`skills/flatpak-flathub`).
