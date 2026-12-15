# LLM protocols

These are the protocols I use to give AI agents a clear task, define which decisions need human approval and check the results. They cover three areas of my work — creating reusable agent skills, managing software releases and building applications on WordPress.

Each guide is available in English and Spanish. Choose the guide that matches the decision you need to make, then give the agent that file and the relevant project materials.

## Agent skills

Use this guide when writing a new skill, reorganising an existing one or reviewing a third-party skill before adopting it.

| Protocol | What it covers | Version | Read |
| --- | --- | --- | --- |
| **Skill creation and review** | Activation criteria, `SKILL.md` structure, naming conventions, scripts, references, assets, dependencies and validation | 1.1 | [English](skill-creation/en.md) · [Spanish](skill-creation/es.md) |

A useful first check is whether the agent can distinguish a request the skill should handle from a similar one outside its scope. The guide also covers conflicting instructions, missing resources and how to retest affected workflows after a change.

## Product specifications and release planning

These two manuals work together across technology stacks. Start with the specification to decide what belongs in the release. Once the scope is approved, use the planning manual to turn it into work the agent can carry out and verify.

| Protocol | What it covers | Version | Read |
| --- | --- | --- | --- |
| **Product specification and evolution** | Backlog intake, duplicate detection, size, risk, priority, scope exclusions and acceptance criteria | 1.1 | [English](ai-assisted-development/product-specification/en.md) · [Spanish](ai-assisted-development/product-specification/es.md) |
| **Development planning** | Work blocks, time and credit estimates, approval, blockers, test checkpoints, rollback and release closure | 1.2 | [English](ai-assisted-development/development-planning/en.md) · [Spanish](ai-assisted-development/development-planning/es.md) |

The specification template links each change to a backlog ID. The plan carries those IDs into implementation so the release note can show what shipped, what changed and what remains open.

## WordPress applications

Use these guides to assess whether WordPress fits a project, prepare a prototype or review a plugin for release. If you already have a working plugin, you can start with the third guide.

| Protocol | What it covers | Version | Read |
| --- | --- | --- | --- |
| **Architecture and deployment** | Platform selection, WordPress and Laravel trade-offs, dedicated SQL tables, access control, performance measurement and recovery | 2.0 | [English](ai-assisted-development/wordpress-architecture/en.md) · [Spanish](ai-assisted-development/wordpress-architecture/es.md) |
| **HTML prototypes** | Self-contained HTML, asynchronous storage, simulated users, scoped styles and a handover specification for the plugin | 2.1 | [English](ai-assisted-development/html-prototypes/en.md) · [Spanish](ai-assisted-development/html-prototypes/es.md) |
| **Plugin development** | Database migrations, permissions, REST endpoints, concurrent edits, audit history, packaging and release tests | 2.1 | [English](ai-assisted-development/wordpress-plugins/en.md) · [Spanish](ai-assisted-development/wordpress-plugins/es.md) |

The prototype’s `APP-SPEC` records collections, roles and permissions. During conversion, use it to check that the plugin enforces the same rules on the server.

[Browse the five AI-assisted development guides](ai-assisted-development/README.md)

## Example requests

### Review a skill

> Review the attached skill against the skill creation guide. Give one request that should activate it and one similar request that should fall outside its scope. For each issue, cite the affected file and the relevant rule. Identify any checks you could not run.

### Prepare a release

> Use the product specification manual to turn the selected backlog items into a draft specification. Preserve their IDs, write a verifiable acceptance criterion for each change and flag decisions that still need my input. Keep unselected items out of scope.

### Assess a prototype before conversion

> Compare the attached HTML prototype with the prototype and plugin guides. Identify which interface components can be reused, which browser operations need REST endpoints and which permissions the server must enforce. List any missing information in APP-SPEC before writing code.
