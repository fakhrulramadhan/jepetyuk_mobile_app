# JepretYuk — UI/UX Specification

Version: 1.0 | Status: implementation baseline | Units: logical pixels (dp)

## 1. Design principles

- Photo-first: the photo or preview is the primary visual element.
- Friendly Indonesian microcopy; short action verbs, no technical jargon.
- Warm, playful, modern, with a restrained retro influence.
- Functional state feedback: loading, permission denied, empty, error, success.
- Original compositions. Behance/Dribbble are for design research, not copying layouts or assets.
- Offline-first for the main flow; no login or upload in MVP.

## 2. Design tokens

### Color palette

| Token | Hex | Usage |
|---|---|---|
| `canvas` | `#FFF7EF` | Main screen background |
| `canvasDeep` | `#FDEBDA` | Section tint |
| `surface` | `#FFFFFF` | Cards, sheets, inputs |
| `surfaceTint` | `#FFF3E8` | Note and info panels |
| `ink` | `#241F1C` | Main text and icons |
| `inkSoft` | `#4A403A` | Body copy |
| `muted` | `#8A7C72` | Secondary text |
| `primary` | `#FF6B4A` | Main CTA, selected states |
| `primaryPressed` | `#E95839` | Pressed CTA state |
| `primarySoft` | `#FFE1D6` | Selected chips, nav indicator |
| `marigold` | `#F5A524` | Secondary accent, ratings |
| `jade` | `#1F8A70` | Success-adjacent accent |
| `lavender` | `#9A70E8` | Decorative accent |
| `peach` | `#FFD6B0` | Decorative surfaces |
| `batik` | `#7B4A22` | Heritage/batik accent |
| `border` | `#F0E2D6` | Borders and dividers |
| `borderStrong` | `#E3D0C0` | Disabled fills, outlines |
| `success` | `#27845A` | Successful save feedback |
| `error` | `#BE3F3F` | Errors and destructive feedback |
| `cameraBg` | `#17130F` | Camera experience background |

Three shared gradients exist as tokens: `heroGradient` (peach/coral hero),
`sunsetGradient` (coral→marigold brand mark) and `batikGradient` (brown heritage).

Use color semantically. Do not introduce one-off colors without adding a token. Maintain readable contrast, especially for small text on pastel backgrounds.

### Typography

System sans-serif (`Roboto` fallback on Android; system fallback on iOS). The app should not rely on a remote font download.

| Style | Size / line height | Weight | Use |
|---|---|---|---|
| Display | 32 / 35 dp | 800 | Home hero |
| H1 | 26 / 30 dp | 800 | Screen heading |
| H2 | 20 / 25 dp | 700 | Section and app bar title |
| Body large | 16 / 23 dp | 400 | Main explanatory copy |
| Body | 14 / 20 dp | 400 | Standard copy |
| Caption | 12 / 17 dp | 400 | Hints and metadata |
| Button | 15 / 20 dp | 700 | Primary and secondary actions |

### Spacing scale

`4, 8, 12, 16, 24, 32, 40 dp`. Standard page horizontal padding is 16 dp; home hero uses 24 dp. Maintain 8 dp minimum between unrelated touch targets. Main touch targets should be at least 48×48 dp; primary buttons are 54 dp high.

### Shape and elevation

- Small control radius: 12 dp.
- Cards: 20 dp.
- Hero/large panels: 28 dp.
- Pill CTA: 999 dp radius.
- Prefer borders and soft surfaces over heavy shadows. Use elevation only to communicate hierarchy. Shared shadows live in `JepretYukShadows` (`soft`, `lifted`).

## 3. Global components

### Primary button
- Height: 54 dp; full width when it is the main screen action.
- Fill: primary; text/icon white.
- Disabled: reduced contrast and no tap action.
- Loading: spinner replaces leading icon and label changes to a short progress phrase.

### Secondary button
- Height: 52 dp; white surface, border token, ink text.

### Icon button
- Minimum hit target: 48×48 dp.
- Use Material Symbols / Flutter Material icons consistently; avoid mixing outlined and filled styles arbitrarily.

### Cards
- Surface white; 1 dp border; radius 18 dp; internal padding 12–16 dp.
- Card taps provide pressed feedback and a clear selected state.

