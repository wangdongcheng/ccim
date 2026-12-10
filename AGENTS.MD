# Daily Mass Readings Specification

This repository uses the following specification when generating daily Mass readings content.

## Daily-reading shorthand command

- When the user says `创建 a月b日读经` (where `a` is the month and `b` is the day), treat it as a request to complete the full daily-reading workflow for that date:
  1. Resolve the year as the current year in the `Europe/Malta` timezone.
  2. Generate the daily Mass reading article according to this specification.
  3. Generate a large `cover.png` with an exact 4:3 aspect ratio in a Sesame Street-style visual treatment. Use original fuzzy-puppet characters and a colorful children's educational television aesthetic; do not reproduce existing copyrighted characters.
  4. Add the bilingual Gospel commentary summary for the day's selected Gospel passage as described in section 7a.
  5. Retrieve the Chinese reflection (`反省`) from `https://www.wanyouzhenyuan.cn/index.php?m=daily&stype=thought&date=YYYY-MM-DD`. Place the Chinese reflection first and its English translation immediately below it under `## 反省 | Reflection`.
  6. Retrieve the papal reflection (`The words of the Popes`) from `https://www.vaticannews.va/en/word-of-the-day/YYYY/MM/DD.html`. Place a Chinese translation first and the English text immediately below it under `## 教宗的话 | The words of the Popes`.
  7. End the article with the `## 每日一句 | Word of today` heading followed by a short bilingual golden verse selected from that day's readings.
- The month and day in the user's shorthand do not need leading zeroes. Always normalize both to two digits in URLs and filesystem paths. For example, `创建 9月8日读经` uses `2026-09-08`, `2026/09/08`, and `src/content/blog/readings/2026/09/08/` when the current Malta year is 2026.
- This shorthand authorizes creating or updating only the target daily-reading directory and its `index.mdx` and `cover.png`. It does not by itself authorize a Git commit or push; those actions still require the exact authorization phrases defined in the GitHub conventions below.

## 1. Authoritative date and liturgical source

- Resolve the target date in the `Europe/Malta` timezone unless the user explicitly provides another date.
- Use the WanYou ZhenYuan daily Mass page as the authoritative source for the day's liturgical celebration, reading order, and scripture ranges:
  - `https://www.wanyouzhenyuan.cn/index.php?m=daily&stype=mass&date=YYYY-MM-DD`
- Do not assume a fixed weekday structure. Follow the actual order shown for that day's liturgy.
- If the same date offers a feast, memorial, weekday, or alternative celebration, use the celebration that is actually to be observed that day. Do not combine readings from different celebrations.

## 2. Alternative readings

- If one liturgy provides multiple legitimate alternative readings and WanYou ZhenYuan does not state a priority, use the **first option by default**.
- Use another option only when the user explicitly requests it.

## 3. Scripture versions

### Chinese

- Base the Chinese text on the corresponding passages of the **Studium Biblicum Chinese Catholic Bible (思高圣经)**.
- Use short quotations plus faithful, accurate rendering rather than reproducing long copyrighted passages verbatim.
- Preserve Catholic names and terminology used in the Chinese Catholic tradition.

### English

- Use **RSVCE — Revised Standard Version, Catholic Edition** as the English Bible version.
- Where copyright restrictions prevent long verbatim reproduction, provide a faithful passage-aligned rendering based on the RSVCE while keeping the meaning and verse scope accurate.

## 4. Verse-number differences

- When the Catholic/Chinese verse numbering used by WanYou ZhenYuan differs from the English Bible numbering, the **actual passage content selected by WanYou ZhenYuan takes priority**.
- The English text must correspond to that same content range.
- The English citation must use the actual verse numbering of the English version rather than mechanically copying the Chinese verse numbers.
- Example format when numbering differs:
  - `**米该亚先知书 5:1-4 | Micah 5:2-5a**`

## 5. Required article opening

The first two body lines must use exactly this bilingual pattern, with no additional heading inserted before them:

`常年期第二十二周（星期六） | Saturday of the Twenty-second Week in Ordinary Time`

`2026年9月5日 · 星期六 | September 5, 2026 · Saturday`

Replace the liturgical name, weekday, and date as appropriate for the target day.

For a feast or memorial, use the actual liturgical name instead of an Ordinary Time weekday label, for example:

`圣母诞辰 | Nativity of the Blessed Virgin Mary`

## 6. Section structure

- Major liturgical sections use H2 headings (`##`).
- Use only the sections that actually occur in the day's liturgy, in the exact liturgical order.
- Typical section headings include:
  - `## 读经一 | First Reading`
  - `## 答唱咏 | Responsorial Psalm`
  - `## 读经二 | Second Reading`
  - `## 福音前欢呼 | Alleluia`
  - `## 福音 | Gospel`
  - `## 反省 | Reflection`
  - `## 教宗的话 | The words of the Popes`
  - `## 每日一句 | Word of today`
- Do **not** add `### 中文`.
- Do **not** add `### English`.
- Do not add decorative emoji, extra commentary, homily material, explanations, or other sections unless explicitly required by this specification.

