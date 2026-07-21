---
name: mobile-react-native
description: Implement and review Expo and React Native screens, navigation, state, lifecycle, permissions, deep links, notifications, native integrations, and mobile tests. Use only when the affected workspace has high-confidence Expo or React Native dependency and code evidence.
---

# Mobile React Native

Read `references/expo-react-native.md` when Expo or device behavior is part of
the accepted outcome.

## Required Inputs

- Confirmed mobile outcome, screen, navigation, and feature ownership.
- Existing state, styling, navigation, and native integration conventions.
- Affected iOS, Android, lifecycle, permission, and device states.

## MUST Rules

- Preserve repository navigation, screen, styling, and state patterns.
- Keep platform-specific behavior isolated and explicit where feasible.
- Handle relevant permission, denial, lifecycle, deep-link, and failure states.
- Keep navigation wiring, device integration, stable logic, and rendering
  separate when combining them would create unrelated responsibilities.
- State which platforms and device states were actually exercised.

## SHOULD Rules

- Reuse established mobile components, hooks, and native wrappers.
- Review a split when a new or substantially changed screen approaches 300
  lines or owns navigation, device access, data, state, and rendering together.
- Keep iOS and Android behavior aligned where the platform contract permits it.

## Validation

Discover repository commands. Run applicable lint, type, test, and build checks,
then exercise the changed flow on the relevant simulator or device. Simulator
proof must not be reported as device proof.

## Reject When

- A permission, lifecycle, notification, deep-link, or device-only path changed
  without matching state and platform evidence.
- A local screen change widened shared navigation or global state without approval.
- Applicable hard execution rules remain unresolved.

## Output Contract

Report the mobile flow, module responsibilities, platform coverage, applicable
rules, proof boundary, and remaining device or integration risk.
