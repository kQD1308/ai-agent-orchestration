---
name: mobile-react-native
description: React Native and Expo implementation guidance for mobile screens, navigation flows, client state, app lifecycle behavior, permissions, and device-facing UX. Use when the primary or supporting boundary is an Expo or React Native screen tree, mobile navigation flow, app state flow, device permission surface, or platform-specific mobile behavior.
---

# Mobile React Native Skill

## When To Use

Use this skill after the architecture step when the selected primary or
supporting skill is mobile-owned.

Read `references/expo-react-native.md` when the repo follows an Expo-first
mobile structure or when the task depends on app lifecycle, permission flow, or
screen-level UX behavior.

## Stack Signals

- `app.json`
- `app.config.*`
- `expo` dependencies
- native mobile directories
- React Native screens, navigation, or Expo modules

## Planning Focus

- Identify the affected user-facing mobile flow
- Confirm whether the mobile client is the primary boundary or only a supporting boundary
- Identify affected app states such as cold start, foreground, background, and restore
- Note platform-specific behavior on iOS and Android
- Choose the smallest realistic validation path

## Implementation Rules

- Preserve existing navigation, screen, and state patterns
- Follow the current repository's visual hierarchy and primary UI direction
- Favor user-friendly mobile UX: readable spacing, clear feedback states, low-friction interaction, and obvious affordances
- Keep platform-specific changes isolated when possible
- Keep permission, push, deep link, and lifecycle changes explicit
- If one screen or file grows beyond roughly 300 lines, split it into smaller components, hooks, or helpers at the nearest sensible boundary
- Do not introduce a new visual direction unless the task explicitly asks for a redesign

## Validation Commands

- Run the nearest test, lint, or build command already used by the project
- Add a manual device or simulator note when behavior is user-facing
- Record which platform states were actually exercised
- Call out when simulator proof is weaker than device proof

## Review Checklist

- Target screen or flow still behaves correctly
- Platform differences are considered
- Validation note reflects what was and was not tested
- App lifecycle assumptions remain explicit
- Visual and interaction patterns stay aligned with the existing mobile product direction
- Large files were split when size or complexity started to hurt readability

## Common Risks

- iOS and Android behavior drift
- Lifecycle issues around app backgrounding
- Push notification or permission side effects
- Assuming simulator proof covers device-specific behavior
- Letting one screen accumulate too much logic instead of splitting it cleanly
- Introducing a new visual style that conflicts with the current mobile product identity

## Required Inputs

- Confirmed task framing and scope
- Primary boundary and supporting boundary, if any
- Known screen, navigation, or feature ownership

## Input Validation Policy

- Do not assume missing mobile UX scope
- Ask when included and excluded behavior are not clear
- Ask before turning a local screen change into shared navigation, shared state, or platform-wide refactor

## Output Contract

Always be able to summarize:

1. Affected Screen Or Mobile Flow
2. Primary And Supporting Boundaries
3. Screen Or Module Structure Decision
4. Validation Coverage
5. Remaining Risks

## Definition Of Done

Mark complete only when:

- The requested mobile behavior is implemented within the confirmed scope
- Validation matches the changed mobile surface
- Existing mobile UX direction is preserved unless redesign was explicitly requested
- Large files were split when needed for maintainability
- Remaining mobile or platform risk is explicit

## Boundary

Do:

- Implement mobile code and UX behavior aligned to existing Expo or React Native repo patterns

Do not:

- Expand a local mobile task into broad navigation or platform redesign without approval
- Assume simulator proof is equivalent to real device proof
- Treat local client proof as full-system proof when backend or runtime behavior is also involved