### Feedback
- Use snackbars for lightweight feedback and dialogs only for blocking decisions.
- Error copy states what happened and what the user can do next.
- Avoid displaying raw exception text in production UI. The prototype currently includes some raw errors in camera/editor screens; sanitize before release.

## 4. Screen specifications

### Screen 1 — Home

**Purpose:** introduce the app and start a photo session.

- Safe area; scrollable vertical content.
- Horizontal page padding: 24 dp; vertical section gap: 24–32 dp.
- Brand mark: 50×50 dp, radius 17 dp, sunset gradient; wordmark 23 dp bold; descriptor 12 dp. A `Gratis` pill sits at the trailing edge.
- Hero panel: padding 24 dp, radius 28 dp, `heroGradient`, with soft decorative blobs behind the content.
- Eyebrow label: 10–11 dp uppercase, letter spacing around 1 dp, white translucent pill.
- Hero headline: 34 dp, 800 weight, max 2 lines.
- Decorative photo strip: three overlapping strips fanned out (116 dp wide each), not interactive.
- Main CTA: full width, 54 dp high, followed by a reassurance line.
- Quick actions: two equal-width cards, 20 dp radius, 16 dp padding, tinted icon tiles.
- "Lagi hits minggu ini": horizontal carousel of five `TemplateThumbnail` previews.
- "Cara kerjanya": three-step row (Jepret → Pilih gaya → Simpan).

**States:** default; start action tapped; tips sheet open; about dialog open.

**Interactions:** `Mulai Jepret` opens Camera. `Lihat template` / `Lihat semua` opens template gallery in browse-only mode. Tips opens a bottom sheet. About opens app information.

**Accessibility:** all icon-only buttons have tooltips/semantic labels; do not rely on color alone to communicate an action.

### Screen 2 — Camera

**Purpose:** capture one to four photos with an automatic countdown.

- Dark camera surface: `#191716` to focus attention on preview.
- App bar height follows platform defaults; white foreground.
- Preview fills available height, inset 16 dp, radius 28 dp.
- Status pill: top/left 16 dp inset, black translucent surface, pill radius.
- Countdown: 112×112 dp circle, 3 dp white border; numeral 58 dp bold.
- Photo-count selector: 4 chips, 40–48 dp minimum height, 10 dp gap.
- Shutter: 78×78 dp outer circle, 3 dp white border, 6 dp inset, coral inner circle.
- Camera switch/reset hit target: minimum 48×48 dp.

**States:** initializing; permission required; ready; countdown 3→2→1; capturing; capture error; camera unavailable; switching camera.

**Interactions:** select 1–4 photos before capture; tap shutter to start the complete session; switch front/back camera; retry camera initialization after error. While capture is active, disable controls to avoid race conditions.

**Feedback:** show `Foto n dari total`; show countdown; explain permission failures and offer retry/settings guidance. Do not show the raw exception in the production build.

**Lifecycle:** handle app pause/resume and dispose camera resources. Test lock screen, incoming call, and navigating away while camera is open.

### Screen 3 — Template Gallery

**Purpose:** select a layout and visual style after capture, or browse template examples from Home.

- Page padding: 20 dp.
- Heading: 24 dp bold; supporting copy 14 dp muted; `16 desain` count pill on the trailing edge.
- Collection filter chips (sticky row): Semua / Modern / Floral / Batik / Fun, pill-shaped `ChoiceChip`s.
- Grid: two columns, 14 dp horizontal and 16 dp vertical gap, 0.62 card aspect ratio.
- Card radius: 20 dp; padding 10 dp.
- Preview strip: larger thumbnail with 14 dp radius, gradient background, soft drop shadow, and floral/batik motif background; selected state uses 2 dp coral border. Badge chips (`HITS`, `BARU`, `FAVORIT`) float at the top-right of the preview.
- Template title: 14 dp bold; subtitle 11–12 dp muted with a photo-count icon.

**States:** browse-only (no photos); photo session ready; selected template; filtered collection; empty/error if template manifest fails.

**Interactions:** tapping a template with a photo session opens Editor. Browsing from Home without photos displays a friendly message that a session is needed before applying a template. Filter chips re-scope the grid without leaving the screen.

