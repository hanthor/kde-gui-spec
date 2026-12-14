# Quickstart: zero -> KDE app -> Flatpak

Pick a lane and follow it top to bottom. All lanes share the UI scaffold of
[skills/quick-start-kirigami](skills/quick-start-kirigami/SKILL.md) (QML) and the exact build files of
[skills/language-quickstart](skills/language-quickstart/SKILL.md). Widgets/KXmlGui apps: skip to
[skills/quick-start-widgets](skills/quick-start-widgets/SKILL.md). The commands below follow the official
tutorials at develop.kde.org (sources checked 2026-12-14); they were **not executed here**
(no KF6 dev packages on the authoring machine).

## Step 0: everyone

Decide the app ID (`org.kde.myapp`, or your own reverse-DNS). Install Qt6 + KDE Frameworks dev packages.
Debian/Ubuntu names from the tutorial: `build-essential cmake extra-cmake-modules libkirigami-dev
libkf6i18n-dev libkf6coreaddons-dev libkf6iconthemes-dev qt6-base-dev qt6-declarative-dev
libkf6qqc2desktopstyle-dev`; Arch: `base-devel extra-cmake-modules cmake kirigami ki18n kcoreaddons breeze
kiconthemes qt6-base qt6-declarative qqc2-desktop-style`; Fedora: `kf6-kirigami-devel kf6-ki18n-devel
kf6-kcoreaddons-devel kf6-kiconthemes-devel qt6-qtbase-devel qt6-qtdeclarative-devel kf6-qqc2-desktop-style`.
On an old distro use distrobox or `kde-builder` ([skills/packaging-cmake](skills/packaging-cmake/SKILL.md)).

## Lane: C++ + QML

1. Create `CMakeLists.txt`, `src/{CMakeLists.txt,main.cpp,Main.qml}`, `org.kde.myapp.desktop`
   (copy from language-quickstart, section C++).
2. Build and run:
   ```bash
   cmake -B build/ --install-prefix ~/.local && cmake --build build/ && cmake --install build/
   myapp-binary                            # or: QT_QUICK_CONTROLS_MOBILE=1 myapp-binary
   ```
3. Flatpak: write the manifest from [skills/flatpak-flathub](skills/flatpak-flathub/SKILL.md), then
   `flatpak-builder build --user --install-deps-from=flathub --force-clean --install org.kde.myapp.json`.

## Lane: Python (PySide6)

1. Create `pyproject.toml`, `MANIFEST.in`, `src/{__init__.py,__main__.py,app.py,qml/Main.qml}`, desktop file
   (language-quickstart, section Python).
2. Run: `pipx run --system-site-packages --spec . kirigami_hello` (replace with your script name);
   `--system-site-packages` keeps PySide6 and Kirigami on one Qt build.
3. Install: `pipx install --force --system-site-packages .`; copy the desktop file to
   `~/.local/share/applications` so the Wayland window icon works.
4. Flatpak: the docs have a dedicated page (`develop.kde.org/docs/getting-started/python/python-flatpak`):
   not distilled here (unverified).
5. Caveat: no KI18n Python binding is documented; `i18n()` in QML needs a workaround (unverified).

## Lane: Rust (cxx-qt)

1. Create `CMakeLists.txt` (drives Cargo), `Cargo.toml`, `build.rs`, desktop file, `src/{main.rs,qml/Main.qml}`
   (language-quickstart, section Rust). Dependencies: `cxx-qt 0.8.x`; optional `cxx-kde-frameworks` (git).
2. Build and install: `cmake -B build --install-prefix ~/.local && cmake --build build/ && cmake --install build/`.
3. Run `kirigami_hello` (your binary); `cargo run` works but has no window icon until installed.
4. Flatpak: docs page `develop.kde.org/docs/getting-started/rust/rust-flatpak` (not distilled: unverified);
   for Flathub you need vendored crate sources.

## Everyone: verify before calling it done

```bash
scripts/lint-app.sh /path/to/your-app
desktop-file-validate org.kde.myapp.desktop
appstreamcli validate --pedantic org.kde.myapp.metainfo.xml
```
- [ ] runs at 360px width and with `QT_QUICK_CONTROLS_MOBILE=1` ([skills/convergence](skills/convergence/SKILL.md))
- [ ] dark scheme, font size 14, RTL (`LANGUAGE=ar_AR`) ([skills/accessibility](skills/accessibility/SKILL.md))
- [ ] settings via KConfigXT and applied immediately ([skills/settings-kconfig](skills/settings-kconfig/SKILL.md))
- [ ] About page, translations installed ([skills/about-and-metadata](skills/about-and-metadata/SKILL.md), [skills/i18n](skills/i18n/SKILL.md))
- [ ] full audit: [skills/kde-hig-audit](skills/kde-hig-audit/SKILL.md)

## CI from day one

A GitHub or KDE GitLab job that runs `cmake`, `ctest`, `desktop-file-validate`, `appstreamcli validate` and
the Flatpak build. KDE's own nightly Flatpak CI template and publishing flow are described in
[skills/flatpak-flathub](skills/flatpak-flathub/SKILL.md); GitHub Actions specifics are not covered here.
