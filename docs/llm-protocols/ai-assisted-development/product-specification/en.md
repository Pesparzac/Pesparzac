# Manual for drawing up product specification and evolution documents

[Contents](../README.md) · [Español](es.md)

Pablo Esparza · v1.1 · 20 October 2026

A code review can generate more proposals than will fit into one release. I keep the backlog separate so that each change has a reason, someone responsible for the decision and an outcome we can verify.

See also the [development planning manual](../development-planning/en.md).

## 1. Purpose and scope

This manual defines how to draw up a release specification and how a product evolves between releases, so that each release stays within scope, under control and well organised.

It applies to medium-sized and large products. During development and in subsequent code reviews, numerous issues arise (errors, requests, improvements, regulatory notices) that do not always need addressing, or at least need not take priority or feature in the current release. This manual helps keep control of what goes into each release. Specific, relevant items are recorded in a backlog, the development lead decides which to take forward and the rest wait without being lost. Generic or hypothetical recommendations do not automatically become tasks.

**What it covers.** The specification, including how items are recorded in the product backlog, how the selection for a release is made, how to manage what is left out and how to finalise the document.

**What it leaves out.** Planning and implementation, including the development plan, testing, decisions on the database, roles and rollback, and closing the release. The development planning manual covers all of these. The specification says what is to be done and why. The plan says how, with which tests and at what cost. Read the two manuals together.

## 2. Product evolution cycle

Each release goes through four steps. Anything unresolved remains in the product backlog.

```
Backlog ──screening──▶ Specification ──▶ Plan ──▶ Implementation ──▶ Closure
   ▲                                                     │              │
   ├────────────────── new items ────────────────────────┘              │
   └────────────────── unresolved items ────────────────────────────────┘
```

1. **Specification.** With Claude’s help, the development lead screens the product backlog (section 5) and decides what goes into the release. The lead draws up the document with the selected items and finalises it (section 9).
2. **Plan.** Claude Code compares the specification with the product in the repository and draws up a tailored development plan covering tests, database, roles and rollback. The development lead approves the plan. No other approval step is needed.
3. **Implementation.** Claude Code implements the plan in blocks and reports specific findings in the format set out in the development planning manual. Non-blocking notices allow work to continue. Blocking notices require work to stop pending a decision (section 8).
4. **Closure.** Close the release briefly, recording deviations from the specification. Move implemented items to the Implemented sheet of the backlog with their release version. Unresolved items stay in the backlog.

## 3. Structure of the specification document

The specification for each release is a single document with two parts, in this order.

1. **Approach and working rules.** Current state of the product, starting version, inclusion rules and conditions the plan must meet.
2. **Release changes.** A table of backlog items the development lead has selected, each with its own record and a verifiable outcome (section 7). Item numbers (No.) run consecutively across releases and are never reused.

**What it omits.** The specification does not prescribe tests, database, roles or rollback. The development plan defines them on the basis of the specification. Nor does it carry tasks forward. Items left out remain in the product backlog (section 5), a separate workbook whose contents are not copied into the specification.

The template is in Appendix A.

## 4. Rules for inclusion

Only items explicitly selected by the development lead go into a release. Everything else stays in the backlog.

- Neither Claude nor Claude Code adds items on its own initiative, however well argued or even if they come from a review report.
- The development lead manages how development needs are introduced and their order of priority.
- Valid items left out are not lost. They remain in the backlog with their classification (section 6). A generic suggestion need not become a backlog item.
- Decisions from previous releases stand unless the development lead instructs otherwise.
- Specific findings during planning or implementation follow the format and criteria in the development planning manual (section 6). No independent additions are allowed. A substantiated blocker stops work until an explicit decision is made. Generic recommendations generate neither notices nor tasks.

## 5. The product backlog

The backlog is the living record of everything outstanding on a product. Each product has one Excel workbook, separate from the specification, created from the same template for all products and stored in the product folder in the repository. The development lead manages it. Anyone may record an item, but only the lead decides which items go into a release. The specification takes the backlog as its starting point without copying or carrying it forward.

**Workbook structure**

