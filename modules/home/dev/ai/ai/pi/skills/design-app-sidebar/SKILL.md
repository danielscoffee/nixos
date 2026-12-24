---
name: design-app-sidebar
description: Specify the sidebar of a product or dashboard, covering grouping, counts, one optional live widget, and active, hover, collapsed and mobile states. Use when designing or fixing an app sidebar, side nav or workspace navigation. Do not use for a marketing site's menu (use design-site-navigation) or for picking a prebuilt kit (use pick-ui-components).
---

# Design an app sidebar

## Inputs

- Every destination, with how often each role uses it.
- Whether the product has workspaces, projects or nested objects.
- Which numbers users act on, such as unread or failed.
- Existing design tokens and component library.

## Steps

1. List the destinations. Move anything used less than weekly to settings, search or the account menu.
2. Group the rest into 2 to 4 sections by user task, not by team or database table. The first group needs no label.
3. Open `references/patterns.md` and lay out the zones top to bottom: identity and search, primary items, sections, optional widget, account.
4. Add counts only where the number changes what the user does next. A total that never prompts action is noise.
5. Decide on a widget. Allow at most one, and only if it shows data users act on without leaving the page. Otherwise write "none".
6. Nest at most one level inside the sidebar. Deeper trees belong in the page.
7. Define the item states: default, hover, focus, active, disabled. Exactly one item looks active. Do not rely on color alone.
8. Define collapsed (icon rail with tooltips, state remembered) and phone (drawer with focus trap, or a bottom bar for 3 to 5 items).
9. Define overflow: long names, 50 projects, zero projects, loading.

## Output

- **Outline:** zones, sections and items in order, with counts marked.
- **Widget:** which one and the action it supports, or none.
- **State table:** item states plus collapsed and phone.
- **Numbers:** width, row height, icon size, indent.

## Done when

- [ ] 2 to 4 sections, and every item belongs to exactly one.
- [ ] One widget at most, with the action it supports written down.
- [ ] Exactly one active item, distinguishable without color.
- [ ] Collapsed, phone, overflow and empty cases are defined.
- [ ] The sidebar is a `<nav>` with a label, and the active link has `aria-current="page"`.
