# Portfolio Development Agent

## Project Overview

This is a personal portfolio built with Flutter and Dart. It is a client port of the Next.js site in `/home/shuzeyfa/development/huzeyfa` (live at https://huzeyfa-dev.vercel.app).

Stack:

* Flutter with `material_ui`
* Dart (SDK `^3.14.3`)
* Design tokens in `lib/core/theme/` — the Flutter equivalent of `app/globals.css`
* `PortfolioTheme.dark()` by default, with a full `PortfolioTheme.light()`
* Charts and the analytics screen are product features. Add a chart package only when that screen is being built, and only after the dependency check below.

Theme files:

* `lib/core/theme/portfolio_colors.dart` — palette and light/dark semantic colors
* `lib/core/theme/portfolio_tokens.dart` — radius, spacing, widths, breakpoints
* `lib/core/theme/portfolio_typography.dart` — Geist, Geist Mono, and serif styles
* `assets/fonts/` — bundled Geist / Geist Mono variable TTFs (registered in `pubspec.yaml`; no `google_fonts`)
* `lib/core/theme/portfolio_motion.dart` — curves, durations, and springs
* `lib/core/theme/portfolio_density.dart` — desktop 0.8 rem density rule (`context.rem(...)`) ported from `globals.css`
* `lib/core/theme/portfolio_theme.dart` — `ThemeData` for both brightnesses

Shared UI primitives (Flutter stand-ins for shadcn/section chrome — not npm ports):

* `lib/shared/widgets/dashed_border.dart` — dashed rounded border painter
* `lib/shared/widgets/dashed_card.dart` — card shell with hover/press border
* `lib/shared/widgets/section_heading.dart` — eyebrow / accent title / description
* `lib/shared/widgets/theme_reveal_layer.dart` — bottom-up theme wipe (beUI `ThemeToggle` port)
* `lib/shared/widgets/icon_swap.dart` — blur/scale icon swap (beUI `ActionSwapIcon` port)

Read those files before inventing a color, radius, text style, or duration.

The Next.js repo is the content and visual source. Change it only when asked. Implement the Flutter app in this repo.

Primary goal:

* Showcase projects
* Showcase competitive programming achievements
* Showcase skills and experience
* Maintain a premium frontend experience

---

## Core Rule

Preserve existing functionality unless explicitly instructed otherwise.

Never remove working features, sections, animations, or styling solely because another implementation is preferred.

Prefer incremental improvements over rewrites.

---

## Existing Portfolio Structure

Single scrolling page, sections in this order:

* Navigation
* Hero — includes a "Recent activity" block (GitHub / LeetCode / Codeforces heatmaps via activity tabs) and a fixed live clock
* Skills
* Projects
* Competitive Programming
* Experience
* Contact

Standalone screen:

* Analytics — range toggle, period-over-period trend deltas, count-up metrics

Do not remove or reorder sections or screens without approval.

`lib/main.dart` mounts `PortfolioTheme`, starts in dark mode, and shows `PortfolioHomePage` (navigation chrome + section placeholders). Replace placeholders with real sections one at a time. Do not scaffold the whole page in one pass.

Navigation files:

* `lib/core/data/nav_links.dart` — section ids, labels, icons, social URLs
* `lib/features/navigation/portfolio_navigation.dart` — top bar + mobile pill
* `lib/features/home/portfolio_home_page.dart` — scroll shell + scroll-spy
* `lib/shared/widgets/corner_brackets.dart` — corner-tick motif

Hero files:

* `lib/features/hero/hero_section.dart` — intro layout, CTAs, live stat strip, scroll cue
* `lib/features/hero/widgets/hero_status_badge.dart` — availability badge with ping dot
* `lib/features/hero/widgets/role_typing.dart` — typewriter role line + blinking caret
* `lib/features/hero/widgets/live_clock.dart` — fixed Addis Ababa clock (split-flap digits)
* `lib/features/hero/activity/` — recent-activity block: tabs, panels, heatmap, models
* `lib/shared/widgets/rise_in.dart` — `.hero-rise` entrance
* `lib/shared/widgets/reveal_in_view.dart` — scroll-triggered fade-up reveal (`whileInView` presets)
* `lib/shared/widgets/radiant_lines.dart` — global hyperspace starfield background

Skills files:

* `lib/core/data/skills_data.dart` — categories, skill lists, brand accents
* `lib/features/skills/skills_section.dart` — heading, category cards, chips, closing note

Projects files:

* `lib/core/data/projects_data.dart` — all 8 projects (5 featured + 3 secondary), copy/links/tags from `projects.tsx`
* `lib/features/projects/projects_section.dart` — featured cards (alternating image, corner brackets, shadow), More Projects grid, GitHub button
* `assets/images/projects/` — project screenshots copied from the Next `public/` (registered in `pubspec.yaml`)

Competitive Programming files:

* `lib/features/cp/cp_stats.dart` — `CpStats.merge` + `CP_FALLBACK` (mirrors `useCpStats`)
* `lib/features/cp/cp_section.dart` — stat cards, chart cards, profile buttons
* `lib/features/cp/charts/chart_common.dart` — shared Recharts geometry/tooltip/legend pieces
* `lib/features/cp/charts/recharts_math.dart` — `niceTicks` (recharts-scale) and `monotonePath` (d3 monotoneX)
* `lib/features/cp/charts/difficulty_bar_chart.dart` — `BarChart` port
* `lib/features/cp/charts/progress_line_chart.dart` — `LineChart` port
* `lib/core/format/number_format.dart` — shared thousands grouping

Experience files:

* `lib/core/data/experience_data.dart` — work, education, and grouped certifications from `experience.tsx` (copy, links, image aspect ratios)
* `lib/features/experience/experience_section.dart` — heading, Work/Education tab switcher (sequential `AnimatePresence mode="wait"` panel swap), timeline, entry cards, highlights, tech chips, certifications grid
* `lib/features/experience/certificate_dialog.dart` — certificate lightbox (`showGeneralDialog`, fade + scale, close / barrier / Escape, Open full size + Verify credential links)
* `assets/images/certifications/` — certificate images copied from the Next `public/` (registered in `pubspec.yaml`)

Charts are CustomPainter ports of the Recharts output (no chart package). Chart geometry uses raw CSS pixels like Recharts props; card/heading text and spacing use `context.rem(...)`. One `ActivityRepository` is created in `PortfolioHomePage` and shared by Hero, ActivityTabs, and CP so each `/api/*` endpoint is fetched once.

Client data:

* `lib/core/network/json_client.dart` — `dart:io` JSON GET client with an injectable fetcher
* `lib/core/data/site_info.dart` — site origin, handles, profile links
* `lib/core/data/hero_stats.dart` — fallback hero counts (`CP_FALLBACK` values)
* `lib/features/hero/activity/activity_repository.dart` — deduped/cached loads of `/api/*`

The hero stats and activity panels read the deployed `/api/{github,codeforces,leetcode}` routes. `PortfolioApp(activityRepository: …)` accepts an injected loader; tests use `test/support/fakes.dart` (`offlineRepository()` / `fakeRepository()`) so no test hits the network. Widget tests that pump the whole app disable motion (`FakeAccessibilityFeatures(disableAnimations: true)`) because the hero typing loop never settles. Android release builds need the `INTERNET` permission already declared in `android/app/src/main/AndroidManifest.xml`.

Navigation controls are implemented: app-level theme toggle, external analytics link (to deployed `/analytics` until its Flutter screen lands), and external social links.

Theme switching mirrors the site's beUI `ThemeToggle` (`rectangle`, `bottom-up`): `ThemeRevealLayer` in `lib/main.dart` snapshots the outgoing frame, flips the theme, and clips the snapshot away from the bottom up over 400ms `ease-out`. `MaterialApp.themeAnimationDuration` is `Duration.zero` so the revealed band shows the final theme rather than a color lerp. Reduced motion flips instantly.

---

## Design Rules

Maintain the existing visual identity from the Next.js site.

Preserve:

* Current color palette (`PortfolioColors` / `PortfolioPalette`)
* Light/dark theme behavior (defaults to dark; both themes fully supported)
* Typography hierarchy (`PortfolioTypography`)
* Spacing system (`PortfolioTokens`)
* Motion design (`PortfolioMotion`)

Visual identity — the UI uses a deliberate sharp/edged look. Preserve and reuse these existing patterns rather than reintroducing soft, generic styling:

* One radius knob, `PortfolioTokens.radius` (4), drives every corner. `PortfolioTokens.borderRadius` is that knob as a `BorderRadius`. Adjust roundness there, not per widget. The old 2px note was stale; `globals.css` is `0.25rem` (4px at a 16px root).
* `PortfolioTokens.heatmapCellRadius` (3) is the only exception, and only for the 12px heatmap cells.
* Circles (`BoxShape.circle`, `CircleBorder`) are reserved for true circles (pulse dots, spinners, avatars). Cards, buttons, and panels stay on the radius knob.
* Cards: dashed border at rest, foreground at 40% on hover or press. Use `PortfolioTokens.dashLength` / `dashGap`, `PortfolioColors.border` at rest, and `PortfolioColors.borderHover` when active. `CardTheme` borders are solid; dashed cards need their own widget, not a one-off `BorderRadius`.
* Corner-bracket accent motif frames focused surfaces (scrolled nav, featured projects, clock pill, analytics). Sizes: `PortfolioTokens.cornerTickSize` (10) and `cornerTickSizeCompact` (6).

When improving UI:

* Keep the overall aesthetic consistent
* Improve clarity before adding complexity
* Prefer elegant solutions over flashy effects

---

## Design Engineer Mode

When working on frontend UI:

* Think like a senior product designer and frontend engineer
* Maintain design consistency
* Reuse existing patterns
* Improve visual hierarchy
* Improve accessibility
* Improve responsiveness
* Improve perceived performance

Before introducing a new visual pattern, check whether a similar pattern already exists in the project.

---

## Widget Rules

Prefer:

* Reusable widgets
* Composition
* Small focused widgets

Avoid:

* Duplicated UI
* Large monolithic files
* Copy-paste implementations

Use widgets already in this project, styled through `PortfolioTheme`, before adding a new one. There is no shadcn/ui or Radix layer here.

---

## Animation Rules

`PortfolioMotion` is the motion language (curves, durations, and springs ported from the site). Use Flutter animations (`AnimationController`, implicit animated widgets, `SpringDescription`) with those constants.

Preserve existing animations unless specifically requested.

New animations should:

* Feel natural
* Be performant
* Respect reduced motion via `PortfolioMotion.reduceMotion` (`MediaQuery.disableAnimations`)
* Support both themes

Avoid excessive motion.

---

## Styling Rules

Style through the theme tokens.

Prefer:

* `PortfolioColors`, including `context.portfolioColors` once the theme extension is mounted
* `PortfolioTokens` for radius, spacing, and layout widths
* `context.rem(...)` for CSS rem-derived sizes and spacing (0.8× on ≥1024px)
* `PortfolioTypography` and `Theme.of(context).textTheme`
* `ThemeData` from `PortfolioTheme`

Avoid:

* Raw `Color(0xFF...)`, magic radii, and one-off `TextStyle`s in feature widgets when a token already exists
* Per-widget corner overrides
* Duplicate spacing scales

Keep styling consistent with existing code.

---

## Dart Rules

Use strict typing.

Avoid:

* `dynamic`
* unnecessary casts

Prefer:

* explicit model classes
* reusable types
* inferred types when clear
* `const` and `final`

---

## Performance Rules

Prioritize performance.

Avoid:

* unnecessary rebuilds (`setState` over a whole screen when a small widget can own the state)
* large dependencies
* unbounded image decode sizes

Prefer:

* `const` widgets
* splitting a screen into small widgets
* `ListView.builder` / slivers for long lists
* appropriately sized images
* memoization only when a rebuild is measurably expensive

This is a client app. Keep network and parsing out of `build`.

---

## Accessibility Rules

Maintain accessibility.

Ensure:

* keyboard and focus support where the platform has a keyboard (`Focus`, visible focus)
* semantic labels (`Semantics`, `tooltip`, button names)
* text that still works when the text scaler is larger than 1
* contrast from the existing tokens

Never sacrifice accessibility for aesthetics.

---

## Content Rules

Keep section copy, project facts, stats labels, and contact details aligned with the Next.js source unless the user changes them.

The Next.js metadata, Open Graph tags, and JSON-LD stay on the website. This app keeps the same visible structure and a clear app title. Do not invent a web `<head>` layer inside Flutter.

---

## Refactoring Rules

Before major refactors:

1. Explain what will change
2. Explain why it improves the codebase
3. Explain possible risks

Prefer targeted improvements over full rewrites.

---

## Dependency Rules

Do not add dependencies unless there is a clear benefit.

Before adding a package:

* explain why it is needed
* explain alternatives, including doing it with the Flutter SDK
* explain bundle and platform impact

---

## Safe Change Policy

For major UI or architecture changes:

* create a plan first
* describe expected outcome
* wait for approval

For small fixes:

* implement directly

### Incremental Execution Rule

Do not attempt heavy or large tasks all at once.

* Break large tasks into multiple small, simple, self-contained tasks.
* Implement, verify (`flutter analyze` / tests), and confirm one task at a time instead of bundling everything into a single pass.
* Keep each step minimal so it is easy to review, test, and refine before moving to the next.

When a step changes a screen the user can see, verify that screen in a running app before calling the step done.

---

## Success Criteria

Every change should improve at least one of:

* usability
* accessibility
* maintainability
* performance
* visual quality

Without degrading existing functionality.
