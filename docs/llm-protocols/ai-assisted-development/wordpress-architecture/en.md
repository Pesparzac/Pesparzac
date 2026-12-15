# Model for developing and deploying business applications on WordPress

[Contents](../README.md) · [Español](es.md)

Pablo Esparza · v2.0 · 19 October 2026

Before choosing a platform for an internal application, I ask what we’ll need to maintain once it goes live. This guide explains when I build on what WordPress already offers and what would lead me to choose Laravel.

Reference document for internal applications and portals. Verify each deployment separately. To implement the functional component, see the [plugin manual](../wordpress-plugins/en.md).

## 1. Executive summary

This model uses WordPress as the **underlying platform for running PHP applications**, without necessarily using it as a content management system. Deploy each application on a clean instance with a minimal theme, a deliberately small set of shared plugins for security and OpenID Connect (OIDC) integration with an identity provider, and **one custom plugin containing the business functionality**. Store business entities in **dedicated SQL tables**, avoiding `wp_posts` and `wp_postmeta` as the primary store for business processes.

This approach offers a considerable operational advantage. Managed hosting may allow WordPress provisioning through a wizard, and the team can launch new applications without rebuilding the entire PHP application bootstrap, basic user management, session handling and extensibility from scratch. Development draws on **Claude Code and Codex**, always with version-controlled code and quality controls.

**Current approach.** Keep WordPress as the preferred option where its native services, ease of deployment and existing hosting provide sufficient capacity and security. Consider Laravel for new applications where specific architectural, deployment, worker, integration or maintenance needs justify the extra initial effort. Avoid migrating on principle or assuming that changing framework automatically improves performance.

The main risks to manage concern **the security of business workflows, data integrity and concurrency, traceability, code quality, operational isolation and incident recovery**, far more than the raw SQL record count.

## 2. Objectives and principles

1. **Simple set-up.** Install and maintain applications without building a dedicated platform from scratch for each initiative.
2. **Low operational overhead.** Use hosting administration services and mature WordPress features wherever they add value.
3. **Separation of responsibilities.** Keep application-specific rules, services, processes and data access in the business plugin.
4. **Security by design.** Distinguish SSO authentication from authorisation. Validate each sensitive operation on the server for each object.
5. **SQL suited to the domain.** Model entities in dedicated tables with appropriate types, indexes, constraints and transactions.
6. **Controlled AI-assisted development.** Use agents to speed up implementation, testing and review. The technical team retains responsibility for decisions and acceptance criteria.
7. **Incremental development.** Measure before optimising, fix before rewriting and avoid unnecessary infrastructure.
8. **Reasonable portability.** Minimise coupling between business logic and WordPress hooks, globals or screens where there is a real benefit.

## 3. Reference architecture

```mermaid
flowchart TD
    U[Business users] --> ID[OIDC single sign-on]
    ID --> WP[WordPress instance]
    H[Hosting: PHP + SQL + operations] --> WP
    WP --> T[Minimal theme]
    WP --> S[Shared security controls]
    WP --> P[Business plugin]
    P --> API[Endpoints and presentation]
    API --> B[Domain services and rules]
    B --> D[(Dedicated SQL tables)]
    B --> F[Documents and files]
    B --> J[Jobs, notifications and integrations]
    P --> A[Authorisation and audit]
    A --> D
```

This diagram shows **logical responsibilities**. The plugins installed do not automatically provide these guarantees. Endpoint security also depends on how the business plugin implements the endpoint.

### 3.1. Standard components

| Component | Expected role | Precaution |
|---|---|---|
| Managed hosting | Provision and run WordPress, PHP and SQL | Verify resources, cron, backups, isolation between sites and recovery. Never assume unverified capabilities |
| Up-to-date WordPress | Bootstrap, local user and session management, hooks, REST and operational tools | Reduce exposure and keep core up to date |
| Minimal theme | Avoid superfluous visual features and dependencies | Verify which theme is active and which code it actually loads |
| Custom shared security plugin | Hardening and common mechanisms | Audit implementation, compatibility and coverage. Business code still needs its own security checks |
| OIDC plugin | Organisational authentication and SSO | Check provider validation, identity mapping, privileged accounts, bypass and revocation |
| Business plugin per application | API, UI, rules, permissions, data, documents and processes | Avoid concentrating all logic in callbacks or enormous classes |
| Dedicated SQL tables | Structured storage of business data | Indexes, uniqueness, transactions, versioned schema and efficient queries |
| Git and AI agents | Traceability, generation, review and testing | Reviews, regression testing and separation of analysis from modification |

