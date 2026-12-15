# Development planning manual

[Contents](../README.md) · [Español](es.md)

Pablo Esparza · v1.2 · 20 October 2026

An approved specification leaves questions open. How much will each block cost? What can wait and what must stop work? I use the plan to put those decisions in writing before the agent starts coding.

See also the [product specification and evolution manual](../product-specification/en.md).

## 1. Purpose and scope

This manual defines how to plan, implement and close a product release once its specification has been finalised, so that the release stays within scope, has been tested and holds no surprises.

It applies to medium-sized and large products. The development plan is the document Claude Code works from. It translates the specification into blocks of work, tests and checkpoints and is the main source of tasks for the release.

**What it covers.** The development plan and its approval, cost estimates (time and credit usage for each block), implementation in blocks, issues raised during implementation, testing and checkpoints, and closing the release.

**What it leaves out.** The specification, including how items are recorded in the backlog, how the selection is made and how the document is finalised. These are covered in the manual for drawing up product specification and evolution documents. The specification says what is to be done and why. The plan says how, with which tests and at what cost. Read the two manuals together.

## 2. The development plan

Claude Code draws up the plan by comparing the specification with the product in the repository. The development lead approves it (section 3). It is a short, actionable document tailored to each release.

At a minimum, the plan sets out the following.

- **Blocks of work**, in order. Each identifies the changes in the specification it covers (item number and backlog ID), its scope, size, risk and estimated cost.
- **Tests.** What to test in each block and at which checkpoints to run the full suite (section 7).
- **Database.** Changes to the schema and stored data and how to migrate them.
- **Roles and permissions.** Which roles are affected and how to check them.
- **Rollback.** How to reverse the release, including database changes, if something goes wrong after deployment.
- **Cost estimate.** Time and credit usage for each block and the agreed tolerance (section 4).
- **Outstanding input from others.** What needs to be validated by the department using the product, the data protection officer (DPO) or someone else before implementation or deployment.

The plan defines what the specification leaves open (tests, database, roles and rollback). It adds no items outside the specification. If Claude Code finds a discrepancy when comparing it with the product, it reports it using the notice format (section 6) and does not resolve it independently. If the finding is a blocker, planning or development stops until the lead decides how to proceed.

The plan is the main source of tasks. Claude Code works from it, consulting the specification only for support. It does not read the entire backlog to implement the release.

## 3. Approving the plan

Only the development lead approves the plan. No other approval step is needed inside or outside the development team. No agent or report can substitute for the lead’s approval and no block starts without it.

- Claude Code submits the complete plan, highlighting at the outset which parts require a decision or validation by others (the user department, the DPO or others). The development lead decides whether to seek that input before starting or leave it until a checkpoint.
- The development lead may approve the whole plan, approve it with changes or return it. Anything removed from the plan stays in the backlog.
- Claude Code must not expand an approved plan on its own initiative. If a change is needed (a block that will not fit, a new dependency), it is reported using the notice format (section 6) and takes effect when the development lead so decides.
- Decisions from previous releases stand. The plan reverses nothing already implemented unless the development lead instructs otherwise.

## 4. Estimating costs

The plan estimates the cost of each block in time and credits. This is a baseline estimate rather than a firm commitment. It can be revised at specific points during implementation and compared with actual figures to spot overruns early and make decisions in good time, without cutting work short halfway through a block.

| What is estimated | How it is expressed | When it is reviewed |
| --- | --- | --- |
| Time | Expected duration of each block, including its targeted tests, and of each full test run | At the end of each block and at every checkpoint (section 7) |
| Usage | Account credits expected per block and in total | At the end of each block and at every checkpoint |

- Claude Code proposes the estimate in the plan and the development lead approves it along with the plan (section 3). The lead also sets the tolerance at this point, meaning the deviation allowed before a notice is required.
- At each checkpoint Claude Code re-estimates the remaining work in the light of actual expenditure and compares it with the original estimate in one line covering expenditure to date, forecast for the remaining work and overall deviation.
- A revised estimate within tolerance is recorded and requires no decision. Outside tolerance, Claude Code issues a notice in the format in section 6. The development lead decides whether to continue, reduce scope (returning the items removed to the backlog) or defer a block.
- The original estimate is never overwritten. Keep it alongside the revised estimates to compare it with actual costs at closure and refine estimates for subsequent releases.
- Exceeding tolerance without warning is a failure of the process, not of the product.

## 5. Implementation in blocks

Claude Code implements the blocks in the order set out in the plan. Each block is closed in full before the next begins.

- A block ends when its changes are complete and its targeted tests pass (section 7). Ordinary failures in that block’s tests are fixed within its scope. If a blocker is identified, development stops and a notice is issued (section 6). It must never be carried silently into the next block.
- The release stays within scope. Only the approved plan is implemented. Anything that comes up is reported (section 6) and requires a decision by the development lead before inclusion.
- The release is deployed once, in full. There are no interim mini-deployments or separate tracks for urgent needs. Urgent items go into the backlog and the development lead decides whether to change the current release or include them in the next one. For blockers, the immediate stop in section 6 takes precedence.
- Nothing implemented in previous releases is reversed without an explicit decision by the development lead.
- Database and role changes follow the plan and their rollback is tested before deployment.

