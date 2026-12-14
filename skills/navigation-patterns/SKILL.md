---
name: kde-navigation-patterns
description: Choose among PageStack, NavigationTabBar, GlobalDrawer, tab bars, sidebars, tool views and menus for a KDE app. Use when deciding how users move around an app or restructuring top-level navigation.
---

# Navigation decision

```
Linear step-by-step flow? ........ pageStack push/pop + back/breadcrumbs   (components/page.md)
<= 5 equal top-level views? ...... Kirigami.NavigationTabBar               (components/navigation-tab-bar.md)
> 5 destinations / hierarchy? .... Kirigami.GlobalDrawer (modal:false wide) (components/global-drawer.md)
Documents the user opens/closes? . mutable tabs: QQC2.TabBar, reorderable, close buttons
Dense desktop tool with many cmds? Widgets: menubar + toolbar + docks      (components/kxmlgui-window.md)
Master-detail (chat, mail)? ...... PageRow columns, SingleColumn on narrow (NeoChat, KClock)
Settings? ........................ ConfigurationView / KConfigDialog       (skills/preferences-ui)
```

## Rules (HIG layout-and-nav)

- The view shown at launch is the first navigation item.
- Do not push navigation labels into the hamburger menu; menus hold commands.
- Hamburger menu <= ~15 curated items; else a real menubar. Contents static, disabled
  not hidden.
- Contextual tool views (info panel, preview) trail content and do not replace the
  global navigation; exception: navigation that is itself contextual (thumbnails of the
  open document; Okular/Gwenview tabbed sidebar).
- Secondary toolbar under the main toolbar for view-specific tools (Elisa, Okular annotations).
- Tabs: show bar only when >= 2 tabs; max ~4-5 on desktop; standard keyboard
  switching.
- Breadcrumb navigation in `globalToolBar` for deep stacks.

## Real structures

| App | Structure |
|-----|-----------|
| KClock | PagePool + sidebar (wide) / NavigationTabBar footer (narrow) |
| Itinerary | GlobalDrawer (isMenu on desktop) + ContextDrawer + NavigationBar |
| NeoChat | PageRow columns (rooms | room | room drawer as contextDrawer) |
| Elisa | Header bar + view selector + playlist drawer; separate mobile layout |
| Dolphin | Places panel dock, split views, tabs, hamburger+menubar |
| Kate | Sidebar tool views via plugins, tabbed documents, hamburger+menubar |