## 7. Citation line and bilingual ordering

For scripture sections, place a bold bilingual citation immediately below the section heading:

`**格林多人前书 9:16-19,22b-27 | 1 Corinthians 9:16-19,22b-27**`

Then present:

1. Chinese text first.
2. English text immediately after the Chinese text.

Do not insert language-label subheadings between them.

For the Responsorial Psalm:

- Keep the response in the appropriate places.
- Use the bilingual response format on its first appearance when appropriate:
  - `**答：…… | R. ……**`
- Chinese psalm text and responses come first; English psalm text and responses follow.

For the Alleluia/Gospel Acclamation:

- Include a scripture citation when the source gives one.
- Chinese comes first, followed directly by English.

## 7a. Bilingual Gospel commentary

- Use the Gospel passage actually selected for the day, including its exact verse range. Find the corresponding commentary in the Studium Biblicum (思高圣经学会) volume [《福音》](https://collection.catholic.mt/books/Bible_Doctrine/%E6%80%9D%E9%AB%98%E5%9C%A3%E7%BB%8F%E5%8E%9F%E8%91%97%E8%AF%91%E9%87%8A%E7%89%88%E7%B3%BB%E5%88%97/09.%E7%A6%8F%E9%9F%B3.pdf) in the 思高圣经原著译释版系列. Read across page breaks if the note continues; do not include notes on adjacent passages unless they directly explain the selected verses.
- After the English Gospel text and before `## 反省 | Reflection`, insert the bold label `**福音译释摘要 | Gospel Commentary**` as part of the Gospel section, not as a new H2. Write a faithful Chinese summary in your own words, followed immediately by its English translation. Keep this separate from the WanYou reflection. Do not reproduce the full commentary verbatim or present the summary as a quotation.
- Credit the Studium Biblicum, cite the Gospel verses and printed book page range, and link 《福音》 to the same PDF with `#page=N`, where `N` is the verified, one-based PDF viewer page on which the relevant note begins (not the printed page number). For example, Matthew 11:28–30 starts on printed page 109, continues on page 110, and uses `#page=269`. Verify the page number for each passage; do not reuse the example page or guess. If the commentary or start page cannot be verified, flag the gap instead of inventing content or a page number.

## 7b. Gospel commentary correction shorthand

- When the user says `完善 a月b日译释`, use the current year in `Europe/Malta` and normalize the month and day to two digits to locate `src/content/blog/readings/YYYY/MM/DD/index.mdx`.
- The summary-writing rule in section 7a applies when creating new commentary. For this shorthand, proofread the Chinese text the user has already supplied in `**福音译释摘要 | Gospel Commentary**`. If the existing text was captured by OCR, compare it with the original source and correct verified recognition errors, unintended line breaks, and formatting in the MDX file. Preserve the wording and character forms of the supplied passage, including Traditional Chinese. Keep the scope to the passage already supplied and update the corresponding English translation to faithfully reflect the corrected Chinese text.
- This shorthand requires explicit `commit to main` authorization before editing. After receiving it, apply the corrections and commit them directly to `main`. Limit the edit to the supplied Chinese commentary and its English translation.

## 8. Golden verse at the end

- After the complete day's readings, randomly select one **short** sentence from that day's readings as the closing golden verse.
- It must be the final line of the article.
- Immediately before the golden verse, add this H2 heading exactly:

`## 每日一句 | Word of today`

- Use exactly this format:

`【中文金句】 | 【对应英语】 🟥`

Example:

`知识会使人傲慢自大，爱德才能造就人。 | Knowledge puffs up, but love builds up. 🟥`

## 9. Daily-reading output scope

- The daily reading article contains the Mass readings and the supplementary material explicitly required by this specification, including the Gospel commentary in section 7a.
- Do not include a homily, reflection, news item, image description, prayer, or source list in the reading body unless the user explicitly requests a separate artifact.
- The shorthand command `创建 a月b日读经` explicitly requires the bilingual Gospel commentary summary, `反省 | Reflection`, and `教宗的话 | The words of the Popes` described above; include them in the same article when that shorthand is used.

## 10. MDX format in this repository

When creating a reading under:

`src/content/blog/readings/YYYY/MM/DD/index.mdx`

use existing reading entries as the structural reference, especially:

`src/content/blog/readings/2026/09/08/index.mdx`

The expected frontmatter pattern is:

```yaml
---
title: "<Chinese liturgical title> | <English date/title>"
excerpt: "<short Chinese golden phrase> | <short English counterpart>"
date: YYYY-MM-DD
category: "daily-readings"
tags: ["..."]
author: "paul"
thumbnail: ./cover.png
featured: false
---
```

- Keep frontmatter consistent with the repository's existing schema.
- Use `thumbnail: ./cover.png` when the task includes a generated cover image named `cover.png`.
- The body starts immediately after frontmatter with the two required bilingual opening lines described above.
- Use H2 headings for the liturgical sections.

## 11. Ambiguity and conflicts

This is a strict specification.

- Do not independently add, remove, rename, reorder, or restyle required sections.
- If a requested task conflicts with this specification, identify the conflict before generating the reading.
- If WanYou ZhenYuan presents an ambiguity not covered by this file, do not guess. State the ambiguity and ask for the specification to be extended.
- Once the user resolves an ambiguity, incorporate the new rule into this specification when requested.

## 12. GitHub conventions for this repository

These GitHub rules apply **only to the `wangdongcheng/ccim` repository** and must not be generalized to any other repository.

- Commit messages, PR titles, and PR bodies must be written in **English only**.
- Every commit message must begin with a `<version>-<model>-<reasoning>: ` prefix that identifies the model used for the change, use `6.2-sol-light: ` by default if can't fetch this infomation from context.
- The repository is **read-only by default** for ChatGPT-assisted work.
- Do **not** modify any file, create or update any branch, create a commit, push changes, create a pull request, merge a pull request, or perform any other repository write unless the user's instruction explicitly contains **`commit to main`** or **`push to main`**.
- Exception: the exact shorthand request `创建 a月b日读经` authorizes creating or updating only `src/content/blog/readings/YYYY/MM/DD/index.mdx` and `src/content/blog/readings/YYYY/MM/DD/cover.png` for the resolved date. It does not authorize commits, pushes, branch changes, pull requests, merges, or unrelated repository writes.
- Treat the exact user instructions **`commit to main`** and **`push to main`** as explicit authorization to modify the repository and write directly to the `main` branch for that task.
- When either authorization phrase is present, commit directly to `main` and do **not** create, update, synchronize, or otherwise use the `preview` branch unless the user separately and explicitly asks for it.
- Do not reinterpret similar wording as authorization. Instructions such as “update the repo”, “make the change”, “deploy it”, “commit it”, or “push it” are **not sufficient** unless they explicitly contain `commit to main` or `push to main`.
- Without one of the two authorization phrases, analysis, review, recommendations, diffs, or proposed code may be provided, but **no repository write operation may be performed**.
- These write-authorization rules are repository-specific and apply only to `wangdongcheng/ccim`.

# ccim Astro Development Guidelines

These rules apply specifically to the `wangdongcheng/ccim` Astro site.

1. Prefer static Astro output and server-rendered HTML; keep client-side JavaScript to the minimum needed for real interaction.
2. Use `.astro` components for content-focused UI and hydrate components only when necessary.
3. Avoid `client:load` unless immediate hydration is essential; prefer no hydration, `client:idle`, or `client:visible`.
4. Do not add a dependency when the same result can be achieved cleanly with Astro, HTML, CSS, or a small local utility.
5. Keep components small, reusable, and easy to remove or replace; avoid one-off components tightly coupled to a single page when a generic component is practical.
6. Use TypeScript for non-trivial props, config objects, content schemas, and shared utilities.
7. Keep site-wide values such as site name, production URL, navigation, metadata defaults, and social links centralized in configuration rather than hardcoded across components.
8. Use Astro content collections/MDX consistently for readings, homilies, reflections, and other structured site content.
9. Preserve the existing content schema and frontmatter conventions unless a schema change is explicitly required.
10. Never change the daily-reading structure defined earlier in this file as a side effect of theme or component work.
11. Use semantic HTML and logical heading order; each rendered page should have one meaningful `h1`.
12. Use real `<a>` elements for navigation and real `<button>` elements for actions; all interactive controls must work with keyboard navigation.
13. Keep visible focus states and adequate color contrast; do not communicate meaning by color alone.
14. Give meaningful images useful `alt` text and decorative images empty alt text; provide width and height where practical to avoid layout shift.
15. Respect `prefers-reduced-motion`; avoid unnecessary autoplaying or attention-grabbing motion.
16. Every indexable page should have a useful title, meta description, canonical URL, and Open Graph metadata.
17. Keep Open Graph/social image URLs absolute in rendered metadata and ensure generated reading cover images resolve correctly after build.
18. Preserve crawlable HTML content and real internal links; do not hide important content behind client-only rendering or JavaScript navigation.
19. Keep sitemap, robots handling, canonical paths, and trailing-slash behavior consistent to avoid duplicate URLs.
20. Add structured data only when it accurately represents visible page content; do not fabricate schema fields.
21. Optimize local images and use predictable aspect ratios; prefer modern formats when appropriate, while preserving formats explicitly required by content such as `cover.png`.
22. Lazy-load below-the-fold media, but do not delay critical above-the-fold images without a clear reason.
23. Keep CSS organized and reuse CSS custom properties/design tokens for repeated colors, spacing, typography, radii, and other theme values instead of scattering magic values.
24. Keep third-party scripts, analytics, ads, and embeds isolated and optional where possible; do not let them block primary page rendering.
25. Changes must remain compatible with the existing Cloudflare deployment/build workflow and must not introduce environment-specific assumptions without documenting them.
26. Before considering a code change complete, verify that the project builds cleanly, key pages render without console errors, internal links still work, metadata is valid, and the layout remains usable on mobile and desktop.
