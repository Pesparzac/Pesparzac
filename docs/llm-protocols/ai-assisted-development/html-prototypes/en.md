# Preparing HTML prototypes for conversion to WordPress plugins

[Contents](../README.md) · [Español](es.md)

Pablo Esparza · v2.1 · 10 October 2026

A prototype can work in the browser yet need a rewrite when connected to the server. That’s why I separate the interface, data access and user identity from the outset.

## Purpose

Design for reuse of the interface, styles and business logic when [building the plugin](../wordpress-plugins/en.md). Replace the data and user modules and verify the server integrations.

| Prototype | Production plugin |
| --- | --- |
| Browser storage (`localStorage`) | Site database via REST |
| Simulated user | Signed-in user from the identity provider |
| Permissions only hide buttons | Server enforces permissions |
| Single HTML file | `app-<tool>` plugin with the same HTML, CSS and JavaScript |

This guide is for anyone preparing prototypes, with or without Claude’s help. If you work with Claude, simply attach this document and ask it to follow the guide.

**Requirements and recommendations.** Anything unmarked is a requirement. Sections and points marked **Recommended** (from 2.1 onwards) do not invalidate a prototype that met 2.0. They prevent problems that arise as a tool grows.

## File structure

The prototype is a single self-contained HTML file, organised into blocks that can later be separated into plugin files.

```html
<!-- 1. Application specification (see below) -->
<style> /* 2. Styles scoped to #app-root */ </style>
<div id="app-root"></div> <!-- 3. Single interface container -->
<script> /* 4. AppContext for the simulated user */ </script>
<script> /* 5. AppStore for data */ </script>
<script> /* 6. Application logic and interface */ </script>
```

- Keep each block in its own tag, in this order, without mixing them.
- Block 6 accesses data only through `AppStore` and the user only through `AppContext`.
- No CDN libraries. If a library is needed, copy it into the file and record its name and exact version in the specification. The plugin will serve it as a local file.
- No external service calls (`fetch` to other sites, the Claude API, `window.storage`).

## Data layer — AppStore

This is the most important rule. **No part of the tool accesses `localStorage` directly.** All reads and writes go through the `AppStore` module and all its functions are asynchronous from day one. `localStorage` responds instantly but the server does not. If the prototype uses synchronous calls, conversion means rewriting all the logic.

**Data model**

- Organise data into collections (for example, `tasks` or `projects`) of individual records. Never put everything in one enormous JSON object.
- Each record has `id`, `created_at`, `updated_at` and `version`. Generate the `id` with `crypto.randomUUID()`.
- Store dates in ISO 8601 (`2026-09-27` or `2026-09-27T10:30:00Z`) and amounts and quantities as numbers rather than formatted text.
- Store relationships between collections by `id` (`project_id`), without copying data.
- Declare each collection as shared (all users see it) or personal (each user sees their own).

**Prototype implementation**

Replace `<tool>` with the project slug. This example simulates local persistence in a single session. Keep the same interface when replacing it with a REST client.

```javascript
const AppStore = (() => {
  const PREFIX = 'app:<tool>:';
  const read  = (c) => JSON.parse(localStorage.getItem(PREFIX + c) || '[]');
  const write = (c, rows) => localStorage.setItem(PREFIX + c, JSON.stringify(rows));
  const now   = () => new Date().toISOString();

  return {
    async list(collection, filter = {}) {
      return read(collection).filter(r =>
        Object.entries(filter).every(([k, v]) => r[k] === v));
    },
    async get(collection, id) {
      return read(collection).find(r => r.id === id) || null;
    },
    async create(collection, data) {
      const rows = read(collection);
      const row = { ...data, id: crypto.randomUUID(),
                    created_at: now(), updated_at: now(), version: 1 };
      rows.push(row); write(collection, rows);
      return row;
    },
    async update(collection, id, changes, version) {
      const rows = read(collection);
      const i = rows.findIndex(r => r.id === id);
      if (i < 0) throw new Error('not_found');
      if (rows[i].version !== version) throw new Error('conflict');
      rows[i] = { ...rows[i], ...changes, id, created_at: rows[i].created_at,
                  updated_at: now(), version: version + 1 };
      write(collection, rows);
      return rows[i];
    },
    async remove(collection, id, version) {
      const rows = read(collection);
      const row = rows.find(r => r.id === id);
      if (!row) throw new Error('not_found');
      if (row.version !== version) throw new Error('conflict');
      write(collection, rows.filter(r => r.id !== id));
    }
  };
})();
```

