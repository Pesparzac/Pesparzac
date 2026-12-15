# AutoVal

[Version 1.0.0 · Public edition](CHANGELOG.md)

I built AutoVal to answer a question I face when reviewing an automation. Can I tell from the code, formulas or workflow definition where its behaviour differs from what was requested, without running it?

The report cites specific lines, cells or workflow steps and lists recommended fixes in priority order. Reports are written in Spanish. The [skill instructions](SKILL.md) define the eight review areas and how the findings determine the overall verdict.

AutoVal supports scripts, VBA macros, spreadsheets, AI skills, no-code workflows, and WordPress plugins and themes. For proprietary or protected files, provide a readable export of the code or formulas.

## Your first review

Consider this two-line function in `average.py`.

```python
def average(values):
    return sum(values) / len(values)
```

> Use AutoVal to review average.py. It should calculate the mean of a list of numbers and return zero if the list is empty.

**Sample finding translated into English**

| Review area | Evidence | Recommended change |
| --- | --- | --- |
| Errors and edge cases | On line 2, an empty list makes the divisor zero. The function raises an exception before it can return the expected result. | Return zero when the list is empty. Test both an empty list and a list with one value. |

To try the example, copy the entire `autoval` folder into your assistant’s skills directory, start a session that can access it and attach `average.py` to the request above.

## What the report covers

The [report](references/tlp-dossier.md) uses Mermaid diagrams to show how the automation works and how its components fit together. It covers [eight review areas](references/ins-ejes.md) — functional correctness, error handling, side effects, security, maintainability, dependencies, unnecessary complexity and performance. It also identifies gaps in the review and suggests what to check first.

## WordPress

The [WordPress guide](references/ins-perfil-wp.md) covers full and incremental reviews of plugins and themes. The [WordPress report template](references/tlp-dossier-wp.md) includes the entry points, data stores, findings and proposed checks.

The original workflow uses Python 3, Bash and PHP CLI 7.4 or later. [PHP_CodeSniffer and the coding standards](assets/phpcs/VERSIONES.md) are bundled with their licences and checksums. The [preparation script](scripts/preparar_wp.sh) checks the PHP environment and unpacks the tools into a temporary directory. **If PHP is missing, it attempts to install PHP packages with apt and may invoke sudo.**

The [inventory](scripts/inventario_wp.py) identifies entry points and data stores. The [comparison script](scripts/diferencias_wp.py) shows changes between versions. The [scan](scripts/barrido_wp.py) uses the [bundled ruleset](assets/phpcs.xml) to check PHP syntax, coding standards and compatibility. Review any excerpts for sensitive information before sharing them.

## Limitations

Static analysis cannot establish how an automation will behave in production. The inventory may miss dynamic references.

[Back to the skills catalogue](../) · [Licence](../../LICENSE.md)
