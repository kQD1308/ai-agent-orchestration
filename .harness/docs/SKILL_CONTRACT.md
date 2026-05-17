# Skill Contract

Use this document after the architecture step.

Its purpose is to choose the right specialized skill based on the architecture
output. This is a routing document, not an execution skill.

## Inputs

Before choosing a skill, the agent should already know:

- `Primary Boundary`
- `Likely Stack`
- `Secondary Boundary`, if any

If these fields are still unclear, stay in `clarify-debate` or `analyze`
instead of choosing a specialized skill too early.

## Skill Mapping

Choose the primary skill from the stack or boundary that owns the work.

| Primary Boundary Or Stack | Primary Skill |
| --- | --- |
| Django app, DRF API, backend service, worker, or management command | `backend-drf` |
| Frontend route, page, component, browser UI | `frontend-react` |
| Mobile app, screen, Expo, React Native flow | `mobile-react-native` |
| CI, deployment, Docker, Kubernetes, runtime config | `devops-k8s` |

If the task spans multiple stacks:

- Choose one primary skill from the primary boundary
- Use one supporting skill only when the secondary boundary is truly involved
- Keep execution owned by the primary skill

The agent should choose the skill without asking for confirmation by default.
Only surface or confirm the choice when:

- No suitable skill exists
- More than one skill is equally plausible and would change the implementation direction
- The skill choice would widen scope or change architecture direction

If no matching skill exists for the identified stack:

- Continue with the closest applicable best practice
- Keep the change narrow
- State clearly that no dedicated skill exists yet
