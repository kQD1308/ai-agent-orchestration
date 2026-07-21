---
name: frontend-react
description: Implement and review React browser routes, components, hooks, client state, data flows, accessibility, responsive layouts, and tests. Use only when the affected workspace has high-confidence React dependency and code evidence. Load the Vite baseline reference only when its full tool and folder signals match the target repository.
---

# Frontend React

Read `references/react-vite-web-boilerplate.md` only when the affected workspace
matches that baseline. Do not apply Tailwind, shadcn, TanStack, Zustand, Bun, or
folder-layout preferences unless repository evidence confirms them.

## Required Inputs

- Confirmed user-visible outcome and affected route or feature.
- Existing component, styling, state, data, routing, and test conventions.
- Required loading, empty, error, permission, and responsive states.

## MUST Rules

- Preserve the repository's design system, styling approach, and component patterns.
- Keep route, feature, and shared ownership aligned with existing architecture.
- Keep data access, reusable state logic, and rendering separable when the change
  would otherwise create unrelated responsibilities.
- Provide coherent loading, empty, error, success, and disabled states where applicable.
- Preserve accessibility and verify text/layout at affected responsive sizes.
- Add behavior proof for changed state transitions and shared consumer behavior.

## SHOULD Rules

- Reuse existing UI primitives, hooks, clients, and state patterns.
- Keep a changed flow local until multiple consumers justify shared ownership.
- Review a split when a new or substantially changed component approaches 300
  lines or owns routing, data, state, and rendering together.
- Keep generated route or schema files generated rather than manually edited.

## Validation

Discover package manager and scripts from the workspace. Run applicable lint,
type, test, and build checks, plus browser interaction or screenshot proof when
visual behavior changes. State the exact route, states, and viewport coverage.

## Reject When

- A framework or styling preference was introduced without repository evidence.
- Shared UI or state ownership was widened without an approved reuse case.
- Responsive, error, or state-transition behavior changed without credible proof.
- Applicable hard execution rules remain unresolved.

## Output Contract

Report the route or feature surface, folder and file responsibility decision,
applicable rules, interaction proof, and remaining UI or integration risk.