- **Sheets.** *In progress* (all open items), *Implemented* (with the version in which they were implemented) and *Rejected* (with the reason). There are also *Summary* (dashboard) and *Lists* (allowed values and definitions).
- **ID.** Each item has a stable identifier with the product prefix (for example, ABC-0001). It neither changes nor gets reused when an item moves between sheets.
- **Fields.** Title, description, type, source, priority, risk, size, status, date raised, planned version, awaiting input from and notes.
- **Type.** Bug, Request, Technical improvement, Functional improvement or Compliance (section 7).
- **Source.** User, Review report, Validation, Development or Own initiative. Record precisely where the idea came from in Notes.
- **Status.** New, Classified, In specification, In development or Deferred.
- **Awaiting input from.** Who needs to contribute before work can proceed — the department using the product, the technical team, the data protection officer (DPO), Claude Code or someone else. This shows what awaits validation and from whom.

**What feeds into it**

- User requests and needs introduced by the development lead.
- Outstanding items carried over from earlier releases and decisions still open.
- Specific, relevant findings from review reports (for example, validation or code clean-up), after filtering out generic recommendations and duplicates.
- Deviations from the previous specification.
- Tests that were not run.
- Findings from scans and notes describing a specific, actionable problem or improvement.
- Specific Compliance items, including data protection, that pass the filter in section 8.
- Deferred new functionality.
- Items arising during implementation that are left out of the release.

**Screening new entries.** Before opening a new entry, check that it describes an identifiable request, problem or improvement with an expected effect or outcome, is relevant to the product and is not already in the workbook. Reports from Claude, Claude Code or auditors supply candidates. They should never be imported wholesale as task lists. A generic good practice recommendation, a more cautious alternative with no identified problem or an abstract suspicion is insufficient on its own. If a valid item duplicates an existing one, update the existing entry. Actual security incidents must also be reported through their dedicated procedure. A backlog entry alone is insufficient.

**Keeping it up to date**

- Classify each item by type, priority, risk and size (section 6). The development lead sets the priority.
- Status progresses from New to Classified, then In specification (the development lead selects it during screening for the forthcoming release and records its planned version) and In development (when it enters the release plan). Deferred marks items the development lead has seen and deliberately postponed.
- At closure, move implemented items to Implemented with their version and rejected items to Rejected with the reason, to avoid reopening them inadvertently. Unresolved items stay in In progress with the same ID.
- Use Awaiting input from to mark anything waiting on another person or department.
- Each release change record (section 7) cites the backlog item’s ID.

**If it becomes unmanageable.** The Summary sheet shows open items by status, type and priority. Before devoting development time to reducing the backlog, check for duplicates, obsolete items and recommendations that fail the entry criteria. If a substantial amount of relevant work remains, the lead decides whether to set aside a release to address it.

## 6. Classifying items

Every backlog item and change record has three independent ratings — size, risk and priority. The classification informs the decision without determining it.

| Rating | What it measures | Scale |
| --- | --- | --- |
| Size | How much work is involved | **S** — a localised change (some text, a rule, a validation check). **M** — affects a screen or workflow. **L** — affects several screens, an entire workflow or requires work on data |
| Risk | How much it affects the rest of the code and whether it could cause problems | **Low** — isolated and easy to test. **Medium** — touches code or rules shared by several workflows. **High** — touches stored data, permissions, security or external integrations |
| Priority | How important it is to resolve | **High** — prevents users from working or may damage data. **Medium** — a workaround exists at a cost to the user. **Low** — improvement or clean-up |

Record it on one line, for example ‘M · Medium · High’. The development lead sets the priority. The scales are indicative. The development plan refines them with actual costs when comparing the specification with the product. **High risk and high priority do not in themselves mean a blocking notice.** The obligation to stop development is determined solely by the criteria in the development planning manual (section 6).

## 7. Record for each change

Each release change occupies one row in the changes table, with the following fields. Copy type, source, size, risk and priority from the backlog. Keep the text brief. The specification states the expected outcome without prescribing how to implement it or which technical tests to run. Those belong in the plan.

| Field | Contents |
| --- | --- |
| No. | Consecutive number continuing from the previous release, never reused |
| Backlog ID | Item identifier in the backlog (for example, ABC-0012), so it can be located at closure |
| Type | **Bug** — the product behaves differently from the specification. **Request** — a new capability currently missing that someone needs for work. **Technical improvement** — back end, performance, code clean-up, outstanding tests. **Functional improvement** — changes or improves something that already exists without adding a new capability. **Compliance** — regulatory requirement or notice, including data protection (section 8) |
| What changes | Brief description of the change |
| Problem solved | What currently fails or is missing |
| Acceptance criterion | A brief, verifiable condition for considering the change complete. Use several if needed, without describing technical tests |
| Out of scope (if applicable) | Related behaviour that must remain unchanged, only where there is a real risk of misinterpretation |
| Source | Backlog source (User, Review report, Validation, Development or Own initiative) and, if necessary, the specific report, note or test it came from |
| Size · Risk · Priority | Classification from section 6 |
| Outstanding clarification | Only if the behaviour or implementation needs clarification. Otherwise leave blank |

