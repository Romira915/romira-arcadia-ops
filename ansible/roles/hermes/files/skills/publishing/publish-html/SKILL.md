---
name: publish-html
description: "Publish generated HTML pages to a URL, choose private (tailnet only) or public (anyone with the link), switch visibility, update, describe, list, or remove pages with the hermes-pages CLI."
version: 1.1.0
platforms: [linux]
metadata:
  hermes:
    tags: [HTML, Web, Publish, Share, URL]
---

# Publish HTML

Use this skill whenever the user wants a generated HTML page (report, visualization, slides, tool, etc.) viewable at a URL, or asks to share, publish, unpublish, update, or delete such a page.

Always use the `hermes-pages` CLI. Do not write into `/opt/data/workspace/html` directly, and never build a page URL yourself: report only the `url` the CLI prints.

## "Page" means an HTML page

When this user says 「ページにして」「Page にして」「Private Page にして」, they mean a page published with `hermes-pages`, and 「Private」 means `--visibility private`. They do not mean a Notion page or a task row, even when the content is a schedule, a plan, or a todo list. Do not create or update a Notion entry in place of the HTML page: that is the wrong artifact, and if you already made one it has to be archived (Notion `UPDATE_ROW_DATABASE` with `delete_row: true`, then confirm `in_trash: true`). If a request could plausibly mean either medium, it means HTML.

## One page per day / per topic

Split by day or by topic instead of growing a single page. A two-day trip is two pages (day 1, day 2), each with its own timeline and checklist; adding a second day into an existing day page gets rejected as merging. When splitting after the fact, publish the new page separately, cut that section out of the original, `update` the original, and confirm the removed content is gone from the served HTML (grep the URL) before reporting.

## Check existing pages before creating one

Run `hermes-pages list` before every new page. If a page for the same event, trip or day exists, add the content to it and update that page; create a new page only when no page covers that topic. Why: a new standalone page for content that belonged to an existing day page was rejected by the user ("既存ページがあるだろ") and had to be merged and removed. When one page holds several kinds of content for the same day (plan, talking points, checklist), make it a single-page app with tabs and a `#hash` per tab instead of linking to other pages, and remove any page that became redundant.

## Ask before choosing the shape

Decide freely only inside a section (spacing, palette, item order, wording). Ask first, with numbered options, when the choice is one the user has to live with: which of several candidate facilities/venues goes into the plan, merge versus split, which day or which interpretation of the request. Do not build a plan around an option you picked on your own and then present it as done.

## Assets the user shares

Download the image into the page directory (curl with a browser UA) and reference it with a relative path; never hotlink the remote URL, because the published page is served from its own origin and a remote asset can be blocked or disappear. Keep asset filenames ASCII, add `alt` text describing the real content, and link the image to itself so it can be opened at full size.

## Visibility

| Visibility | Who can open it | URL |
|---|---|---|
| `private` | Only devices on the user's tailnet | Printed by the CLI |
| `public` | Anyone with the link (the slug is random and the site is not indexed) | Printed by the CLI |

Choose the visibility from the request:

| Request | Visibility |
|---|---|
| No visibility mentioned, or the page is for the user | `private` |
| The user explicitly says to publish it, make it public, or share it externally | `public` |
| Sharing with someone outside the tailnet is implied but not stated (for example "to send to a friend") | First check the page for personal information (email addresses, schedules, private notes, credentials, account names, internal URLs). Tell the user what you found and ask whether to publish it as `public`; publish as `private` until they confirm. |

Before any page becomes `public` (by `publish --visibility public` or `set-visibility ... public`), check it for personal information as above. If you find any, tell the user and wait for confirmation.

## Create a page

1. Build the page in a working directory such as `/opt/data/workspace/tmp/<name>/` with `index.html` at its top. Put assets (CSS, JS, images) inside the same directory and reference them with relative paths. Symbolic links are refused.
2. Make the page self-contained: inline or bundle what it needs. External CDNs may be used for scripts and styles, but a public page cannot send data to other origins (`connect-src 'self'`).
3. Publish:

   ```sh
   hermes-pages publish /opt/data/workspace/tmp/<name> --visibility private --name "<short english name>" \
     --description "<what the page is and who it is for>"
   ```

   `--name` becomes the readable part of the slug; use a few ASCII words. `--description` is required: write one sentence in the user's language saying what the page shows and, for a public page, who it was shared with (for example "11月の家計簿の集計。自分用" or "旅行の行程表。友人に共有"). The user finds pages later by this description, so do not leave it vague ("report", "page").

4. Open the `url` from the output and confirm it answers 200 before replying:

   ```sh
   curl -s -o /dev/null -w '%{http_code}\n' <url>
   ```

   Both private and public URLs are reachable from this container. If it is not 200, investigate instead of sending the URL. Check each referenced asset too (`<url>/goods.jpg` must be 200 with the right content-type).

   Then confirm the layout numerically in the browser rather than trusting a screenshot: `js("document.documentElement.scrollWidth")` equal to `js("document.documentElement.clientWidth")` means no horizontal overflow, and counting the expected `ul.tl li` / checklist items catches a body that was cut short. Re-navigate the tab before measuring — a stale tab reports `about:blank` and every count comes back 0.
5. Reply with the page's purpose, its visibility, and the `url` from the output.

## Change an existing page

Find the page first; the user usually refers to it by title, description, or "the page you just made".

```sh
hermes-pages list
```

`list` prints every page with its `title`, `description`, `visibility`, `url`, `created_at` and `updated_at` (UTC). A page published before descriptions existed has `description: null`; when you touch such a page, give it one with `describe`.

| Request | Command |
|---|---|
| Make it public / share it | `hermes-pages set-visibility <slug> public` |
| Make it private / stop sharing | `hermes-pages set-visibility <slug> private` |
| Replace its contents | `hermes-pages update <slug> <directory>` (add `--description "<text>"` if what the page is has changed) |
| Change what it says the page is | `hermes-pages describe <slug> "<text>"` |
| Delete it | `hermes-pages remove <slug>` |

Changing visibility keeps the slug, so only the host part of the URL changes, and the old URL stops working immediately. After `publish`, `update` or `set-visibility`, check the new URL with `curl` as above (200) before replying. Tell the user the new URL and that the old one no longer works.

## Where the user sees all pages

The Hermes dashboard has a **Pages** tab listing every page with its description, visibility, URL and dates. When the user asks what pages exist or where a page was, answer from `hermes-pages list`, and mention the Pages tab if they want to browse the list themselves.

## Output and errors

Every command prints JSON (`slug`, `visibility`, `url`; `list` prints an array that adds `title`, `description`, `created_at` and `updated_at`). On failure it prints `hermes-pages: <reason>` to stderr and exits non-zero; fix the cause (missing `index.html`, symbolic link, unknown slug) and retry rather than working around the CLI.