### 3.2. Boundaries of responsibility

**WordPress** neither owns the business logic nor replaces authorisation by case, site or scope. **The OIDC provider** authenticates identities. The plugin decides **what each identity can do**. **The host** provides infrastructure without certifying that code, backups, keys or data paths are properly protected. **The security plugin** provides shared defences. Validation, escaping, prepared SQL and object-level access tests remain necessary.

## 4. Development model and life cycle

### 4.1. Creating a new application

1. Define the objective, data processed, access profiles, integrations, criticality and retention requirements.
2. Provision a **clean WordPress instance** on the chosen hosting service.
3. Apply the baseline configuration and **minimal theme**. Disable or remove unnecessary components.
4. Install and configure shared security controls and OIDC SSO.
5. Deploy **a dedicated business plugin** and verify its SQL schema, capabilities, routes and jobs.
6. Run functional, permission, data, error and deployment tests in a non-production environment.
7. Release a package identifiable by version or commit and carry out post-deployment checks.

Document the acceptance checks and verify their results for each application.

### 4.2. Repository, versions and changes

Use **Git as the source of truth** wherever possible, avoid manual changes in production, version schemas and retain reproducible packages. Each change must identify its rationale, impact, tests and reversal procedure. An SQL migration and a code rollback are different operations. An older version may misinterpret data created by the newer one.

Distinguish between **local**, **staging** and **production** environments. Run destructive, concurrency and load tests with synthetic data in authorised environments.

### 4.3. Claude Code and Codex

Coding agents enable rapid cycles of design, implementation, testing and diagnosis. To prevent that speed from amplifying errors, take the following measures.

- Document architecture, module boundaries and security rules in repository instructions.
- Separate **read-only audits**, planning and implementation of fixes.
- Require specific evidence for findings, including file, function, scenario, impact and test.
- Maintain regression tests for permissions, critical operations, files and data.
- Review particularly sensitive changes involving authentication, authorisation, SQL, secrets, signing, documents and integrations.
- Avoid extensive refactoring or abstractions introduced for the agent’s convenience without demonstrable technical benefit.

## 5. Data design, performance and scalability

### 5.1. Why dedicated tables matter

WordPress supports content modelling through `wp_posts`/`wp_postmeta`, but this generic schema can complicate the complex filters, relationships and large listings typical of business processes. **Dedicated SQL tables** allow tailored indexes, precise types, constraints and queries that can be optimised. This decision removes much of the usual objection to WordPress as a foundation for business management applications.

A dedicated table alone cannot guarantee good performance. Review **execution plans, indexes, N+1 queries, pagination, locks, transactions and growth**.

### 5.2. What determines actual capacity

| Factor | Typical risk | Recommended control |
|---|---|---|
| SQL queries | Unindexed filters, N+1 queries, repeated SQL | EXPLAIN, query measurement and targeted optimisation |
| List size | Silent truncation or huge responses | Stable pagination, server-side filters, totals and navigation |
| Concurrency | Lost updates, duplicates | Optimistic versioning, uniqueness, transactions, idempotency |
| PHP / WordPress | Unnecessary hooks or components per request | Profiling, OPcache, conditional loading and removal of redundant work |
| Hosting | CPU, memory, worker, I/O and connection limits | Observability and tests on a representative configuration |
| Files | Growth in documents and backups | Protected storage, quotas and rehearsed restores |
| Long-running jobs | Blocking requests and inaccurate cron timing | Durable queue, controlled retries and verified cron trigger |

**There is no universal threshold** beyond which WordPress ceases to be suitable. Neither record count nor staff headcount equates to concurrent users. Laravel cannot fix a faulty SQL query by itself either.

### 5.3. Assessment method

Define representative workflows covering lists, searches, detail views, creation and editing, document generation and scheduled tasks. Measure **p50/p95**, errors, SQL time, queries per request, rows examined, memory, worker utilisation, locks, file sizes and recovery time. Evaluate synthetic historical datasets and several levels of concurrency. Compare results *before and after* each optimisation. Avoid enabling Redis, external queues or caching on intuition alone. Never cache pages or responses containing personal data belonging to different users.

## 6. Security and data protection model

### 6.1. Defence in depth

