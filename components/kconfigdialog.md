---
name: component-kconfigdialog
description: KConfigDialog wiring a KConfigXT settings class to Widgets pages whose controls are named kcfg_<Entry>. Read when building a Preferences dialog in a Widgets app.
---

# KConfigDialog

Pattern (KCalc `kcalc/kcalc.cpp:1700-1756`):

```cpp
void KCalculator::showSettings()
{
    if (KConfigDialog::showDialog(u"settings"_s))   // reuse if open
        return;
    auto *dialog = new KConfigDialog(this, u"settings"_s, KCalcSettings::self());
    auto *general = new General(nullptr);            // a .ui form
    dialog->addPage(general, i18n("General"), u"accessories-calculator"_s, i18n("General Settings"));
    connect(dialog, &KConfigDialog::settingsChanged, this, &KCalculator::updateSettings);
    dialog->show();
}
```

- In the `.ui`, name each widget `kcfg_<EntryName>` (KCalc `general->kcfg_Precision`,
  line 1711). KConfigDialog binds, saves, resets and enables Apply automatically.
- `KCalcSettings` is generated from `kcalc.kcfg` + `kcalc_settings.kcfgc`
  (`Singleton=true`, `Mutators=true`); see `skills/settings-kconfig`.
- Gwenview: `gwenview/app/configdialog.cpp:45` subclasses it.
- Larger apps: `KPageDialog` (Dolphin `settings/dolphinsettingsdialog.cpp:33`, Kate
  `kateconfigdialog.cpp:61`) plus embedded `KCModule`s (Dolphin
  `settings/kcm/kcmdolphingeneral.cpp`). New KCMs should be QML (`kcm-module.md`).

HIG: apply newly saved settings immediately where possible; avoid an "Advanced"
page; group by topic with icons per page (distinct icons).
