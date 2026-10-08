# Protofiles

Personal language reference files, one `<language>_proto.<ext>` per language.

## Style

- Follow the style already present: in the file being edited first, then in the
  other protofiles (section separator lines, comment tone, terse examples,
  naming such as `mytable` / `my_var`).
- Match the separator width and heading case of the file being edited; do not
  reformat existing content.
- Examples must be short, copy-paste-ready snippets with a brief comment saying
  what they do and any pitfall.
- Abstract away real project, account, bucket, and table names; use generic
  names.
- Append new topics under a new section header; keep related snippets together.
- Introduce concepts before they are used: anything a section builds on (a
  syntax form, command, or idea) must appear in an earlier section of the
  file. Order sections from basics to advanced.
- Spell out abbreviations where they are first introduced (for example
  "create table as select (CTAS)", "common table expression (CTE)").