**Template collections:** 16 data-driven designs in four collections —
- Modern: Jakarta Neon, Mono Studio, Bandung Pastel, Bali Sunset, Laut Biru, Struk Kopi.
- Floral: Blossom Cream, Rosé Garden, Tropical Bloom.
- Batik/heritage: Batik Kawung, Batik Parang, Mega Mendung, Wayang Klasik, Tenun Nusantara.
- Fun: Kafe Kita, Pasar Senja.

Expand by adding data-driven definitions (`PhotoTemplate`) and a `TemplatePattern` / `FrameShape` value rather than copying screen widgets. Every template carries `background`+`backgroundEnd` (gradient), `frame`, `accent`, `accentSoft`, `header`, `tagline`, `footerNote`, `badge` and `frameShape`.

### Screen 4 — Editor

**Purpose:** preview the composition and change the template before final export.

- Page padding: 20 dp.
- Heading: 24 dp bold; subtitle 14 dp muted with an accent dot and the active template name. Photo count pill in the app bar.
- Preview panel: white surface, 12 dp padding, 28 dp radius, `soft` shadow; use `Expanded`/available-height constraints for smaller devices.
- Template selector: horizontal cards, 112×158 dp, 10 dp gap, using the shared `TemplateThumbnail` preview.
- Selected card: animated 2 dp coral ring plus coral label; unselected label is `inkSoft`.
- Main CTA: full width, 54 dp high, `Lihat hasil akhir`.

**States:** rendering; preview ready; rendering error; selected template; navigating to final preview.

**Interactions:** selecting another template re-renders the preview using the original captured files; the source photos remain unchanged. `Lihat hasil akhir` opens Final Preview.

**MVP limitation:** crop controls, filters, text, and stickers are explicitly deferred. The initial vertical slice validates capture → template composition → export first.

### Screen 5 — Final Preview

**Purpose:** confirm, save, and share the final image.

- Page padding: 20 dp horizontal, 4 dp top, 20 dp bottom.
- Heading row: 28 dp bold with a green `Selesai` status pill.
- Preview panel: 18 dp radius image with `lifted` shadow, wrapped in a white 24 dp radius card; responsive to short screens.
- Save CTA: full width, 54 dp high.
- Share CTA: full width, 52 dp high, outlined.
- Return-home text action: 48 dp minimum hit target.

**States:** ready; saving; saved; save permission denied; storage failure; share sheet open; share failure.

**Interactions:** Save writes the composed image to the device gallery in a `JepretYuk` album where supported. Share opens the native share sheet with the final image. Success feedback appears only after the platform plugin confirms success.

## 4a. Composition rendering

The exported strip mirrors the on-screen thumbnail so what users preview is what they get:

- Background: vertical gradient from `background` to `backgroundEnd`.
- Motif: painted with `accent` + `accentSoft` (floral, tropical, kawung, parang, mega mendung, wayang gunungan curl, tenun diamond, polkadot, terrazzo).
- Header: centered uppercase title on a soft background plate (motif templates only), with an italic-style tagline beneath it.
- Photo slots: rounded corners per `FrameShape` (rounded/sharp/polaroid/arch) applied via a luminance mask, framed by a `frame`-colored plate.
- Footer: accent rule, `JEPRETYUK` (or the event name), then `footerNote`.

## 5. Navigation map

Home → Camera → Template Gallery → Editor → Final Preview → Home.

Home → Template Gallery is browse-only until the user captures photos. Back navigation should preserve the active photo session while the user remains in the capture/edit flow.

## 6. Responsive behavior

- Use `SafeArea`, scrollable content, and flexible constraints.
- Avoid assuming one fixed device size.
- Camera preview should preserve camera aspect ratio and crop only as required by the viewport.
- Editor/final preview must fit smaller devices without hiding primary actions.
- Test compact Android devices, modern iPhones, display zoom, and large text settings.

## 7. Reference and originality policy

Behance and Dribbble are inspiration sources for visual hierarchy, product patterns, and interaction conventions. Do not copy any single reference's distinctive composition, illustrations, assets, exact color system, or proprietary interaction sequence. Create an original design token set, original components, and JepretYuk-specific copy. Keep a short design decision log documenting why the chosen patterns fit the product.