In production the `version` parameter of `update` and `remove` prevents an edit from overwriting someone else’s simultaneous change to the same record. The interface must handle the `conflict` error, for example by notifying the user and reloading the record.

**Recommended.** In production the server may return errors besides `not_found` and `conflict`, including `validation` (with the failing field) and `forbidden` (no permission). Handle these too. For the former, show the message next to the field. For the latter, explain that the user cannot perform the action. This avoids changing the logic when switching to the server.

## User and permissions — AppContext

The prototype never implements sign-in, passwords or user account screens. Always obtain the current user from `AppContext`, simulated in the prototype and populated in production by WordPress with the user signed in through the identity provider.

```javascript
const AppContext = {
  user: { id: 'demo', name: 'Test user', email: 'demo@example.org' },
  roles: ['editor'],            // Change to test other roles
  can(role) {
    const grants = { admin: ['admin', 'editor', 'reader'], editor: ['editor', 'reader'], reader: ['reader'] };
    return this.roles.some(r => grants[r]?.includes?.(role) || r === role);
  }
};
```

- Use only `admin`, `editor` and `reader` unless the tool needs another role, in which case record it in the specification.
- The interface may hide buttons according to role (`AppContext.can('editor')`), but this is purely for convenience. The server performs the actual check.
- If a record must store who created or modified it, leave this to the server. In the prototype, simulate it inside `AppStore` if needed.
- Test the prototype by changing `roles` to check that each role sees what it should.

## Sharing a page with WordPress

In production the tool will appear inside a WordPress page with its own styles and scripts. Encapsulate the prototype to avoid clashes.

**Styles**

- Start every CSS rule with `#app-root`. No styles on `html`, `body`, `*` or individual tags such as `h1` or `button` without the prefix.
- Prefix classes with `app-` (`app-table`, `app-button`).
- Declare colours, typefaces and spacing in CSS variables on `#app-root`, never on `:root`.
- Fit the interface to the width of its container rather than the window. Avoid `100vw`, `100vh` and fixed full-screen positioning.

**JavaScript**

- Put all code inside an immediately invoked function or module. The only permitted globals are `AppStore` and `AppContext`.
- The interface modifies only the contents of `#app-root`, never `document.body` or the `<head>`.
- Use `addEventListener` for events, never `onclick="..."` attributes in HTML.
- Never use `document.write` or reload the whole page to refresh data.

## States, rules and size (recommended)

Tools grow. What starts as one screen ends up as several, and what is copied into two places ends up different in each. These guidelines prevent that from the prototype stage onwards.

- **States and types as constants.** Declare closed sets of values (record states, types, actions) once in block 6 and use the constant in the logic. Avoid repeating string literals throughout the code.
- **Validation rules in a single module.** Keep formats (IBAN, social security number, postcode, email, dates and so on) in a single object in block 6, with one function per rule. If the tool ends up with several pages (for example, the application and a public form), the pages **share** this module. Never copy each function into each page, because the copies eventually diverge.
- **The client validates for convenience.** The server always validates again. Ideally the server publishes changing rules (lengths, formats) so the interface can read them without rewriting them.
- **Size.** Keep lines to about 120 characters. Divide block 6 into commented sections, one per screen. If it exceeds roughly 1,500 lines, split it into files by screen during conversion (CSS and JS outside the HTML, served by the plugin), first checking with the technical team that site security policy allows it.
- **Errors and special cases.** Distinguish errors by code (see *Data layer*) independently of message wording. Handle variations by record type with a table listing permitted fields, actions and states for each type, avoiding scattered chains of `if` statements.

## File and photo uploads (recommended)

Uploading documents or photos from a mobile is one of the most frequent sources of production failures. If the tool needs uploads, handle them in the prototype as follows.

