# Bauhaven — Brand Identity, Graphic Design & UI/UX Design Guide

> **Authoritative, portable design reference for Bauhaven.**  
> Use this document as the single source of truth when creating marketing graphics, social media visuals, flyers, posters, pitch decks, certificates, merch, websites, web applications, mobile apps, and HTML emails—or when briefing external designers and AI design tools.
>
> *Every color hex, gradient stop, SVG logo path, font, spacing token, and product rule in this guide is verified directly against Bauhaven's production repositories and brand assets.*

---

## Table of Contents

1. [Brand Overview & Identity Foundation](#1-brand-overview--identity-foundation)
2. [Brand Strategy & "One Brand, Multiple Modes"](#2-brand-strategy--one-brand-multiple-modes)
3. [Logo System & Mark Construction](#3-logo-system--mark-construction)
4. [Color System (Print, Graphics & UI)](#4-color-system-print-graphics--ui)
5. [Typography System](#5-typography-system)
6. [Brand Shapes, Patterns & Graphic Motifs](#6-brand-shapes-patterns--graphic-motifs)
7. [Photography & Art Direction](#7-photography--art-direction)
8. [Graphic Design Recipes (Social, Print, Decks, Video & Email)](#8-graphic-design-recipes-social-print-decks-video--email)
9. [UI/UX Design System (Web & Mobile)](#9-uiux-design-system-web--mobile)
10. [Voice, Tone & Microcopy](#10-voice-tone--microcopy)
11. [Brand Do's & Don'ts](#11-brand-dos--donts)
12. [Copy-Paste Developer Tokens & AI Design Brief](#12-copy-paste-developer-tokens--ai-design-brief)

---

## 1. Brand Overview & Identity Foundation

| Attribute | Official Specification |
|---|---|
| **Brand Name** | **Bauhaven** |
| **Institutional / Full Names** | Bauhaven Creative Technology / Bauhaven Computer Training Center |
| **Official Tagline** | **Creativity. Growth. Technology** |
| **Supporting Descriptor** | Empowering African Tech Talent |
| **Mission** | To bridge the gap between passion and profession through accessible, professional, and empowering design-tech education. |
| **Vision** | To become a leading design-tech school in Africa, nurturing creative potential and professional excellence. |
| **Core Values** | Continuous Learning · Collaboration · Creativity · Impact |
| **Core Offerings** | Graphic Design, UI/UX & Web Design, Web & Mobile App Development, Machine Learning / Data Science, Video Editing, Digital Marketing, Computer Automation, Studio Internships, Bootcamps, Holiday Tech Programs, and Digital Agency Services |
| **Headquarters** | Health Center Junction, Mile 4 Nkwen, Bamenda, North-West Region, Cameroon |
| **Primary Website** | `https://bauhaven.com` (`www.bauhaven.com`) |
| **Learner Hub Portal** | `https://hub.bauhaven.com` |
| **Official Contact Emails** | `info@bauhaven.com` · `admissions@bauhaven.com` · `team@bauhaven.com` |
| **Official Social Handles** | `@bauhaven` (LinkedIn: `linkedin.com/company/bauhaven`, TikTok: `@bauhaven`, YouTube: `@bauhaven`, Facebook) |
| **Local Currency & Timezone** | Central African CFA Franc (`XAF`) · West Africa Time (`UTC+01:00`) |
| **Languages** | English (Primary) & French (Bilingual Cameroon context — design layouts with ~20–25% extra text room for French translations) |

### Brand Essence in One Sentence
Bauhaven is an African creative-technology hub where bold creative expression meets disciplined, career-ready engineering—warm, ambitious, structured, and unmistakably modern.

---

## 2. Brand Strategy & "One Brand, Multiple Modes"

Bauhaven uses **one unified visual system** across marketing graphics and software products, while assigning distinct color accents to each platform so users immediately recognize where they are:

| Surface / Product | Audience | Primary Color Accent | Visual Energy |
|---|---|---|---|
| **Master Brand, Marketing & Public Website** (`bauhaven.com`, flyers, social media, pitch decks, print) | Prospective students, parents, corporate partners, community | **Full 5-color spectrum** with **Signature Red (`#D72638`)** and **Flame (`#D72638 → #F26B3B`)** leading CTAs | Expressive, warm, bold, editorial, geometric |
| **Bauhaven Hub / Academy** (`hub.bauhaven.com` & Mobile App) | Interns, students, bootcamp & holiday-program participants | **Warm Mode:** Orange (`#F26B3B`) → Gold (`#FED500`) | Encouraging, focused, clear, phone-first |
| **Bauhaven Admin Console** (Web & Mobile App) | Staff, mentors, program managers, coordinators, administrators | **Cool Mode:** Pacific Cyan Blue (`#26AAD1`) → Mint Green (`#54BE8D`) | Calm, structured, operational, high-clarity |
| **Bauhaven Finance Tracker** (Mobile App) | Finance directors & super admins | **Treasury Mode:** Mint Green (`#54BE8D`) → Gold (`#FED500`) | Precision-driven, trustworthy, dark-mode capable |
| **Transactional Emails** | Applicants, learners, staff | **5-color top spectrum bar** (`5px`) + `#FFFFFF` card on `#F8F8F8` + `#D72638` primary CTA | Clean, institutional, scannable |

---

## 3. Logo System & Mark Construction

### 3.1 Exact Anatomy of the Bauhaven Mark

The Bauhaven symbol is a **2×2 modular geometric "B" monogram** composed of four `60.01 × 60.01` tiles inside a `123.62 × 123.62` square canvas, separated by a crisp **`3.60`-unit cross gutter** (~2.9% of total width).

| Quadrant | Tile Shape (Exact Geometry) | Corner Treatment | Master Fill Gradient |
|---|---|---|---|
| **Top-Left** | Teardrop / Dome-Left | Top-left, top-right, bottom-right rounded (`r = 30`); **bottom-left 90° sharp** | **Flame:** `#D72638` → `#F26B3B` |
| **Top-Right** | Pure Square | All 4 corners **90° sharp** | **Horizon:** `#26AAD1` → `#54BE8D` |
| **Bottom-Left** | D-Shape (Semicircle Right) | Left edge **90° sharp**; right side full semicircle (`r = 30`) | **Sunrise:** `#F26B3B` → `#FED500` |
| **Bottom-Right** | Quarter-Round Leaf | Top-left, bottom-left, bottom-right **90° sharp**; **top-right rounded (`r = 30`)** | **Growth:** `#FED500` → `#54BE8D` |

> **Symbolism for Designers:** The sharp 90° architectural corners represent **structure, engineering, and discipline**, while the sweeping quarter-circles and semicircles represent **creativity, humanity, and organic growth**—together forming the letter **"B"** and the modular building blocks of a creative-tech studio.

### 3.2 Official Logo Variants

| Variant | Color Specification | Where to Use | Repository Source |
|---|---|---|---|
| **Master Full-Spectrum Mark** | 4-gradient full-color tiles | Public website, flyers, posters, social media, pitch decks, certificates, hero graphics, merch | `bauhaven-website/public/assets/logos/Logo.svg` |
| **Dark Monochrome Mark** | Solid `#1E1E1E` | Light backgrounds requiring single-ink simplicity, letterheads, stamps, embossing, B&W print | `bauhaven-website/public/assets/logos/logo_dark.svg` |
| **White Reversed Mark** | Solid `#FFFFFF` | Dark photography, `#1E1E1E` / `#111418` backgrounds, and full-bleed colored/gradient banners | Derived from `logo_dark.svg` with `fill="#FFFFFF"` |
| **Admin Blue Mark** | Solid `#26AAD1` | Bauhaven Admin Web & Mobile app icons, splash screens, internal staff docs | `Bauhaven-Admin-Web/public/logo.png` |
| **Hub Orange Mark** | Solid `#F26B3B` | Bauhaven Hub / Academy Web & Mobile app icons, student portals, learner materials | `Bauhaven-Academy-Web/public/logo.png` |
| **Finance Mint Mark** | Solid `#54BE8D` | Bauhaven Finance Tracker app icon, financial reports & receipts | `bauhaven_ft/assets/branding/logo.png` |

### 3.3 Logo Lockups, Clear Space & Sizing

- **Primary Horizontal Lockup:** `[Mark]` + `gap: 0.35× mark height` + **`Bauhaven`** (Title Case `Montserrat Bold 700`, tracking `-0.02em`, `#1E1E1E` on light or `#FFFFFF` on dark).
- **Institutional / Email Wordmark Lockup:** **`BAUHAVEN`** (`Montserrat ExtraBold 800`, uppercase, letter-spacing `+1.5px`) with optional sub-label `MILE IV, BAMENDA, CAMEROON` (`Archivo SemiBold 600`, `11px`, uppercase, `#888888`).
- **Product Sub-Brand Lockup:** `[Product-Colored Mark]` + **`Bauhaven Admin`** / **`Bauhaven Hub`** / **`Bauhaven Finance`** (`Montserrat Bold 700`).
- **Minimum Clear Space:** Maintain at least **`0.5×` the mark height** of unobstructed breathing room on all four sides.
- **Minimum Sizes:**
  - Digital UI icon-only: **`24px × 24px`** (favicon: `16px`).
  - Digital horizontal lockup: **`28px`** mark height (`120px` total width).
  - Print: **`12 mm × 12 mm`** mark-only; **`25 mm`** total lockup width.

### 3.4 Canonical Master SVG Mark (Ready to Copy into Figma / Illustrator / Web)

```xml
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 123.62 123.62" width="124" height="124">
  <defs>
    <linearGradient id="bh-horizon" x1="123.62" y1="60.01" x2="63.61" y2="0" gradientUnits="userSpaceOnUse">
      <stop offset="0" stop-color="#54BE8D"/>
      <stop offset="1" stop-color="#26AAD1"/>
    </linearGradient>
    <linearGradient id="bh-flame" x1="51.22" y1="8.79" x2="0" y2="60.01" gradientUnits="userSpaceOnUse">
      <stop offset="0" stop-color="#D72638"/>
      <stop offset="1" stop-color="#F26B3B"/>
    </linearGradient>
    <linearGradient id="bh-growth" x1="63.61" y1="123.62" x2="114.83" y2="72.4" gradientUnits="userSpaceOnUse">
      <stop offset="0" stop-color="#FED500"/>
      <stop offset="1" stop-color="#54BE8D"/>
    </linearGradient>
    <linearGradient id="bh-sunrise" x1="-4.39" y1="68" x2="46.83" y2="119.23" gradientUnits="userSpaceOnUse">
      <stop offset="0" stop-color="#F26B3B"/>
      <stop offset="1" stop-color="#FED500"/>
    </linearGradient>
  </defs>
  <rect fill="url(#bh-horizon)" x="63.61" width="60.01" height="60.01"/>
  <path fill="url(#bh-flame)" d="M60.01,30c0,16.57-13.43,30-30,30H0v-30C0,13.43,13.43,0,30,0s30,13.43,30,30Z"/>
  <path fill="url(#bh-growth)" d="M123.62,93.62v30h-60.01v-60.01h30c16.57,0,30,13.43,30,30Z"/>
  <path fill="url(#bh-sunrise)" d="M60.01,93.62c0,16.57-13.43,30-30,30H0s0-60.01,0-60.01h30c16.57,0,30,13.43,30,30Z"/>
</svg>
```

---

## 4. Color System (Print, Graphics & UI)

### 4.1 Core 7-Color Brand Palette

| Swatch Name | Token | HEX | RGB | HSL | CMYK (Print Approx.) | Primary Role |
|---|---|---|---|---|---|---|
| **Bauhaven Red** *(Crimson)* | `--bauhaven-red` | `#D72638` | `215, 38, 56` | `354°, 70%, 50%` | `0, 82, 74, 16` | Signature highlight, marketing CTAs, danger/error, spectrum start (0%) |
| **Bauhaven Orange** *(Burnt Sienna)* | `--bauhaven-orange` | `#F26B3B` | `242, 107, 59` | `16°, 88%, 59%` | `0, 56, 76, 5` | Hub/Academy primary accent, creative energy, Orange Money rail, spectrum (25%) |
| **Bauhaven Gold** *(Sun Gold)* | `--bauhaven-gold` | `#FED500` | `254, 213, 0` | `50°, 100%, 50%` | `0, 16, 100, 0` | Highlights, badges, MTN MoMo rail, geometric accents, spectrum center (50%) |
| **Bauhaven Green** *(Mint)* | `--bauhaven-green` | `#54BE8D` | `84, 190, 141` | `152°, 45%, 54%` | `56, 0, 26, 25` | Finance Tracker primary, Admin secondary, growth/income, Cash rail, spectrum (75%) |
| **Bauhaven Blue** *(Pacific Cyan)* | `--bauhaven-blue` | `#26AAD1` | `38, 170, 209` | `194°, 69%, 48%` | `82, 19, 0, 18` | Admin primary accent, info links, focus rings, Bank rail, spectrum end (100%) |
| **Bauhaven Dark** *(Eerie Black)* | `--bauhaven-dark` | `#1E1E1E` | `30, 30, 30` | `0°, 0%, 12%` | `0, 0, 0, 88` *(Rich Print: `40, 30, 30, 90`)* | Primary ink, headlines, dark marketing blocks, footers |
| **Bauhaven Light** *(Seasalt)* | `--bauhaven-light` | `#F8F8F8` | `248, 248, 248` | `0°, 0%, 97%` | `0, 0, 0, 3` | Primary light canvas, clean editorial & app backgrounds |

### 4.2 Official Brand Gradients

Use gradients for **focal moments** (hero typography highlights, primary CTA buttons, accent strips, featured promotional cards, certificate borders)—never as noisy full-page backgrounds behind long body copy.

| Gradient Name | Stops | CSS Specification | Best Usage |
|---|---|---|---|
| **Spectrum** *(Signature)* | Red → Orange → Gold → Green → Blue | `linear-gradient(90deg, #D72638 0%, #F26B3B 25%, #FED500 50%, #54BE8D 75%, #26AAD1 100%)` | `5px`–`8px` top accent bar (emails, flyers, business cards, banners, hero divider lines) |
| **Flame** | Red → Orange | `linear-gradient(90deg, #D72638 0%, #F26B3B 100%)` | Primary marketing website CTAs, admissions announcements, bold headline gradient text |
| **Sunrise** *(Hub Accent)* | Orange → Gold | `linear-gradient(135deg, #F26B3B 0%, #FED500 100%)` | Bauhaven Hub / Academy primary buttons, student highlight cards, warm promo graphics |
| **Growth** *(Finance Accent)* | Gold → Green *(or Mint → Gold)* | `linear-gradient(135deg, #54BE8D 0%, #FED500 100%)` | Bauhaven Finance Tracker hero cards, growth milestones, impact stats |
| **Horizon** *(Admin Accent)* | Blue → Green | `linear-gradient(135deg, #26AAD1 0%, #54BE8D 100%)` | Bauhaven Admin primary buttons, operational headers, tech/engineering tracks |
| **Warmth** | Red → Orange → Gold | `linear-gradient(90deg, #D72638 0%, #F26B3B 50%, #FED500 100%)` | Creative & design track banners, holiday bootcamps |
| **Cool** | Gold → Green → Blue | `linear-gradient(90deg, #FED500 0%, #54BE8D 50%, #26AAD1 100%)` | Software, AI/ML & data science track banners |

### 4.3 Neutral & Surface Ramps (Light Mode & Dark Mode)

#### Light Mode Surfaces (Default for Web, Marketing, Print & Daylight Mobile)
| Role | HEX | Usage |
|---|---|---|
| **Surface Pure** | `#FFFFFF` | Cards, dialogs, inputs, header bars, email cards |
| **Hero Warm Wash** | `#FFF9F5` | Subtle top-to-bottom marketing hero tint (`#FFFFFF → #FFF9F5`) |
| **Canvas Light** | `#F8F8F8` | Primary page & app background (`--bauhaven-light`) |
| **Surface Container Low** | `#F3F3F3` | Subtle wells, chips, table headers |
| **Border Default** | `#EAEAEA` / `#E2E8F0` | Hairline `1px` card & divider borders |
| **Border Strong** | `#CBD5E1` / `#BDBDBD` | Outlined buttons, inactive form strokes |
| **Text Muted** | `#888888` / `#9E9E9E` | Captions, timestamps, placeholders |
| **Text Secondary** | `#5A5A5A` / `#64748B` | Supporting copy, table metadata, subtitles |
| **Text Primary** | `#1E1E1E` | Headlines, body text, high-contrast labels |

#### Dark Mode Surfaces (Unified across Admin, Hub & Finance Mobile Apps + Dark Posters)
| Role | HEX | RGB | Usage |
|---|---|---|---|
| **Dark Canvas** | `#111418` | `17, 20, 24` | Primary dark app scaffold / dark poster background |
| **Dark Surface / Card** | `#1B1F27` | `27, 31, 39` | Elevated cards, app bars, panels |
| **Dark Surface Raised** | `#242935` | `36, 41, 53` | Modals, segmented controls, hover chips |
| **Dark Outline / Divider** | `#282D39` | `40, 45, 57` | `1px` hairline card borders and dividers |
| **Dark Text Primary** | `#F3F4F6` | `243, 244, 246` | Primary dark-mode ink |
| **Dark Text Secondary** | `#A0A6B2` | `160, 166, 178` | Secondary descriptions & metadata |
| **Dark Text Muted** | `#707785` | `112, 119, 133` | Captions & disabled states |

### 4.4 Semantic Status Colors (The Anti-Collision Rule)

> **CRITICAL UI RULE:** Status colors are intentionally kept **visually distinct** from product CTA accent colors so an *"Approve"* button never looks identical to an *"Approved"* badge, and a Hub orange CTA never looks identical to a *"Pending"* badge.

| Semantic State | Text / Foreground | Light Container Fill | Dark Container Fill | Rule |
|---|---|---|---|---|
| **Success / Approved / Active** | `#1B7A43` *(deep emerald)* | `#EBF8F2` *(border `#D1F0E0`)* | `#133224` | Deliberately darker than Brand Green `#54BE8D` |
| **Warning / Pending / Attention** | `#8A5A00` *(deep ochre)* | `#FAF8F5` / `#FFF8D6` *(border `#F0ECE4`)* | `#382F12` | Deliberately darker & warmer than Brand Gold `#FED500` |
| **Danger / Error / Rejected** | `#D72638` *(Bauhaven Red)* | `#FDE8EA` / `#FDF2F2` | `#381518` | Direct brand red (safe because red is not Admin/Hub's primary UI chrome) |
| **Info / Open / Link** | `#026E86` / `#26AAD1` | `#F8FBFD` / `#DDF3FA` *(border `#E5F3F7`)* | `#122E39` | High-contrast teal/cyan for informational banners |

*Accessibility rule:* **Never rely on color alone.** Every status badge, alert, and chart series must pair color with clear text and/or an icon.

### 4.5 Contrast & Readability Cheat Sheet (WCAG AA)

| Background | Safe Text Color | Avoid |
|---|---|---|
| `#FFFFFF` or `#F8F8F8` | `#1E1E1E`, `#5A5A5A`, `#D72638`, `#1B7A43`, `#8A5A00` | `#FED500` text (too bright), `#54BE8D` tiny text |
| `#FED500` (Bauhaven Gold) | **`#1E1E1E` ONLY** (14.4:1 contrast!) | White `#FFFFFF` text (fails contrast badly) |
| `#54BE8D` (Bauhaven Green) | `#1E1E1E` (for body/small text) or `#FFFFFF` (large bold ≥18px/14px bold) | Light gray text |
| `#D72638` (Bauhaven Red) | **`#FFFFFF`** (bold UI labels, buttons, headlines) | `#1E1E1E` or `#F26B3B` |
| `#F26B3B` (Bauhaven Orange) | `#1E1E1E` (small text) or `#FFFFFF` (large bold CTA ≥18px / buttons) | `#FED500` text |
| `#26AAD1` (Bauhaven Blue) | `#FFFFFF` (buttons/bold titles) or `#1E1E1E` | `#54BE8D` text |
| `#1E1E1E` or `#111418` | `#FFFFFF`, `#F3F4F6`, `#FED500`, `#54BE8D`, `#26AAD1`, `#F26B3B` | Dark `#1B7A43` or `#8A5A00` without light containers |

### 4.6 Recommended Color Proportions (60–30–10 Rule)

- **For UI & Dashboards:** `70%` Neutral surfaces (`#F8F8F8` / `#FFFFFF` or `#111418` / `#1B1F27`) · `20%` Neutral ink & borders (`#1E1E1E`, `#64748B`, `#EAEAEA`) · `10%` Single product accent pair + semantic badges.
- **For Marketing Graphics & Flyers:** `60%` Clean breathing canvas (`#FFFFFF`, `#F8F8F8`, or deep `#1E1E1E`/`#111418` for bold dark posters) · `25%` One hero brand color or gradient (`Flame`, `Sunrise`, or `Horizon`) + authentic photography · `15%` High-contrast supporting accent (e.g., `#FED500` pill highlight or `5px–8px` Spectrum bar) + crisp typography.

---

## 5. Typography System

### 5.1 Official Font Pairing (Two Typefaces Only)

Never introduce a third decorative font family. Both fonts are free, open-source Google Fonts with full Latin & French diacritic support (`é, è, ê, ç, à, ô, û`):

1. **Display & Headings — `Montserrat`** (Weights: `500 Medium`, `600 SemiBold`, `700 Bold`, `800 ExtraBold`)
   - Geometric, confident, modern sans-serif matching the Bauhaven mark's crisp circular curves and sharp edges.
   - Use for: Wordmark, poster headlines, hero titles, section headers, KPI numbers, uppercase CTA labels, and pill badges.
2. **Body & UI Copy — `Archivo`** (Weights: `400 Regular`, `500 Medium`, `600 SemiBold`, `700 Bold`)
   - Clean neo-grotesque engineered for effortless legibility on screens, print paragraphs, tables, and emails.
   - Use for: Body copy, descriptions, form labels, tables, captions, and email text.
3. **Technical / Code / Credentials (Functional Exception) — Monospace** (`SFMono-Regular, Consolas, Menlo, Courier New, monospace`)
   - Strictly for reference codes (`REF-2026-XXXXXX`), temporary passwords, OTP tokens, IDs, and tabular currency/code snippets.

*Fallback stack when Google Fonts cannot load:* `'Poppins', 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif`.

### 5.2 Graphic Design & Website Type Scale (Perfect Fifth — 1.5× Ratio)

| Role | Font | Size (Desktop / Print) | Responsive Web (`clamp`) | Weight | Line Height | Tracking |
|---|---|---|---|---|---|---|
| **Display / Poster Hero (`H1`)** | Montserrat | `81px` *(or `64–96pt` print)* | `clamp(36px, 6vw, 81px)` | `700–800` | `1.05 – 1.1` | `-0.025em` |
| **Section Headline (`H2`)** | Montserrat | `54px` | `clamp(28px, 4vw, 54px)` | `600–700` | `1.15 – 1.2` | `-0.02em` |
| **Sub-Headline (`H3`)** | Montserrat | `36px` | `clamp(22px, 3vw, 36px)` | `600` | `1.25 – 1.3` | `-0.01em` |
| **Card / Feature Title (`H4`)** | Montserrat | `24px` | `20px – 24px` | `600` | `1.35 – 1.4` | `0` |
| **Body Copy** | Archivo | `16px` *(10–11pt print)* | `15px – 16px` | `400` | `1.6` | `0` |
| **Secondary UI / Meta** | Archivo | `14px` | `14px` | `400–500` | `1.5` | `0` |
| **Caption / Label** | Archivo | `12px` | `12px` | `500–600` | `1.5` | `0.01em` |
| **Eyebrow / Micro Tag** | Montserrat | `10px – 11px` | `10px – 11px` | `700` | `1.4` | `+0.08em` (`UPPERCASE`) |

### 5.3 Product UI & Mobile App Type Scale

| Role | Font | Size | Weight | Line Height | Usage |
|---|---|---|---|---|---|
| **Page Title** | Montserrat | `24px – 26px` | `700` | `1.25` | Dashboard & screen titles |
| **Section Heading** | Montserrat | `18px – 20px` | `600–700` | `1.3` | Module sections, AppBar titles |
| **Card Title** | Montserrat | `15px – 16px` | `600` | `1.4` | Cards, list headers, dialog titles |
| **Body Default** | Archivo *(or Montserrat on mobile)* | `14px – 15px` | `400` | `1.5` | Forms, lists, details |
| **Small / Helper** | Archivo | `12px – 12.5px` | `400` | `1.45` | Field hints, timestamps |
| **Button / Tab / Chip** | Montserrat | `13px – 14px` | `600–700` | `1.2` | CTAs, filter pills, nav labels |

### 5.4 Typographic Rules
- **Left-align** body paragraphs and UI forms (never justify body text on web or flyers — it creates ugly spacing rivers).
- Keep line length to **50–75 characters** (`max-width: 640px`) for comfortable reading.
- Use **tabular numerals** (`font-variant-numeric: tabular-nums`) on financial figures (`25,000 XAF`), dates, attendance counts, and countdowns.
- Highlight **1–3 key words** in marketing headlines using Bauhaven Orange (`#F26B3B`), Red (`#D72638`), or Flame gradient text — never color entire paragraphs.

---

## 6. Brand Shapes, Patterns & Graphic Motifs

Bauhaven's graphic language is extracted directly from the geometry of the 4-tile logo mark. Use these **9 official geometric primitives** (`bauhaven-website/src/components/bauhaven-shapes/`) to frame photos, build flyer compositions, punctuate slide corners, and create branded backdrops:

### 6.1 The 9 Official Bauhaven Graphic Shapes

| Shape | Geometry Description | Derived From | Ideal Placement |
|---|---|---|---|
| **Square** | Clean 1:1 rectangle, 90° corners | Top-Right logo tile | Corner anchors, photo frames, structured stat blocks |
| **Circle** | Pure 1:1 circle | Curved radius of logo tiles | Soft focal accents behind portraits/icons, callout badges |
| **Quadrant** | 90° quarter-circle wedge (`M0 0 L100 0 A100 100 0 0 1 0 100 Z`) | Bottom-Right logo tile | Corner bleeds on posters, slide edges, hero framing |
| **D-Shape** | Flat base + full semicircle arch | Bottom-Left logo tile | Photo masks, arch cards, decorative section dividers |
| **Droplet** | Pointed teardrop petal curve | Top-Left logo tile | Dynamic directional accents, creative track visuals |
| **Leaf** | Symmetrical pointed lens curve | Curved intersections | Growth/mentorship themes, corner flourishes |
| **Leaflet** | S-curved organic ribbon leaf | Dynamic motion motif | Workshop & creative campaigns |
| **SideCurve** | Sweeping C-arc stroke | Motion accent | Connecting sections, leading eye toward CTAs |
| **Triangle** | Clean geometric triangle | Structural counterpoint | Directional indicators, tech/engineering energy |

### 6.2 The 4 Official Shape Treatments
Every Bauhaven shape can be rendered in four cohesive graphic styles:
1. **Filled (`filled`)** — Solid brand color (use at `100%` for hero focal shapes or `12%–20%` opacity for airy background layers).
2. **Outlined (`outlined`)** — Crisp `2px–4px` hollow stroke (great for overlapping photo edges without blocking faces).
3. **Concentric Rings (`ring`)** — `2–3` nested parallel outlines spaced `10px` apart (signature Bauhaven motif for tech/depth!).
4. **Diagonal Stripes (`stripes`)** — Clean 45° hatched lines clipped inside the shape (editorial poster texture).

### 6.3 Signature Brand Graphic Devices
- **The 5px Spectrum Accent Bar:** A crisp horizontal strip (`linear-gradient(90deg, #D72638 0%, #F26B3B 25%, #FED500 50%, #54BE8D 75%, #26AAD1 100%)`) anchored to the **top edge** of email cards, posters, certificates, pitch-deck cover slides, and ID cards.
- **Architectural Photo Framing:** Place real studio photos inside `8px`–`12px` rounded frames with a crisp `4px` white border, subtle soft shadow, and **1–2 Bauhaven geometric shapes peeking behind opposite corners** (e.g., Gold Circle bottom-left at `20%` opacity + Orange Outlined Square top-right at `20%` opacity).
- **Minimal Dot & Line Pattern:** Sparse circles (`r=2, 4, 6`) + short horizontal accent rules (`2px` stroke) at `8%–15%` opacity (`pattern.svg`) for subtle texture on light or dark posters.

---

## 7. Photography & Art Direction

- **Subject Matter:** Authentic, candid scenes of real African learners, interns, designers, and engineers collaborating at laptops, sketching UI/brand systems, presenting projects, and receiving mentorship.
- **Lighting & Color:** Bright, natural, warm daylight or clean studio lighting; avoid gloomy, desaturated, or heavily over-filtered stock aesthetics.
- **Cropping & Framing:** Leave clean negative space on one side of hero photographs so headlines sit cleanly without colliding with faces.
- **Text Over Photos:** Always apply a dark scrim (`linear-gradient(180deg, rgba(17,20,24,0.15) 0%, rgba(17,20,24,0.82) 100%)`) or place copy inside a crisp solid `#FFFFFF` / `#1E1E1E` card so text exceeds `4.5:1` contrast.
- **Never:** Use generic Western stock photos that feel disconnected from Cameroon/Africa, cheesy neon cyberpunk clichés, or clipped low-resolution cutouts.

---

## 8. Graphic Design Recipes (Social, Print, Decks, Video & Email)

### 8.1 Standard Canvas Dimensions & Safe Zones

| Deliverable | Dimensions | Color Space & DPI | Safe Margin |
|---|---|---|---|
| **Instagram / LinkedIn / Facebook Post (Portrait — Preferred)** | `1080 × 1350 px` (4:5) | sRGB · 72–150 DPI | `72 px` all sides |
| **Square Social Post / Carousel** | `1080 × 1080 px` (1:1) | sRGB · 72–150 DPI | `64 px` all sides |
| **Instagram Story / TikTok / Reels / WhatsApp Status** | `1080 × 1920 px` (9:16) | sRGB · 72–150 DPI | `220 px` top · `280 px` bottom · `72 px` sides |
| **YouTube Thumbnail / LinkedIn Link Banner** | `1280 × 720 px` (16:9) | sRGB · 72 DPI | `64 px` all sides |
| **OpenGraph / Website Social Share Card** | `1200 × 630 px` | sRGB · 72 DPI | `60 px` all sides |
| **Pitch Deck / Workshop Slides** | `1920 × 1080 px` (16:9) | sRGB · 150 DPI | `80 px` horizontal · `64 px` vertical |
| **Print Flyer / Poster (A4 / A3)** | `210 × 297 mm` / `297 × 420 mm` | **CMYK · 300 DPI** | `15 mm` inner margin + **`3 mm` bleed** |
| **Pull-Up Roll-Up Banner** | `850 × 2000 mm` | **CMYK · 150 DPI** | `60 mm` sides · `180 mm` bottom (roller clear zone) |
| **Certificate of Completion (Landscape A4)** | `297 × 210 mm` | **CMYK · 300 DPI** | `18 mm` inner margin + `3 mm` bleed |
| **Transactional Email Card** | `580 px` max-width on `#F8F8F8` | sRGB (100% inline CSS) | `36 px` horizontal card padding |

### 8.2 Ready-to-Use Graphic Composition Formulas

#### A. Admissions / Bootcamp / Course Announcement Flyer
1. **Top Edge:** `6px–10px` full-width **Spectrum Bar** (`#D72638 → #F26B3B → #FED500 → #54BE8D → #26AAD1`).
2. **Canvas:** Clean `#F8F8F8` (daytime editorial) OR `#111418` (bold evening/tech poster).
3. **Top Header Row:** Master Full-Spectrum Bauhaven horizontal lockup (left) + uppercase pill badge (`ENROLLING NOW` in `#FED500` fill with `#1E1E1E` bold text, right).
4. **Hero Headline:** 2–4 short lines in `Montserrat ExtraBold 800`, highlighting 1–2 keywords in Bauhaven Orange `#F26B3B` or Flame gradient.
5. **Visual Focal Point:** Real Bauhaven studio photo masked inside a **D-Shape**, **Quadrant**, or `12px`-rounded frame with `4px` white border + 2 subtle background geometric shapes (e.g., concentric ring `Circle` + `Quadrant`).
6. **Key Info Strip:** Clean bordered card (`#FFFFFF` / `#1B1F27`) showing Start Date, Duration, Tuition (`XAF`), and Location (`Mile 4 Nkwen, Bamenda`).
7. **Footer CTA Strip:** Prominent pill/button (`Apply at bauhaven.com`) in `#D72638` (white text) + WhatsApp/phone + social handles.

#### B. Social Media Carousel (Educational / Tips / Student Showcase)
- **Slide 1 (Cover):** Bold `#1E1E1E` or `#FFFFFF` canvas, big `Montserrat ExtraBold` headline (`64–76px`), `Spectrum` accent underline (`6px` tall, `96px` wide), minimal geometric corner motif, Bauhaven lockup bottom-left, swipe arrow bottom-right.
- **Slides 2–N (Content):** Consistent `#F8F8F8` canvas, numbered badge (`01`, `02`, `03` cycling through Red → Orange → Gold → Green → Blue), `Montserrat Bold` title (`38px`), `Archivo Regular` body (`24px`, max 35–45 words per slide), subtle slide indicator at bottom.
- **Final Slide (CTA):** Flame or Horizon gradient card (or `#1E1E1E` dark block with Spectrum top bar), clear single CTA (`Apply Now · bauhaven.com` or `Follow @bauhaven`).

#### C. Certificates & Official Documents
- Pure `#FFFFFF` canvas with an `8px` **Spectrum Bar** at top (or subtle architectural border in `#EAEAEA` with corner `Quadrant` watermark at `8%` opacity).
- Top centered Master Full-Spectrum Logo + `BAUHAVEN CREATIVE TECHNOLOGY` (`Montserrat ExtraBold`, tracked uppercase).
- Recipient name in large `Montserrat Bold` (`#1E1E1E`), programme title highlighted in `#26AAD1` or `#D72638`, verified ID / issue date in monospace, and crisp signature rules at bottom.

---

## 9. UI/UX Design System (Web & Mobile)

### 9.1 Spacing & Grid System (8-Point Grid)

| Token | Value | Common Usage |
|---|---|---|
| `space-xs` | `4px` | Tight icon-to-label gaps, micro padding |
| `space-sm` | `8px` | Related elements, chip gaps, compact rows |
| `space-md` | `16px` | Standard card padding (mobile), input padding, list gaps |
| `space-lg` | `24px` | Desktop card padding, grid gutters, mobile page horizontal margin |
| `space-xl` | `32px` | Section gaps, desktop shell margin |
| `space-2xl` | `48px` | Major vertical section breaks |
| `space-3xl` | `64px` | Marketing section vertical rhythm |

#### Responsive Grids & Container Widths
- **Desktop (`≥ 1025px`):** `12 columns`, `24px` gutter, `80px` page margin (marketing) / `32px` (dashboards). Max widths: `small: 640px` (Hub/reading), `medium: 1024px`, `large: 1280px`, `site: 1440px`.
- **Tablet (`600px – 1024px`):** `8 columns`, `20px` gutter, `40px` margin.
- **Mobile (`< 600px`):** `4 columns`, `16px` gutter, `24px` margin (`16px` on compact data views).

### 9.2 Border Radius & Elevation

| Element | Border Radius | Surface & Shadow Treatment |
|---|---|---|
| **Inputs & Compact Buttons** | `6px – 10px` | Crisp `1px` border (`#E2E8F0` light / `#282D39` dark); `2px` focus ring in product accent |
| **Product UI Cards** | `8px – 12px` | **Flat + Hairline Border** (`1px solid #EAEAEA` light / `#282D39` dark), minimal or zero drop shadow |
| **Marketing Cards** | `8px` (`rounded-card`) | White `#FFFFFF` with soft elevation (`0 4px 12px rgba(0,0,0,0.06)`), lifts on hover |
| **Bottom Sheets & Modals** | `12px – 16px` | Elevated overlay shadow (`0 8px 24px rgba(0,0,0,0.12)`) |
| **Badges, Filter Chips, Avatars** | `999px` (Full Pill) | Tinted semantic container + bold `11–12px` label + optional icon |

### 9.3 Component Guidelines

- **Buttons:**
  - Minimum interactive height: **`44px`** (web) / **`48px`** (mobile touch target).
  - **Primary CTA:** Filled with the surface's primary accent or gradient (Marketing: `Flame` `#D72638 → #F26B3B`; Admin: `#26AAD1 → #54BE8D`; Hub: `#F26B3B → #FED500` or solid `#F26B3B`; Finance: `#54BE8D`). Never place two competing primary CTAs side by side.
  - **Secondary:** Outlined (`1px` or `2px` neutral border, `#1E1E1E` / `#F3F4F6` text).
  - **Destructive:** Solid or outlined `#D72638` with confirmation modal for irreversible actions.
- **Status Chips & Role Badges:** Always combine a light tinted fill (e.g., `#EBF8F2`), crisp border, high-contrast semantic text (`#1B7A43`), and optional icon—never raw saturated neon fills with low-contrast text.
- **Five Required UI Data States:** Every data-driven screen must explicitly design and handle:
  1. **Loading** (clean skeletons or calm spinner, never layout jump)
  2. **Populated** (scannable hierarchy, clear primary action)
  3. **Empty** (plain-language explanation + single action to get started)
  4. **Error** (what happened + what the user can do, with retry)
  5. **Offline** (explicit offline banner + preserved local drafts where supported)
- **Motion & Accessibility:**
  - Fast UI state transitions: `150ms` ease-out.
  - Card/hover & drawer transitions: `250ms – 300ms` ease-out.
  - Marketing scroll reveals (`fadeUp`): `600ms` ease-out (`translateY(20px → 0)`).
  - Focus ring: `3px solid #26AAD1` (`outline-offset: 2px`) on keyboard `:focus-visible`.
  - Always respect `@media (prefers-reduced-motion: reduce)`.

---

## 10. Voice, Tone & Microcopy

| Principle | Good Example | Avoid |
|---|---|---|
| **Active, plain verbs** | `Apply Now`, `Approve`, `Check in now`, `Record Payment` | `Submit Form`, `Click Here`, `Proceed to Action` |
| **Consistent labels across flows** | Calling it `Enrol` on the button, dialog title, and success toast | Mixing `Register`, `Add`, and `Onboard` in the same flow |
| **Honest, actionable errors** | *"Couldn't save your attendance — check your connection and try again."* | *"Oops! Something went wrong :("* |
| **Editorial warmth (Marketing)** | *"We design, innovate, and shape the future of Africa's creatives."* | Stiff corporate jargon (*"Synergizing digital solutions"*) |
| **Direct clarity (Product UI)** | *"3 tasks due this week"* | *"Hey superstar! Let's crush your awesome tasks!"* |

---

## 11. Brand Do's & Don'ts

### Do
- **Use exact verified hex values** from Section 4 — never eyeball or substitute generic Tailwind/Material colors (`#EF4444`, `#3B82F6`) when a Bauhaven palette color applies.
- **Match the right logo variant to the surface:** Full-Spectrum for marketing/master brand; solid `#26AAD1` for Admin; solid `#F26B3B` for Hub; solid `#54BE8D` for Finance; solid `#1E1E1E` or `#FFFFFF` for monochrome needs.
- **Pair `#FED500` Gold with `#1E1E1E` dark text** for crisp, unmistakable readability.
- **Keep semantic status colors distinct from primary accents** (`#1B7A43` Success ≠ `#54BE8D` Mint; `#8A5A00` Warning ≠ `#FED500` Gold).
- **Use generous whitespace and hairline borders** so the vibrant Bauhaven colors pop with editorial confidence.
- **Stick to Montserrat + Archivo** (plus monospace only for codes/IDs).

### Don't
- **Don't stretch, skew, rotate, re-round, or rearrange** the 4 tiles of the Bauhaven monogram, or remove the cross gutter between tiles.
- **Don't put white text on Bauhaven Gold (`#FED500`)** or light pastel tints.
- **Don't flood an entire UI screen or flyer with all 5 brand colors at 100% saturation** — pick 1 primary accent pair and let neutrals (`#F8F8F8` / `#FFFFFF` / `#1E1E1E`) carry the layout.
- **Don't invent a third typeface** (no script/cursive fonts on certificates or flyers).
- **Don't use heavy blurry drop shadows or glassmorphic clutter** inside operational Admin/Hub/Finance UIs.
- **Don't rely on color alone** to communicate status, approval state, or chart categories.

---

## 12. Copy-Paste Developer Tokens & AI Design Brief

### 12.1 CSS Custom Properties (Web & Email Ready)

```css
:root {
  /* Core Bauhaven Palette */
  --bauhaven-red: #D72638;
  --bauhaven-orange: #F26B3B;
  --bauhaven-gold: #FED500;
  --bauhaven-green: #54BE8D;
  --bauhaven-blue: #26AAD1;
  --bauhaven-dark: #1E1E1E;
  --bauhaven-light: #F8F8F8;

  /* Official Gradients */
  --gradient-flame: linear-gradient(90deg, #D72638 0%, #F26B3B 100%);
  --gradient-sunrise: linear-gradient(135deg, #F26B3B 0%, #FED500 100%);
  --gradient-growth: linear-gradient(135deg, #54BE8D 0%, #FED500 100%);
  --gradient-horizon: linear-gradient(135deg, #26AAD1 0%, #54BE8D 100%);
  --gradient-spectrum: linear-gradient(90deg, #D72638 0%, #F26B3B 25%, #FED500 50%, #54BE8D 75%, #26AAD1 100%);

  /* Semantic Status Colors (Distinct from Accents) */
  --color-success: #1B7A43;
  --color-success-bg: #EBF8F2;
  --color-warning: #8A5A00;
  --color-warning-bg: #FAF8F5;
  --color-danger: #D72638;
  --color-danger-bg: #FDE8EA;
  --color-info: #26AAD1;
  --color-info-bg: #F8FBFD;

  /* Light Surfaces */
  --surface-canvas: #F8F8F8;
  --surface-card: #FFFFFF;
  --surface-border: #EAEAEA;
  --ink-primary: #1E1E1E;
  --ink-secondary: #5A5A5A;
  --ink-muted: #888888;

  /* Typography */
  --font-display: "Montserrat", -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
  --font-body: "Archivo", -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
  --font-mono: "SFMono-Regular", Consolas, "Courier New", monospace;

  /* Radii & Spacing */
  --radius-sm: 4px;
  --radius-card: 8px;
  --radius-lg: 12px;
  --radius-pill: 999px;
}

.dark {
  --surface-canvas: #111418;
  --surface-card: #1B1F27;
  --surface-raised: #242935;
  --surface-border: #282D39;
  --ink-primary: #F3F4F6;
  --ink-secondary: #A0A6B2;
  --ink-muted: #707785;
}
```

### 12.2 JSON Design Tokens (Figma Tokens Studio / Design Systems)

```json
{
  "brand": {
    "name": "Bauhaven",
    "tagline": "Creativity. Growth. Technology",
    "location": "Mile 4 Nkwen, Bamenda, Cameroon",
    "website": "https://bauhaven.com"
  },
  "color": {
    "bauhaven": {
      "red": "#D72638",
      "orange": "#F26B3B",
      "gold": "#FED500",
      "green": "#54BE8D",
      "blue": "#26AAD1",
      "dark": "#1E1E1E",
      "light": "#F8F8F8"
    },
    "semantic": {
      "success": "#1B7A43",
      "warning": "#8A5A00",
      "danger": "#D72638",
      "info": "#26AAD1"
    },
    "surface": {
      "light": { "canvas": "#F8F8F8", "card": "#FFFFFF", "border": "#EAEAEA", "ink": "#1E1E1E", "muted": "#5A5A5A" },
      "dark": { "canvas": "#111418", "card": "#1B1F27", "raised": "#242935", "border": "#282D39", "ink": "#F3F4F6", "muted": "#A0A6B2" }
    },
    "productModes": {
      "marketing": ["#D72638", "#F26B3B", "#FED500", "#54BE8D", "#26AAD1"],
      "hub": ["#F26B3B", "#FED500"],
      "admin": ["#26AAD1", "#54BE8D"],
      "finance": ["#54BE8D", "#FED500"]
    }
  },
  "typography": {
    "display": "Montserrat",
    "body": "Archivo",
    "mono": "SFMono-Regular, Consolas, Courier New, monospace",
    "scalePx": { "h1": 81, "h2": 54, "h3": 36, "h4": 24, "body": 16, "secondary": 14, "caption": 12 }
  },
  "spacing": { "base": 8, "scale": [4, 8, 16, 24, 32, 48, 64, 96, 128] },
  "radius": { "sm": 4, "card": 8, "button": 10, "lg": 12, "sheet": 16, "pill": 999 }
}
```

### 12.3 Quick-Paste Brand Brief (For AI Graphic & UI Generators)

Copy and paste the block below into Figma AI, Canva, v0, Stitch, Gemini, or any graphic/UI prompt to keep generated outputs immediately on-brand:

```text
BRAND BRIEF — BAUHAVEN ("Creativity. Growth. Technology")
- Identity: African creative-technology hub & design-tech school based in Bamenda, Cameroon (bauhaven.com). Confident, structured, warm, modern, never cluttered.
- Logo: 2x2 modular geometric "B" monogram with a thin cross gap (top-left teardrop Flame red->orange, top-right sharp square blue->green, bottom-left D-shape orange->gold, bottom-right quarter-round leaf gold->green). Monochrome product variants: Blue #26AAD1 (Admin), Orange #F26B3B (Hub), Mint #54BE8D (Finance), Dark #1E1E1E, or White #FFFFFF.
- Exact Palette: Red #D72638, Orange #F26B3B, Gold #FED500 (always pair Gold with #1E1E1E dark ink, never white), Green #54BE8D, Blue #26AAD1, Dark Ink #1E1E1E, Light Canvas #F8F8F8. Dark UI surfaces: #111418 canvas, #1B1F27 cards, #282D39 borders, #F3F4F6 ink. Semantic status: Success #1B7A43, Warning #8A5A00, Danger #D72638.
- Signature Motif: 5px–8px 5-color spectrum bar (#D72638 -> #F26B3B -> #FED500 -> #54BE8D -> #26AAD1) at the top edge + subtle low-opacity Bauhaven geometric shapes (Square, Circle, Quadrant, D-Shape, Droplet, concentric rings, 45° stripes) framing clean real-world studio photography.
- Typography: Montserrat (Bold/ExtraBold display & headings) + Archivo (Regular/Medium body & UI). Two fonts only.
- Layout & UI Style: 8pt spacing grid, generous whitespace, 8px–12px rounded cards with crisp 1px borders (#EAEAEA light / #282D39 dark), active plain-verb CTAs, WCAG AA contrast, and icon+text on all status badges.
```
