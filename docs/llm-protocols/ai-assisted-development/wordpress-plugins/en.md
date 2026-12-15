# Building WordPress application plugins

[Contents](../README.md) · [Español](es.md)

Pablo Esparza · v2.1 · 10 October 2026

Hiding a button in a prototype is easy. Before release I want to check that the server refuses the same operation if permission is missing, even when the request comes through another route.

## Scope

Use this manual to build or review each release of an application on a dedicated WordPress instance. Start with the [HTML prototype](../html-prototypes/en.md) and its `APP-SPEC`. See the [architecture model](../wordpress-architecture/en.md) for site and hosting responsibilities.

Keep the plugin self-contained. The site manages sign-in and shared controls. The application checks sessions, capabilities, scope and ownership independently of other private plugins. Recommended sections guide larger projects. The remaining rules are requirements of this model.

## Layout and header

```text
app-example/
├── app-example.php
├── uninstall.php
├── readme.txt
├── app/index.html
└── assets/fonts/
```

Replace `example` with a unique slug. Keep the directory and entry file stable across releases. Ship a ZIP with one root folder, free of symlinks, system metadata and Git history. Store generated files, caches, logs and uploads in the database or protected storage outside the plugin.

Fill in the minimum versions actually tested. For private distribution, this model uses `Update URI: false` to avoid collisions with the public directory. Document how private updates are distributed.

```php
<?php
/**
 * Plugin Name: Example App
 * Version: 1.0.0
 * Requires at least: <wordpress-version>
 * Requires PHP: <php-version>
 * Author: <author>
 * Update URI: false
 */
if ( ! defined( 'ABSPATH' ) ) exit;
```

Guard every PHP file against direct access. In `uninstall.php` also check `WP_UNINSTALL_PLUGIN`. Route operations through WordPress.

## Database

- Namespace tables, for example `$wpdb->prefix . 'example_items'`. Use `dbDelta()` and `$wpdb->get_charset_collate()`. Check `utf8mb4` compatibility.
- Store the schema version in a plugin option. Check it on `plugins_loaded` to cover updates that leave the plugin active. Use additive, repeatable migrations and verify that older code can read the new data.
- Prepare variable values with `$wpdb->prepare()`. Restrict identifiers to an allowlist. Record creator, creation time, last editor, modification time and version.
- On uninstall, remove application roles and grants. Preserve records for reinstallation under the retention policy. Keep wipe and demo reset controls away from live data. Restrict backup exports to authorised administrators.

**Recommended.** Run migrations under an expiring lock released only by its owner. Check each result before advancing the schema version. On failure, log the error without personal data and wait for a set interval or a manual retry. Avoid retrying on every request.

## Roles and permissions

Define capabilities such as `example_use` and `example_admin`. Create an application role and grant the necessary capabilities to the administrator. Manage assignments in WordPress. External identity establishes who signed in. Authorise each action on each object separately.

If only the creator may delete a record, return 403 for other users even when the interface hides the button. Obtain separate permissions for external integrations and keep sign-in credentials out of them.

**Recommended.** Verify that the application account remains active for each protected operation, even when a role or session persists.

## REST API

| Control | Acceptance criterion |
| --- | --- |
| Authorisation | Each private route uses `permission_callback` and `current_user_can()` with a dedicated capability. Check object and scope too. |
| Identity | Derive the creator, editor, assigner or deleting user from the session. Discard client-supplied internal fields. |
| Input | Allowlist collections and actions, cap record size and validate IDs, for example with `^[A-Za-z0-9_-]{1,100}$`. |
| Concurrency | Require the version read for edits and deletions. Compare it in the same SQL operation (`UPDATE … WHERE version = %d`). Return 409 and the current version on a mismatch. Disclose author and date only to authorised users. |
| Errors | Use 400 for invalid input, 401 for a missing session, 403 for denied access, 409 for conflicts and 413 for oversized requests. Omit internal details. |

Use a session cookie and the `wp_rest` nonce in `X-WP-Nonce` for the web app. For administrative actions check capabilities and verify the nonce with `check_admin_referer()`. Keep permission checks independent.

**Recommended.** Declare `args` in `register_rest_route()` with validation and sanitisation by type. Return upload errors in JSON where possible. If the server ends the request before the plugin runs, display a readable fallback. Publish the lowest effective application, PHP and server limit.

## Application page and access

Serve the interface through WordPress. Use `auth_redirect()` when signed out and return 403 when permission is missing. Pass the API URL, nonce and minimal user data through `wp_json_encode()` with `JSON_HEX_TAG | JSON_HEX_AMP` in an appropriate script context. Apply `nocache_headers()` and restrict framing to the same origin.

