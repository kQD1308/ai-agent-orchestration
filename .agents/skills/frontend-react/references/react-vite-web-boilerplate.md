# React Vite Web Boilerplate Reference

Use this reference only when repository evidence confirms the complete baseline
below. It is a conditional variant, not the default for every React project.

## Stack Baseline

- Package manager: Bun
- Frontend: React 19 + TypeScript + Vite
- Router: TanStack Router
- Data layer: TanStack Query
- State: Zustand
- Styling: Tailwind CSS v4
- UI primitives: shadcn-style shared components
- Testing: Vitest, Testing Library, Playwright
- Lint and format: ESLint + Prettier

## Structure Rules

Use this structure:

```txt
src/
  main.tsx
  routeTree.gen.ts

  routes/
    __root.tsx
    _authenticated.tsx
    login.tsx
    _authenticated/
      dashboard/
        index.tsx
      users/
        index.tsx
      profile/
        index.tsx

  features/
    auth/
      api/
      hooks/
      stores/
      types/
      components/
    profile/
      api/
      hooks/
      stores/
      types/
      components/
    users/
      api/
      hooks/
      stores/
      types/
      components/

  shared/
    api/
      axiosClient.ts
      apiClient.ts
      queryClient.ts
    components/
      ui/
      layout/
    stores/
    lib/
      utils.ts
    i18n/
    types/

  styles/
    globals.css

  test/
    test-utils.tsx
```

Apply these rules:

- Keep route files in `src/routes/`
- Keep route files route-only: route config, loaders, actions, and search validation
- Keep feature code in `src/features/<feature>/`
- Keep shared code in `src/shared/`
- Keep shared UI primitives in `src/shared/components/ui`
- Keep app-specific composed components in feature folders

## UI Rules

- Reuse existing shared UI primitives before creating new ones
- Prefer Tailwind utility classes and `cn` composition
- Keep tokens and global styling in `src/styles/globals.css`
- Prefer shadcn-style primitives for cards, inputs, dialogs, toasts, and form wrappers
- Keep color usage aligned with the existing theme tokens and primary color direction already defined by the repo
- Prefer UX that is easy to scan and operate: clear hierarchy, readable spacing, explicit empty/loading/error states, and straightforward interaction flow

## Naming Rules

- Use `kebab-case`
- Use domain-first names
- Examples:
  - `auth-api.ts`
  - `get-me.ts`
  - `use-login.ts`

## Validation Commands

- `bun run lint`
- `bun run format:check`
- `bunx tsc -b --pretty false`
- `bun run test`
- `bun run build`

## Maintainability Trigger

- When a new or substantially changed component, route, or feature file
  approaches 300 lines, review its responsibilities, dependencies, and
  testability. Split only when extraction creates clearer ownership; record a
  reason when a cohesive file remains large.