## 6. Notices during planning and implementation

Anything that comes up during planning or implementation (an error, a dependency, an obvious improvement, a risk) is reported to the development lead once it constitutes a specific, actionable item. Claude Code neither resolves it independently nor extends the plan without authorisation. Before issuing a notice it checks whether the item has already been recorded and distinguishes between **non-blocking** and **blocking** notices.

**Non-blocking notice.** An optional improvement, a recommendation, a question about behaviour or a problem that does not require the planned work to stop. Record it in the backlog if it is specific, relevant and not duplicated. Claude Code continues with the plan without incorporating it. High priority or high risk in the backlog does not in itself make an item a blocker.

**Blocking notice.** A defect or incident supported by specific facts that makes it unsafe or impracticable to continue executing the plan without a prior decision. It is a blocker when at least one of the following situations is confirmed.

- **Exposure or unauthorised access.** There is evidence that protected data, functions or credentials are accessible to unauthorised people, or that the planned changes will reproducibly allow such access once deployed.
- **Damage to information.** Loss, alteration or corruption of data has occurred, or a planned operation will demonstrably cause it, beyond what the plan and its recovery measures can control.
- **Critical technical obstacle.** A planned critical operation cannot safely be continued or verified (for example, a data migration with no reliable means of recovery).

**The following do not in themselves constitute blockers** — processing personal data, the abstract possibility of non-compliance, lack of consent where another lawful basis may exist, a recommendation to minimise data, uncertainty over whether a role should see a particular item of data or a more restrictive design alternative. Insufficient information to assess these points does not automatically make a notice blocking either. Explain them as questions or recommendations, assigning proportionate severity, and handle them without stopping development. Escalate only when there is sufficient evidence of one of the situations above. Describing the risk as ‘serious’ or ‘critical’ is insufficient.

**To justify a blocker, Claude Code must state what behaviour has been observed or reproduced, where it occurs, whom it affects and why continuing would cause or perpetuate the problem.** If it cannot identify these elements, it must not declare a blocker on hypotheses alone. Section 8 applies this criterion to Compliance.

**On issuing a blocking notice, Claude Code immediately stops development of the release.** It does not continue the current block, start another or deploy. It reports the reason and the evidence and does not fix the problem on its own initiative. In the event of an actual production incident it also reports a security incident to trigger the appropriate procedure. A backlog task cannot replace that procedure.

Each notice takes a few lines and contains the following fields.

| Field | Contents |
| --- | --- |
| Issue raised | The need or problem in one or two sentences |
| Expected outcome | What would be resolved by addressing it |
| Size · Risk · Priority | Classification in the product specification and evolution manual (section 6) |
| Effect on the plan | Blocks affected and impact on the cost estimate (section 4) |
| Type | Bug, Request, Technical improvement, Functional improvement or Compliance |
| Status | Blocking or Non-blocking. For a blocker, specific evidence and the reason for stopping |

The development lead chooses one of three outcomes.

1. **Include in the release.** Adjust the plan and approve the change (section 3).
2. **Add to the backlog.** Record the source as Development and include the classification for screening in a later release.
3. **Reject**, giving the reason.

For **non-blocking** notices, pending a decision, the notice remains on record where appropriate and development continues. For **blocking** notices, a decision is required before work resumes. The lead specifies whether to fix the problem in this release, suspend work or continue because the cause has been ruled out or sufficiently contained. Deferring or dismissing the notice does not in itself authorise continuation if the cause persists. The decision and authorisation to resume are documented in the notice.

Compliance notices, including data protection, are also subject to section 8.

## 7. Tests and checkpoints

Testing is split into two levels to avoid paying for a full suite every time something changes.

| Level | What it covers | When to run it |
| --- | --- | --- |
| Targeted tests | The area touched by the block, plus tests protecting whatever it could break | At the end of each block |
| Full suite | All product tests. A run can take anything from tens of minutes to over an hour | Only at the checkpoints in the plan |

- **No full suite is run at the start.** The starting point is the result of the previous release’s final suite, recorded in its release note (section 9). Only targeted tests run in the first blocks.
- The plan sets the checkpoints, each after a specific block, and the expected duration of each suite. The final checkpoint immediately before deployment is mandatory. Add interim ones only after high-risk blocks or those affecting stored data, roles or permissions. For example, a six-block release might have a checkpoint after the riskiest block and another after the sixth, before deployment.
- Measure each suite’s duration as it runs and record it in the plan to refine cost estimates for subsequent releases (section 4).
- At each checkpoint Claude Code reports in a few lines what ran, what failed, what could not be run and how the figures compare with the cost estimate.
- Ordinary failures affecting the block are fixed within its scope. If a failure constitutes a blocker, development stops and a decision is requested before continuing (section 6).
- An unrun test never counts as a pass. Record it as outstanding in the release note and backlog. If it prevents verification of a critical aspect of security, data or release functionality, treat it as a blocking notice (section 6).

