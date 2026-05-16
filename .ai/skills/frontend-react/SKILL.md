---
name: frontend-react
description: React frontend implementation guidance for Vite, Next.js, and browser-facing UI work. Use when the primary or supporting boundary is a frontend route, page, component tree, shared UI layer, or client-side state/data flow. Especially relevant for stacks using Tailwind CSS, shadcn-style shared components, TanStack Router, TanStack Query, Zustand, and Bun-based frontend workflows.
---

# Frontend React Skill

## When To Use

Use this skill after the architecture step when the selected primary or
supporting skill is frontend-owned.

Read `references/react-vite-web-boilerplate.md` when the repo follows the same
shape as your standard frontend baseline: Vite, Tailwind v4, shadcn-style UI,
TanStack Router, TanStack Query, Zustand, and Bun.

## Stack Signals

- `package.json`
- `vite.config.*`
- `next.config.*`
- `components.json`
- `src/shared/components/ui`
- `@tanstack/react-router`
- `@tanstack/react-query`
- `zustand`

## Planning Focus

- Identify the user-facing workflow affected
- Confirm whether the frontend is the primary boundary or only a supporting boundary
- Confirm whether the route, feature module, or shared UI layer owns the work
- Map the change into the expected folder structure: `routes/`, `features/`, `shared/`, or `styles/`
- Identify state, data-fetching, and layout impact
- Choose the smallest useful UI validation

## Implementation Rules

- Preserve the existing design system and component patterns
- Follow the current repository's primary color system, theme tokens, and visual hierarchy
- Prefer Tailwind CSS utility classes for styling
- Prefer existing shadcn-style primitives before creating new UI building blocks
- Keep route files route-only when the repo uses route/config separation
- Keep feature code inside feature boundaries and shared code inside shared boundaries
- Use the folder layout defined in `references/react-vite-web-boilerplate.md` when the repo follows that baseline
- Keep the changed flow local unless a shared component truly owns the behavior
- Follow existing TanStack Router, TanStack Query, and Zustand patterns when the repo uses them
- If one component or file grows beyond roughly 300 lines, split it into smaller components, hooks, or helpers at the nearest sensible boundary
- Favor user-friendly UX and UI: clear hierarchy, readable spacing, explicit feedback states, and low-friction interaction flow
- Do not introduce a new color direction unless the task explicitly asks for a visual redesign

## Validation Commands

- Run the repo's existing frontend checks such as lint, build, and test
- Prefer Bun commands when the repo uses Bun
- Add a manual UI verification note when visual behavior changed
- Record which screen, route, or user flow the proof actually covers

## Review Checklist

- The target flow works on the changed path
- Text, states, and layout remain coherent
- Shared hooks and components did not introduce indirect regressions
- Styling stays aligned with Tailwind and shadcn conventions
- Color and visual emphasis stay aligned with the repository's existing primary theme
- Large files were split when size or complexity started to hurt readability

## Common Risks

- Breaking state transitions
- Layout regressions on small screens
- Changing behavior indirectly through shared hooks or components
- Adding one-off UI primitives instead of reusing shared components
- Leaving route, feature, or shared files oversized and hard to maintain
- Introducing a new palette or visual style that conflicts with the current product identity

## Required Inputs

- Confirmed task framing and scope
- Primary boundary and supporting boundary, if any
- Known route, component, or feature ownership

## Input Validation Policy

- Do not assume missing UI scope
- Ask when included and excluded behavior are not clear
- Ask before turning a local screen change into shared UI or routing refactor

## Output Contract

Always be able to summarize:

1. Affected Route Or Feature Surface
2. Primary And Supporting Boundaries
3. Folder Structure Decision
4. Validation Coverage
5. Remaining Risks

## Definition Of Done

Mark complete only when:

- The requested UI behavior is implemented within the confirmed scope
- Validation matches the changed frontend surface
- Shared UI conventions were reused where appropriate
- Large files were split when needed for maintainability
- Remaining UI or integration risk is explicit

## Boundary

Do:

- Implement frontend code and UI behavior aligned to existing repo patterns

Do not:

- Expand a local task into cross-app visual churn without approval
- Introduce new UI primitives when existing shared components are sufficient
- Treat local proof as full-system proof when backend or runtime behavior is also involved