## 8. Compliance, including data protection

Processing personal data is an ordinary part of many products and **does not in itself constitute a Compliance finding**. Claude and Claude Code must distinguish verified facts, reasonable doubts and precautionary recommendations without automatically assigning maximum severity to any access to or processing of data. Regulatory severity and whether an item blocks development are separate matters.

- **General observation or recommendation without an identified problem.** Generates neither a notice nor a backlog entry. This includes generic minimisation advice, more restrictive design alternatives and abstract hypotheses of non-compliance. Items already dealt with are not recorded again either.
- **Specific non-blocking item.** Briefly set out reasonable doubts about lawful basis, the need for access, recipients or regulatory interpretation, distinguishing what is known from what remains to be determined. Record an item once in the backlog only if relevant, actionable and not duplicated. It does not halt planning or implementation, add requirements or code, or prompt the agent to consult the DPO independently. The lead decides whether and when to investigate.
- **Blocker.** Requires specific technical evidence of exposure or unauthorised access, damage to information or another critical obstacle making it unsafe or impracticable to continue, under section 6 of the development planning manual v1.2. Claude Code must state what is observed or reproduced, where, whom it affects and why continuing would perpetuate or cause the problem. It then stops planning or development and awaits an explicit decision before resuming.

The presence of personal data, lack of consent where another lawful basis might exist, doubt over whether a team should access a particular item of data or insufficient information to judge the matter are insufficient grounds for declaring a blocker. **Uncertainty does not automatically become an incident or a blocker.** Equally, merely deferring an item where a blocker has been substantiated does not authorise continuation.

The development lead decides whether to include, defer or reject a Compliance item and seeks advice from the DPO or others when necessary. No agent decision supersedes applicable legal obligations. **If an actual production incident is identified, report it through the appropriate incident procedure**, without waiting for the next release or treating it solely as a backlog task. Previous release decisions stand unless the lead explicitly changes them.

## 9. Finalising the specification

Before the document is finalised, the backlog is screened and the development lead decides which items to take forward.

1. Review open backlog items (In progress sheet) with their classification. Reopen Deferred items only if there are new developments, a relevant dependency or a decision by the lead. Exclude generic recommendations that failed the entry criteria.
2. The development lead selects items by priority or because their size and risk fit. Set selected items to In specification with their planned version and add their records to the changes table. Everything else stays in the backlog.
3. Review the whole selection, including acceptance criteria and exclusions where applicable. If the combined sizes and risks cast doubt on whether the release remains manageable, reduce scope before finalising and restore the previous status of the items removed.
4. Finalise the document. The development lead takes it to Claude Code to draw up the development plan.

## 10. Relationship with the plan and `CLAUDE.md`

Once finalised, the specification is a supporting document. Each release’s development plan is its main source of tasks.

- Claude Code compares the specification with the product in the repository and draws up a tailored plan, taking what it needs from the specification.
- During implementation it works from the plan and consults the specification only when needed for support.
- `CLAUDE.md` ensures that no more time than necessary is spent reading documentation irrelevant to the task. The backlog is a separate workbook and is not read in full for implementation. Claude Code works from the plan.
- `CLAUDE.md` also summarises the rules Claude Code must bear in mind in every session. Nothing is included without the lead’s decision (section 4). Generic recommendations generate no tasks. Findings are never duplicated. Specific non-blocking notices are handled without extending the release or stopping work. Substantiated blockers require work to stop until an explicit decision is made. For Compliance, section 8 applies, in line with the development planning manual v1.2.

## Appendix A. Specification document template

Outline for starting a release specification. The document has two parts. Outstanding tasks stay in the product backlog without being copied across.

```markdown
# Specification <product> <version>

<date> · <author>

## 1. Approach and working rules
Current state of the product. Starting version.
Rules for inclusion. Conditions for the plan.
Starting backlog: <workbook and screening date>.

## 2. Release changes
| No. | Backlog ID | Type | What changes | Problem solved | Acceptance criterion | Out of scope (if applicable) | Source | Size · Risk · Priority | Outstanding clarification |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
```