## 8. Compliance, including data protection

Processing personal data is part of the normal operation of many products and **is not in itself a Compliance finding**. Claude Code must not automatically turn precautionary recommendations, hypothetical breaches or doubts about the appropriateness of access into new requirements. Identifying a problem requires pinpointing the specific behaviour and its possible effect, distinguishing verified facts from hypotheses.

- **General observation or recommendation with no identified problem.** Do not open a notice or backlog entry merely because personal data exists, more restrictive alternatives are available or general good practice is recommended. Do not duplicate recorded items either.
- **Specific non-blocking item.** If there is reasonable doubt about lawful basis, the need for access, minimisation or regulatory interpretation, report it briefly with context and proportionate severity. Record it once in the backlog when actionable. Claude Code continues with the plan without introducing code, additional controls or new requirements, or independently seeking advice from the DPO. The lead decides whether and when to investigate.
- **Blocker.** Stop only if there is technical evidence of exposure or unauthorised access, damage to information or another critical obstacle under section 6. Examples include an unauthorised user being able to retrieve other people’s private data via a reproducible route, or a planned feature that will publish private information beyond its authorised audience. In that case stop development and report the evidence so the lead can decide before work resumes.

**Regulatory severity and the obligation to stop development are separate matters.** A possible breach may warrant analysis or consultation with the DPO without constituting a technical blocker. Equally, the absence of a regulatory decision is no proof of unauthorised access. When uncertain, Claude Code states what it does not know, avoids categorical statements and does not turn uncertainty into a serious incident.

The development lead decides whether to include, defer or reject Compliance items, seeking advice from the DPO or others as deemed necessary. If an actual incident involving personal data is detected, report it through the appropriate incident procedure. Backlog classification cannot replace incident management or statutory obligations to assess and, where applicable, notify.

## 9. Closing the release

Closure is brief and documented in two files, the release note and readme.txt. Neither repeats the specification or plan. They record only what changed in relation to them.

1. **Release note.** One page covering what was implemented (item number and backlog ID), deviations from the specification, tests run and omitted (including the result of the last full suite, the starting point for the next release), original cost estimate against actual cost, notices awaiting a decision, blockers encountered and how they were resolved, and Compliance items recorded.
2. **readme.txt.** Product reference documentation, distributed with the product. Update it for each release to reflect the changes, including its change log.

Update the backlog at closure (section 5 of the product specification and evolution manual).

- Move implemented items to the Implemented sheet with the release version.
- Move rejected items to Rejected with the reason.
- Unresolved items, notices and unrun tests remain in In progress with their IDs, ready for the next screening.

Do not deploy or close a release with an unresolved blocker or without a documented decision allowing work to continue safely (section 6).

The development lead closes the release. A closed release is never reopened. Anything outstanding becomes a backlog item.

## 10. Relationship with the specification and `CLAUDE.md`

Once the plan is approved, the specification becomes a supporting document and the plan the main source of tasks.

- Claude Code works from the plan and refers to the specification only when needed.
- The backlog is a separate workbook, updated at closure. It is not read in full for implementation.
- `CLAUDE.md` summarises the rules Claude Code must bear in mind in every session. Nothing is included without the development lead’s decision. Only the lead approves the plan. Generic recommendations generate neither notices nor backlog entries. Specific non-blocking notices are recorded once and work continues without incorporating them. Only a problem supported by technical evidence under section 6 stops development pending an explicit decision. Run the full suite only at planned checkpoints. Record Compliance notices, including data protection, without implementing them on the agent’s initiative (section 8).

## Appendix A. Development plan template

Outline for starting a release plan. Claude Code fills it in and the development lead approves it.

```markdown
# Development plan <product> <version>

<date> · <author>

## 1. Scope
Starting specification: <document and version>.
Changes covered: <item number and backlog ID>.
Outstanding input: <what and from whom>.

## 2. Blocks
| Block | Changes (No. · ID) | Scope | Size · Risk | Estimated cost (time · credits) |
| --- | --- | --- | --- | --- |

## 3. Tests and checkpoints
Starting point: <result of the previous release’s final suite>.
| Checkpoint | After block | Suite | Expected duration |
| --- | --- | --- | --- |

## 4. Database and roles
Schema and data changes. Roles and permissions affected.

## 5. Rollback
How to reverse the release, including database changes.

## 6. Cost estimate
| Item | Original estimate | Tolerance |
| --- | --- | --- |
| Time | | |
| Usage (credits) | | |
```

## Appendix B. Notice template during implementation

```markdown
Notice <no.> · <product> <version> · <date>
Issue raised: <one or two sentences>
Expected outcome: <what would be resolved>
Size · Risk · Priority: <S|M|L> · <Low|Medium|High> · <High|Medium|Low>
Effect on the plan: <blocks and cost estimate>
Type: <Bug|Request|Technical improvement|Functional improvement|Compliance>
Status: <Blocking|Non-blocking> · <technical evidence and operation affected, if blocking>
Decision: <pending | include | backlog | reject> · <reason and authorisation to resume, if blocked>
```