1. **Identity.** SSO via OIDC, validating configuration and alternative access routes. Define emergency accounts and effective session revocation.
2. **Business authorisation.** Server-side checks for each operation **and object**, with permissions by role, site, scope or case where applicable. Fail closed on errors.
3. **Input and output.** Type and format validation, prepared queries, context-specific escaping, CSRF protection and file controls. Nonces cannot replace authorisation.
4. **Data and documents.** Minimum access, encryption where required by the risk assessment, non-public storage of sensitive files, key management and recovery.
5. **Traceability.** Log sensitive actions, make technical errors correlatable and minimise personal data in logs, URLs, emails and traces.
6. **Operations.** Component updates, dependency reviews, backups, tested restores, monitoring and incident response.

Complete data protection arrangements by addressing **purpose, retention, restriction of processing, deletion and applicable obligations** in agreement with the data protection officer and business owners. Technical security alone does not demonstrate regulatory or legal compliance.

### 6.2. Risks that belong to application development

Successful authentication does not guarantee that a user is authorised to read or edit an entity. Pay particular attention to **IDOR/BOLA**, horizontal privilege escalation, files downloadable by identifier, leaks through logs, partial operations and misuse of sessions and tokens. Verify security with user, role and scope matrices and negative tests alongside interface inspection.

### 6.3. WordPress-specific considerations

Broadly speaking, all plugins running with PHP permissions share the ability to affect the instance environment. **Separating a security plugin from a business plugin provides no process or privilege isolation.** Minimising plugins and themes reduces exposure, but keeping them up to date and reviewing configurations and REST routes remains essential. Assess alternatives to OIDC access, administrative accounts, cookie policies, APIs and directory exposure.

## 7. Integrity, jobs and resilience

Business systems need **guarantees about business outcomes** beyond the absence of exceptions in code.

- **SQL transactions.** Check that they actually start, commit or roll back, and handle errors. Account for operations outside SQL (files, email, APIs, caches) that `ROLLBACK` cannot undo.
- **Idempotency.** Retrying after a timeout must never create two financial or administrative operations. Use request identifiers and appropriate uniqueness constraints.
- **Concurrency.** Prevent an old tab or process from overwriting subsequent changes. Use record versions or proportionate locking.
- **Historical artefacts.** Retain immutable originals or versions of documents and exports where evidence of what was issued is required.
- **Email and notifications.** Persist the intention to send, record states, retry failures and recognise that exactly-once delivery may be impossible to guarantee.
- **Cron.** Compare the interval scheduled by the application with the **actual hosting trigger**. WP-Cron does not automatically equate to a supervised worker.
- **Continuity.** Test coordinated restores of SQL, files and keys. Verify compatibility when reverting versions.

These needs apply equally to WordPress and Laravel. Laravel offers more integrated utilities for several of them without providing automatic guarantees.

## 8. Strategic comparison of WordPress with a custom plugin and Laravel

| Dimension | WordPress + custom plugin + dedicated SQL | Laravel |
|---|---|---|
| Approach | Reuse an existing operational platform as the foundation | Dedicated application framework |
| Set-up | Very simple with a wizard and familiar baseline configuration | Requires bootstrap, Composer, configuration and deployment arrangements |
| Available functionality | Users, sessions, REST, hooks, basic administration | Framework and services. Interface, administration and SSO require integration |
| Performance | Core overhead, reduced with minimal plugins and well-designed SQL | Greater control and scope for optimisation, though latency is not always lower |
| Complex data | Feasible with dedicated tables and custom SQL | More integrated models, migrations and ORM |
| Security | Mature core and protection APIs, with risks shared across plugins | Good built-in primitives, with more integration and operations falling to the team |
| Advanced permissions | Must be explicitly designed in the plugin | Policies and Gates help, but the rules remain application-specific |
| Transactions and migrations | Possible with greater discipline and custom infrastructure | Integrated abstractions and tools |
| Asynchronous processing | WP-Cron, system cron and custom or third-party queues | Scheduler, queues and workers with suitable infrastructure |
| AI-assisted testing | Feasible, particularly with modular architecture | Conventions and tools facilitate isolation and automation |
| Maintenance | Low initial operational barrier. Core, plugins and custom code need attention | Requires more mature deployment and dependency update practices |
| Scaling | Suitable in many cases, depending on architecture and hosting | More flexible where specialised processes and services are needed |
| Initial cost | Generally lower with an existing operational base | Greater initial investment in a shared operational base |
| Long-term cost | Competitive while the architecture remains manageable | May pay off in highly complex applications |

