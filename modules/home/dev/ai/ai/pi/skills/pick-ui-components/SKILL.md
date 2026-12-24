---
name: pick-ui-components
description: Pick one styled component library for a frontend need after checking stack, license and price. Use when the user asks which UI kit, animated component set, dashboard kit or chart kit to use, or wants ready-made sections for a landing page or AI product. Do not use for behaviour libraries such as toasts, drag and drop, virtualization or state (use pick-ui-library), for visual inspiration (use find-design-references) or for animation engines (use pick-motion-library).
---

# Pick UI components

One library per project, two at the very most. Mixed kits are why interfaces look assembled.

## Inputs

- The need, as a list of concrete components.
- The project path, or its stack if there is no code yet.
- Budget and license limits: commercial, client work, open source.

## Steps

1. Read the project: `package.json`, `components.json`, Tailwind version, React version, existing component folder. Note any kit already in use.
2. If an installed kit covers the need, recommend it and stop.
3. Open `references/libraries.md`, match the need to one row group, and shortlist at most three.
4. Open each candidate's site and confirm that the exact components exist. Do not infer them from the homepage.
5. Check license, price and whether the specific component is free. Read the LICENSE file when the table says "read it". Never sign in or pay.
6. Check fit: framework, Tailwind version, extra dependencies, reduced-motion support, keyboard support.
7. Recommend one, plus one fallback that wins if a named condition changes. Reject the rest in one line each.

Do not install anything until the user agrees.

## Output

- **Pick:** name, URL, license, price for this need, install command from its docs.
- **Covers / does not cover:** the needed components.
- **Fallback:** name, and the condition that would make you switch.
- **Risks:** new dependencies, accessibility gaps, paid parts.

## Done when

- [ ] The stack was read from files, or stated as an assumption.
- [ ] Every needed component is confirmed present or listed as missing.
- [ ] License and price come from the vendor's page or repo, opened in this session.
- [ ] The project ends with at most two component libraries, counting existing ones.