- **`capture` and `accept` with PDF.** If the field accepts PDFs, omit `capture="environment"`. On some Android phones it opens only the camera and prevents file selection. Offer two buttons (take a photo, choose a file) or omit `capture`.
- **Mobile photos.** These may arrive in HEIC format and exceed the size limit. Try converting them to JPEG and reducing their size in the browser. If a HEIC file cannot be read, display a message explaining how to change the camera format.
- **Actual limit.** Display the limit reported by the server (the lowest of the plugin and PHP limits). Avoid hard-coding a figure in the HTML.
- **Tests.** Before declaring the prototype ready, test with real photos on at least one iPhone and one Android phone, using both the camera and gallery.

## Public forms and pages

Some tools need a page open to people without an account, for example a public application form at `/example-form/`. This is the exception. A normal prototype always requires a signed-in session.

- Declare the public route required and its purpose in the specification.
- **Form fields and link parameters have their own prefix.** Use `app_name`, never `name`, `s`, `p` or `page_id`. Avoid clashes with reserved WordPress variables in both GET and POST.
- Record any custom query variables needed (for example `app_step` in a multi-step form) in the specification so the technical team can authorise them in production. Never authorise WordPress core variables as custom variables.

## Client-side security

Any signed-in user can read everything in the HTML. Design the prototype so that once in production a user cannot harm either the data or other users.

| Avoid | Use instead |
| --- | --- |
| Inserting data with `innerHTML` | `textContent` and `document.createElement` |
| Embedded keys, passwords and tokens | Server-managed secrets |
| `eval`, `new Function` and string timers | Ordinary functions |
| Relying on client validation | Client feedback and independent server validation |
| Real organisational records | Synthetic examples |
| Hiding controls as the only permission check | A documented permission matrix enforced by the server |

The `innerHTML` rule is the most frequently broken and the most dangerous. Code embedded in text entered by one user would run in everyone else’s browser. The rule also applies to help text, initials and any value supplied by the server.

## Application specification

The prototype opens with a comment describing the tool. This information is used to create the plugin tables, endpoints and permissions, so it must be complete and up to date.

```html
<!--
APP-SPEC
Tool: <name>                 Slug: <tool>
Version: 0.1                 Owner: <person>
Description: <one sentence>

Roles:
  admin   – <allowed actions>
  editor  – <allowed actions>
  reader  – <allowed actions>

Collections:
  projects (shared)
    title        text, required
  tasks (shared)
    title        text, required, max 200
    project_id id -> projects
    assignee   text
    due_date  date
    status        enum: pending | in_progress | done
    amount       number, 2 decimals
  preferences (personal)
    view         enum: table | cards

Permissions by collection:
  projects  read: reader+   create/edit: editor+   delete: admin
  preferences  read/edit: owner only
  tasks   read: reader+   create/edit: editor+   delete: admin

Public routes: none | <path, e.g. /example-form/, and purpose>
Custom public variables: none | <e.g. app_step>
Personal data: none | <fields, readers, retention and export rights>
Bundled libraries: none | <name and exact version>
Exports: CSV of tasks
-->
```

## Handover checklist

A prototype is ready for conversion when it meets all these conditions.

- [ ] The opening `APP-SPEC` lists roles, collections, typed fields and permissions.
- [ ] All six blocks appear in order.
- [ ] Only `AppStore` accesses `localStorage`.
- [ ] Calls use `await` and handle `not_found` and `conflict`.
- [ ] Each record has `id`, `created_at`, `updated_at` and `version`, ISO 8601 dates and numeric amounts.
- [ ] User identity comes from `AppContext` without sign-in screens.
- [ ] Each simulated role has been tested.
- [ ] CSS uses `#app-root` and `app-` classes.
- [ ] Only `AppStore` and `AppContext` are global.
- [ ] No `innerHTML` with data, `eval`, `onclick` attributes or embedded keys remain.
- [ ] There are no CDN dependencies or external service calls.
- [ ] All examples are synthetic.
- [ ] Public routes and personal data are declared or explicitly marked absent.
- [ ] Public form fields and parameters use the `app_` prefix.

**Recommended since 2.1**

- [ ] States and types are constants.
- [ ] Pages share a single validation module.
- [ ] Lines stay near 120 characters and block 6 is organised by screen.
- [ ] The interface handles `validation` and `forbidden` by code.
- [ ] Uploads omit `capture` when `accept` includes PDF, show the effective limit and have been tested on iPhone and Android.