On a dedicated site, redirect editorial pages to the application. After sign-in, send users to the tool and administrators to the dashboard. Preserve declared public exceptions.

## Public forms

Document each exception in the specification and site configuration. Limit its path and operation. Exclude administration and private routes. Prefix fields and parameters (`app_name`, `app_step`) to avoid WordPress collisions. Declare accepted variables and test valid submissions and rejection of unexpected parameters both signed in and signed out.

## Presentation and files

- Keep the interface independent of the theme. Bundle local `woff2` fonts and licences and avoid CDNs or remote assets. Style local WordPress sign-in consistently if used.
- Treat static assets as downloadable. Protect private UI files and data from direct access. Use the environment’s secret management facility.
- Keep real personal data out of examples, HTML and comments. Reserve `data/demo.json` and its loader for synthetic testing. Exclude `data/` from the production ZIP. Approved non-personal catalogues may be preloaded.

## Caching and mail

Avoid full-page caching on these sites. Check authenticated page and API headers. Optimise queries and unchanged responses first. Verify isolation between users.

Use `wp_mail()` and leave sender and transport to the site. Set `Reply-To` where appropriate. For HTML set `Content-Type: text/html; charset=UTF-8` per message without changing global filters. Respect provider attachment and rate limits. Avoid bulk mail. On `false` report the failure and record required retries. Acceptance alone cannot confirm delivery.

## Personal data and audit

Document data, readers, retention, exports and backup access. Match traceability to sensitivity. Keep authorship and version per record and, for more sensitive data, server-side history with actor, time and operation.

**Recommended.** Distinguish anonymous, user, system and command-line actions. For WP-CLI changes record the operating system user who ran the operation.

## Code structure and errors (recommended)

1. **Errors.** Use domain exceptions with a code, HTTP status and context. Convert to `WP_Error` in one place when required by WordPress. Adapt errors at REST, WP-CLI, cron and hook boundaries. Model predictable business decisions as rules. Use syntax supported by the minimum PHP version.
2. **Transactions.** Centralise begin, commit and rollback. Track nesting depth with `SAVEPOINT` on supported engines. Defer external effects until commit or provide compensation.
3. **Concurrency and scope.** Centralise version checks in the data layer and action and object decisions in one policy. Pass audit context explicitly without mutable global state.
4. **Size.** Review classes above roughly 800 lines and functions above 60 lines or 25 branches. Explain exceptions in release notes. Separate helpers by responsibility and avoid dependency cycles, dead code and dynamically constructed calls.
5. **Data.** Keep SQL in the data layer. Batch-load related rows. Define states and types as constants and share one registry of validators by type.
6. **Migrations and loading.** Map each version to a function that reports its outcome. Separate lengthy table definitions. Autoload classes. When using a versioned starter, bundle the required code and record the starter version.

## Release delivery

Deliver a clean ZIP, an updated `readme.txt` and a note covering deployment, verification and rollback. Retain the reviewed package and return integration changes to the source repository.

```text
Release and previous version
Manual and starter versions
Functional changes
Old and new schema, data and migration
Changed roles, capabilities and routes
Manual steps and post-update checks
Code and data rollback
Tests, count, outcome and environment (PHP, WordPress and SQL engine)
Outstanding checks on the target site
```

## Checklist and minimum tests

- [ ] Complete header, stable path, clean ZIP, guarded PHP files and no writes to the plugin directory.
- [ ] The application runs independently and keeps its controls when other private plugins are absent.
- [ ] Prefixed tables, prepared queries, repeatable migrations and record preservation on upgrade and uninstall.
- [ ] Upgrade over the previous release with synthetic data on MySQL or MariaDB. Current WordPress and PHP with `WP_DEBUG` show no plugin warnings.
- [ ] Private routes enforce dedicated capabilities. Verify 401 when signed out, 403 outside scope and 409 for conflicting edits.
- [ ] The server supplies authorship, discards internal fields and checks admin permissions and nonces.
- [ ] Private UI has no direct access or shared cache. Test public pages and forms with valid and unexpected parameters.
- [ ] Local assets and licences, with no secrets, real records or demo files in production.
- [ ] Test configured mail sender and visible failure handling. Declare personal data and exports.
- [ ] Review the package and release note including test outcomes and outstanding checks.

**Recommended**

- [ ] Test the minimum PHP version and provide the suite or document its execution.
- [ ] Check that failed migrations retain the schema version and failed writes leave no partial data or orphaned files.
- [ ] Verify deactivated accounts lose access and test iPhone and Android uploads with clear limits and errors.
- [ ] Review size guidelines, dependencies, transaction management and centralised errors, validation, permissions and version checks.
