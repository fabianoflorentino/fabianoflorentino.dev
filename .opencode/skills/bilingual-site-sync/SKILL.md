---
name: bilingual-site-sync
description: Enforce Portuguese/English/Spanish parity on this site. Use whenever updating any user-facing content on fabianoflorentino.dev — editing content/posts (pt/en/es files), hugo.yaml params (about, hero, experience, education), i18n strings, menus, or static text. Validates that every change is mirrored to all languages (pt default + en + es) before finishing.
---

# Multilingual Site Sync

This Hugo site is **multilingual** (pt + en + es):

- `defaultContentLanguage: pt` (Portuguese is the default).
- `languages: pt, en, es`.

Any **user-facing change** must be mirrored to **all** languages. Before
finishing a task, always check whether the change is user-facing and, if so,
update every side. If you only update one language, the others stay stale and
inconsistent.

## Where each language lives

| Content type              | Portuguese (pt)                         | English (en)                                  | Spanish (es)                                  |
| ------------------------- | --------------------------------------- | --------------------------------------------- | --------------------------------------------- |
| Blog posts                | `content/posts/<slug>.pt.md`            | `content/posts/<slug>.en.md`                  | `content/posts/<slug>.es.md`                  |
| Site params (about, hero, experience, education, projects, contact) | top-level `params:` in `hugo.yaml`      | `languages.en.params:` in `hugo.yaml`         | `languages.es.params:` in `hugo.yaml`         |
| UI strings (menu labels, read time, etc.) | `i18n/pt.yaml`                  | `i18n/en.yaml`                                | `i18n/es.yaml`                                |
| Menus                     | `languages.pt.menus` (in `hugo.yaml`)   | `languages.en.menus` (in `hugo.yaml`)         | `languages.es.menus` (in `hugo.yaml`)         |

Key nuance: there is **no** `languages.pt.params`. The top-level `params:` block
**is** the Portuguese content. English and Spanish override only the keys they
define under `languages.en.params` / `languages.es.params`; any key absent
there falls back to the Portuguese value.

## Checklist — apply on every change

1. **Is the change user-facing text?**
   - Posts, titles, descriptions, summaries, `about`, `hero`, `experience`,
     `education`, `projects`, `contact`, menus, i18n strings → **yes**, sync all.
   - Build tooling (`Makefile`, `Dockerfile`, `docker-compose.yml`), CSS, layout
     structure, Go functions, `.github/` CI → **no**, skip.
2. **Mirror the change to the other languages.**
   - For a post, edit `.pt.md`, `.en.md` **and** `.es.md` with equivalent content.
   - For `hugo.yaml` params, edit top-level `params` (pt), `languages.en.params`
     (en) **and** `languages.es.params` (es).
   - For UI strings, edit `i18n/pt.yaml`, `i18n/en.yaml` **and** `i18n/es.yaml`.
3. **Keep the shape identical.** Same keys, same structure; only the prose
   differs. Numbers, links, and markdown formatting should match.
4. **If you changed only one side and can't translate**, either translate
   equivalent content or ask the user — do not silently leave a language stale.

## Workflow

- Start by locating the item in one language, then find its counterparts using
  the table above.
- Make the pt, en and es edits together, not one after finishing the whole task.
- Before declaring done, re-run the checklist and confirm all sides are
  consistent.

## Example

Updating the "Sobre mim" / "About me" / "Sobre mí" section:

- PT → `hugo.yaml` top-level `params.about.content`.
- EN → `hugo.yaml` `languages.en.params.about.content`.
- ES → `hugo.yaml` `languages.es.params.about.content`.

All three blocks must be updated with equivalent text.
