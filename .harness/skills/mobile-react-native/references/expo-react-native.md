# Expo And React Native Reference

Use this reference when the target repo follows an Expo-first or React Native
mobile structure.

## Mobile UX Rules

- Keep mobile flows easy to scan and easy to tap
- Prefer clear hierarchy, readable spacing, and explicit success, loading, empty, and error states
- Keep visual direction aligned to the repo's current primary color system and tokens
- Do not introduce a new style direction unless the task explicitly asks for redesign

## Screen Maintainability Rules

- Review responsibilities, dependencies, and testability when a new or
  substantially changed screen approaches 300 lines; split when extraction
  creates clearer ownership
- Keep navigation wiring separate from heavy screen logic when possible
- Keep device or platform-specific helpers isolated instead of mixing them through the whole screen

## Platform Behavior Rules

- Treat iOS and Android as similar but not identical
- Keep permission, push, deep link, and lifecycle behavior explicit
- Call out when local simulator verification does not cover device-only behavior

## Validation Examples

- Lint or type/build validation for changed mobile code
- Simulator walkthrough for changed flow
- Device note when permissions, notifications, camera, storage, or lifecycle behavior is involved
