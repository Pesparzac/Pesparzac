# Style guide for creating agent skills

[Contents](../README.md) · [Español](es.md)

Pablo Esparza · v1.1 · 15 December 2026

The first question I ask when sharing a skill is whether it will work outside the conversation in which I created it. To find out, I check what triggers it, which resources it needs and how it responds when one is missing.

## Contents

1. [Purpose and scope](#1-purpose-and-scope)
2. [Skill structure](#2-skill-structure)
3. [Naming conventions](#3-naming-conventions)
4. [Organising a skill](#4-organising-a-skill)
5. [Consistency and conflict resolution](#5-consistency-and-conflict-resolution)
6. [Portability and dependencies](#6-portability-and-dependencies)
7. [Maintenance and validation](#7-maintenance-and-validation)
8. [Checklist](#8-checklist)

## 1. Purpose and scope

This guide defines a common structure for skills developed or adopted within an organisation. Anyone maintaining a skill should be able to understand it, move it to another environment and run it independently of its original author.

Apply these criteria to new skills, substantial extensions, restructuring work and third-party skills before adoption.

Match the structure to the complexity of the task. A short skill written entirely in natural language can live in `SKILL.md`. Separate executable code and independent resources. Move long, specialised or conditional instructions into separate files when doing so improves clarity, maintenance or context use.

### 1.1. General principles

- **Separation of responsibilities.** Give each file a clear role and maintain each rule in one place.
- **Progressive disclosure.** Load only the information the agent needs at each stage.
- **Reliable execution.** Use scripts when automation improves accuracy or repeatability.
- **Self-sufficiency.** Include or declare every required resource and dependency so the skill can run without the creator’s personal context.

### 1.2. Applying the protocol

Imperatives and “must” indicate requirements. “Should” indicates a recommendation and “may” indicates an option. Examples illustrate how to organise a skill. Their names, formats and sequences apply only to the example in question.

The prefixes `ins-`, `tlp-` and `ref-` and the status code `BLOCKED` (`BLOQUEADA` in Spanish) are conventions of this protocol. Keep the prefixes and the status code agreed for an existing integration when changing the language of its output.

## 2. Skill structure

Classify files by their role in the workflow. Include only what the skill needs to run. Avoid empty directories and supporting files with no defined purpose.

```text
skill-name/
├── SKILL.md
├── agents/                 optional platform-specific metadata
├── references/
│   ├── ins-*.md
│   ├── tlp-*.*
│   └── ref-*.md
├── scripts/
│   └── *
└── assets/
    └── *
```

`SKILL.md` is the only required file. The rest of the structure is optional.

| Element | Role | When to use it |
| --- | --- | --- |
| `SKILL.md` | Defines the purpose and directs the workflow. | Always. |
| `references/ins-*` | Supporting operational instructions. | When instructions are long, specialised or conditional. |
| `references/tlp-*` | Templates or logical structures for the agent to consult or complete. | When data or content must follow a particular format. |
| `references/ref-*` | Policies, guides, glossaries, specifications or approved examples. | When the agent needs domain knowledge to make decisions or draft content. |
| `scripts/` | Scripts and other executable code that automate operations. | When automation improves reliability, accuracy or reuse. |
| `assets/` | Materials copied, incorporated or transformed into the output. | When output requires images, fonts, base documents or other materials. |
| `agents/` | Platform-specific interface metadata or invocation policies. | Only when the target platform supports or requires them. |

## 3. Naming conventions

### 3.1. Skill name

Choose a short name that describes the action or outcome.

- Use lowercase letters, digits and hyphens.
- Separate words with hyphens.
- Omit spaces, accents and special characters.
- Avoid generic terms that obscure the purpose of the skill.

To comply with the [Agent Skills specification](https://agentskills.io/specification), match `name` to the directory name. Use 1–64 characters. Avoid consecutive, leading or trailing hyphens.

Examples include `generate-monthly-report`, `classify-documents` and `convert-images`.

### 3.2. File names

Preserve fixed names required by the format, such as `SKILL.md`. For other files, use descriptive, stable lowercase names with hyphens between words. Apply these prefixes within `references/`.

| Prefix | Contents | Example |
| --- | --- | --- |
| `ins-` | Operating instructions | `ins-writing-rules.md` |
| `tlp-` | Reusable template or structure | `tlp-report-data.json` |
| `ref-` | Reference material | `ref-brand-guidelines.md` |

Prefixes supplement the directory classification and cannot replace it.

In `scripts/` and `assets/`, choose names that describe what each file does. Also use `tlp-` in `assets/` for clear cases of output templates, such as `assets/tlp-business-report.docx`.

## 4. Organising a skill

### 4.1. Using SKILL.md to direct the workflow

An agent must be able to understand and run the skill from `SKILL.md`. Include the following elements.

- Frontmatter.
- Purpose and activation conditions.
- Accepted inputs and expected output.
- Main workflow.
- Essential decisions, constraints and checks.
- Links to supporting resources and instructions on when to use them.

For Agent Skills, include `name` and `description` in the YAML frontmatter. The description must contain 1–1024 characters. Add any fields required by the target platform. For other formats, check the applicable requirements.

```yaml
---
name: generate-meeting-report
description: Generate structured reports from notes or transcripts. Use when asked to produce a formal record of a meeting.
---
```

Describe both the capability and the circumstances that call for it. Some platforms use this field to decide whether to load the skill.

Keep `SKILL.md` as short as the task allows. Keep a single compact natural-language workflow together. When moving content into another file, link to it and state the stage or condition for reading or running it.

Keep complete scripts, base64 images, long templates, detailed documentation and large examples out of `SKILL.md`. You may include minimal snippets to explain a call or structure.

In a modular skill, `SKILL.md` selects the execution path, orders the stages, accepts results and decides whether to continue, retry or stop. Each module must return control to the orchestrator when it finishes.

For each call, specify the trigger, file path, required inputs, operation and result needed to proceed. If a module supports several modes, specify the mode for each call.

### 4.2. References and progressive disclosure

Use `references/` for material the agent needs to consult when keeping it separate from `SKILL.md` improves clarity or efficiency.

- `ins-*` contains detailed procedures, operating rules, exceptions or checks.
- `tlp-*` contains structures the agent reads, completes or follows as a logical pattern.
- `ref-*` contains domain knowledge that informs decisions without prescribing a procedure.

Avoid duplicating rules or loading every reference by default. Link each resource from `SKILL.md` or another relevant file and state when to read it. Keep reference chains short.

For long references, add a contents list or search terms when these help locate information.

### 4.3. Classifying templates

Classify each file by how the agent uses it. The word “template” alone tells you little about where the file belongs.

| Function | Location | Example |
| --- | --- | --- |
| The agent consults or completes a logical structure. | `references/` | `references/tlp-report-data.json` |
| The agent copies, fills in or transforms the file to produce the deliverable. | `assets/` | `assets/tlp-business-report.docx` |
| The file contains executable code. | `scripts/` | `scripts/generate-report.js` |
| The file only documents a format, model or contract. | `references/` | `references/ref-data-model.md` |

To choose a location, identify what the agent will do with the file.

- If the agent reads it to reason about the task, use `references/`.
- If the agent builds the output from it, use `assets/`.
- If the agent executes it, use `scripts/`.

If a platform or dependency requires a `templates/` directory, keep the relevant templates there and document their use. Avoid maintaining functionally equivalent copies in different directories.

### 4.4. Scripts

Store scripts and other executable code that automate skill operations in `scripts/`. Repetitive, deterministic or error-prone operations are candidates for automation. This does not make every related file a script.

Executable code must meet these requirements.

- Accept explicit inputs and produce predictable outputs.
- Resolve internal resources relative to the skill.
- Run from any working directory.
- Report errors clearly.
- Declare or document dependencies.
- Avoid hidden organisation-specific values.
- Be tested before the skill is distributed.

### 4.5. Assets

Use `assets/` for images, logos, icons, fonts, headers, backgrounds, document templates, starter projects and other resources used directly to build the output.

Keep scripts, agent instructions and contextual documentation out of this directory. Store binary resources separately when possible to avoid embedding them in Markdown or code.

### 4.6. Agents

Reserve `agents/` for platform-specific configuration. Keep functional instructions in the portable entry point, `SKILL.md`.

On supported platforms, you may use `agents/openai.yaml` for interface metadata and invocation policies. Its name identifies the platform that reads the file, irrespective of the particular model. Other environments may require different formats.

### 4.7. Modular example

This skill turns meeting notes or transcripts into either a list of decisions or a full report.

```text
generate-meeting-report/
├── SKILL.md
├── references/
│   ├── ins-extraction.md
│   ├── ins-review.md
│   ├── ref-style.md
│   └── tlp-report-data.json
├── scripts/
│   └── generate-report.js
└── assets/
    ├── tlp-report.docx
    └── logo.png
```

| Stage | Orchestrator instruction | Required result |
| --- | --- | --- |
| Identify the request | Check the source and determine which output the user wants. | Readable source and clear scope. |
| Extract data | Follow `references/ins-extraction.md` and complete a copy of `references/tlp-report-data.json`. | Structured data that can be checked against the source. |
| List decisions | If the user only wants the list, extract the decisions from the structured data and proceed to review. | List of decisions without generating the full report. |
| Produce the full report | Draft the report using `references/ref-style.md` and run `scripts/generate-report.js` with the prepared data. The script uses the files in `assets/`. | Document generated from the output template. |
| Review and close | Follow `references/ins-review.md` in the mode for the requested output. | Output checked against the source and any issues identified. |

To change the logo, update the image asset. To change how the skill identifies decisions, update the extraction module. In either case, check every output that depends on the changed component.

## 5. Consistency and conflict resolution

### 5.1. Authoritative sources

Maintain each rule in the file responsible for applying it. Refer to that file from other components. When several components apply the same criterion, use a shared source or check that the implementations agree.

Distinguish sources that establish facts, procedures that govern how to handle them and resources that define their presentation. Examples, test data and sample values in templates carry no authority.

### 5.2. Resolving contradictions

1. Identify the conflicting requirements, affected files and decision at stake. Check default values in code and templates too.
2. Check the scope, validity and authority of each source. Apply the order of precedence defined for the process. File location and modification date alone cannot establish priority.
3. If precedence resolves the conflict, apply the current rule. Otherwise, pause the affected stage and specify the decision the process owner needs to make.
4. During maintenance, fix the cause in the responsible component and remove obsolete instructions. Record decisions that affect skill behaviour.
5. Retest the affected paths and add a regression case that will detect the same conflict if it returns.

**Example.** The extraction procedure requires an unconfirmed date to remain pending, but the generator inserts the date of execution. Remove that automatic replacement. Test one case with an explicit date and one without. In each case, compare the source, intermediate data and final document.

### 5.3. Execution state and result validity

When a process needs persistent state, use a uniquely identified case record. Define which sections each module may change and verify the destination before accepting its output. Only the orchestrator may update the overall state.

Track execution status separately from the review outcome. A completed review can still reject the output. Define which stage handles corrections, how to verify the fix and how many retries are allowed. Resolve the cause of a blocked operation before retrying it automatically.

When an input or a previously settled decision changes, invalidate dependent results and resume at the earliest affected stage. Retain independent results that remain valid.

## 6. Portability and dependencies

### 6.1. Resources and runtime environment

A corporate skill must include or declare everything it needs to run. Avoid relying on any of the following.

- The creator’s conversations or personal context.
- Absolute local paths or specific working directories.
- Images, colours, templates or conventions that the skill omits.
- Undocumented manual package installations.
- Names or knowledge known only to the original team.

Bundle reusable resources when licensing and confidentiality permit. Document external dependencies that cannot be bundled.

Declare runtime dependencies so the agent can check them before starting. Report a clear error if they are unavailable. Specify versions or constraints when they affect the result. Avoid ad hoc package installation during normal execution.

If a resource essential to the requested output is missing, stop the affected path and return `BLOCKED`. Identify the resource, the stage and what is needed to resume. Never fabricate the resource or silently substitute another.

In section 4.7, a missing `assets/tlp-report.docx` blocks the full report. If the user only wants the list of decisions, proceed to review without requiring the template.

Keep credentials and secrets out of all skill files. Retrieve them through the runtime platform’s secure mechanism.

### 6.2. Compatibility across models and platforms

Write functional instructions that make sense without previous conversations, personal preferences or implicit settings. Use consistent terms for files, fields, states and operations. Define process-specific terms when their meaning affects execution.

Separate functional requirements from platform-specific mechanisms. Identify and check the capabilities each path requires before using them. A missing optional capability must affect only the paths that depend on it.

Run the same test cases on each target model and environment to check activation, module selection, exception handling and acceptance criteria. Allow wording differences that preserve required content, decisions and output structure.

## 7. Maintenance and validation

### 7.1. Updating an existing skill

Preserve the skill’s identity, scope and intended behaviour during restructuring. Document functional changes separately. Before moving or deleting a resource, identify its consumers and update affected paths, calls and dependencies.

Record the distributed version, changes and tests in the organisation’s document or version control system. Keep change history separate from execution instructions.

### 7.2. Pre-release checks

| Check | Acceptance criterion |
| --- | --- |
| Structure | The frontmatter is valid for the target. References resolve and files fulfil their assigned roles. |
| Activation and scope | The skill distinguishes an applicable request from a similar request outside its scope. |
| Execution | Each variant produces the expected output using only the necessary resources. |
| Exceptions | The skill handles missing optional data, missing required input and contradictions as specified. |
| Portability | Running from another directory with spaces in the paths locates resources and preserves originals. |
| Regression | Previously valid cases retain their expected results except for documented functional changes. |
| Final output | Data, structure and presentation have been checked against the sources and output requirements. |

For each test, record the skill version, model, environment, input, expected result, observed result and any issues. Identify outstanding checks. Limit compatibility claims to configurations actually tested.

## 8. Checklist

Complete this checklist before distributing the skill.

### 8.1. Structure and content

- [ ] The name is clear, short and stable.
- [ ] The description defines the function and activation conditions.
- [ ] An agent can understand and run the workflow from `SKILL.md`.
- [ ] The skill is split into files only where separation adds value.
- [ ] Every file and directory serves a purpose.
- [ ] Each file is classified and named according to its role.
- [ ] Duplicates have been removed and conflicts between instructions, templates and code resolved.
- [ ] Each supporting resource has a link and a defined condition for use.

### 8.2. Code and resources

- [ ] Scripts live in `scripts/`, use portable paths and handle relevant errors.
- [ ] Dependencies are declared.
- [ ] Output resources live in `assets/` without unnecessary embedding.
- [ ] The skill includes or declares all required corporate resources.
- [ ] The skill contains no secrets or credentials.

### 8.3. Validation

- [ ] The skill structure is valid for the target platform.
- [ ] The full workflow and scripts have been tested with representative data.
- [ ] Tests cover incomplete inputs and missing optional data where applicable.
- [ ] The content and presentation of the final output have been checked.
- [ ] No temporary or test files remain.
- [ ] The version, tested configurations and known limitations have been recorded.