**Security.** Migrating to Laravel leaves issues of permissions, personal data, idempotency and document protection to be addressed. Responsibility shifts from a **preconfigured product** to a **configurable framework**, with more components to integrate and operate. **Performance.** Never claim a speed multiplier without an equivalent benchmark in the same environment.

### 8.1. Total cost model

For each alternative consider **provisioning hours, infrastructure, development of common features, updates, testing, incident management, restores, knowledge transfer and dependence on individuals or agents**. CPU savings may be immaterial if operational time increases. Equally, deployment savings cannot compensate for a serious functional gap.

### 8.2. What an organisation-wide Laravel template offers

If the team decides to try Laravel, prepare a reusable foundation with OIDC authentication, permissions, auditing, migrations, tests and a deployment pipeline. **Sharing a template does not centralise maintenance.** Copies need updating. Common code can become versioned packages if reuse warrants it. First check that the host supports the required PHP version, access to dependencies, cron, permissions, queues and workers, and release mechanisms.

## 9. Technology selection criteria

**WordPress generally fits best** when the application has limited scope or moderate complexity, few external components, conventional PHP logic, SSO access and a need to go live with minimal operational effort. It is also clearly suitable for editorial sites.

**Give Laravel priority for assessment** when planning substantial asynchronous processing, numerous integrations, APIs for multiple clients, a large domain architecture, decoupled deployments or requirements that would entail building and maintaining too much custom infrastructure around the plugin.

**Triggers for reassessing** the standard include the following.

- Persistent evidence of poor performance or saturation after optimising SQL and hosting.
- Growing difficulty isolating, testing and deploying changes.
- Queue, worker or scaling requirements the host cannot reasonably meet.
- Security or isolation risks arising from the shared plugin model.
- High maintenance costs for custom shared solutions that Laravel already provides through mature tools.

Make the decision **per application**, without requiring all existing applications to migrate. Separating business rules, repositories and adapters improves portability, but never assume migration will incur no costs for data, identity or history.

## 10. Governance, controls and roadmap for the standard

### Recommended minimum implementation for every application

| Stage | Controls |
|---|---|
| Design | Data classification, owners, functional requirements, roles and scope, retention, dependencies and integrations |
| Development | Version-controlled code, prepared SQL, object-level permissions, positive and negative tests, synthetic test data |
| Staging | Migrations, concurrency and failure tests, verification of SSO, routes, cron, logs, files and alternative access |
| Release | Traceable version or commit, consistent prior backup, reproducible package, rollback plan, post-deployment checks |
| Operations | Patches, monitoring, event review, periodic restores, tracking vulnerabilities and expiry dates |
| Evolution | Record of findings, justified priorities, regression tests and measurements before and after optimisation |

### Organisational roadmap

**Short term.** Formalise a release checklist and a shared authorisation matrix. Audit shared security and OIDC plugins and verify the host’s actual protections. Establish conventions for schemas, transactions, logs and backups.

**Medium term.** Build a minimal business plugin template with reusable classes and controls, tests and a release process. Add telemetry proportionate to criticality. Define minimum levels of security review and recovery by application type.

**Long term.** Periodically compare costs, incidents, deployment times and measured limits. Run a Laravel pilot **only when it will provide insights or meet a specific need**, comparing results for equivalent cases.

## 11. Architecture review criteria

Check that access is denied when authorisation is missing, that a failed operation rolls back and that repeating a request does not duplicate its effect. Also verify historical documents and pagination with representative data. Distinguish what was inspected in code from what was tested at runtime and what remains to be verified.

## 12. Assessment and proposed technology policy

The model of **clean WordPress + minimal theme + shared security + SSO + custom business plugin + dedicated SQL tables** is a valid, pragmatic option for building business applications. Its distinguishing advantage is the combination of **straightforward deployment and manageable operating costs** with enough freedom to implement structured business software.

This conclusion does not mean WordPress is always the optimal framework or that hosting can scale indefinitely. System quality depends on SQL design, authorisation controls, transactional operations, recovery and the ability to maintain the code as it grows.

**Recommended policy.** Keep WordPress as the default platform for applications whose technical and operational needs it meets. Require the same security, integrity and testing standards as for a standalone application. Retain Laravel as a second technology option with objective adoption criteria. Let evidence guide changes and avoid pre-emptive migrations.

---

## References

[WordPress Plugin Security](https://developer.wordpress.org/plugins/security/), [WordPress REST API Authentication](https://developer.wordpress.org/rest-api/using-the-rest-api/authentication/), [OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/), [Laravel Documentation](https://laravel.com/docs).
