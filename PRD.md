# Product Requirements Document — JepretYuk

**Version:** 1.0 · **Status:** MVP baseline · **Platforms:** Android and iOS · **Framework:** Flutter

## 1. Product summary

JepretYuk is a mobile photo-booth app for casual users. Users capture 1–4 photos in sequence, arrange them in a photo strip/collage template, preview the result, and save or share it. The MVP is local-first and does not require login, a backend, or paid AI APIs.

**Vision:** Make everyday moments into photos worth keeping.

## 2. Goals

- Deliver the full capture → template → composition → gallery export journey.
- Ship at least eight local templates for the first public MVP; this starter currently contains four starter styles.
- Support 1, 2, 3, or 4 photos per session.
- Work offline for the core flow.
- Keep source photos unchanged when changing templates.
- Create an original design system inspired by broad design patterns, not copied from Behance/Dribbble projects.

## 3. Target users

- Casual users taking photos alone, with friends, or family.
- Users who like Korean, retro, Polaroid, pastel, and scrapbook aesthetics.
- People making photos for birthdays, graduation, trips, and other events.

## 4. MVP features

### Must have

1. Home screen with primary action.
2. Camera preview and front/back switch.
3. Countdown and sequential capture for 1–4 photos.
4. Retake by repeating a session.
5. Template gallery with data-driven template definitions.
6. Template composition using captured source photos.
7. Preview before saving.
8. Save image to device gallery.
9. Share final image via native share sheet.
10. Permission, loading, empty, and error states.
11. Core flow available offline.

### Later

- At least four additional templates beyond the four prototype styles.
- Crop controls, filters, text, stickers, favorites, history, and template packs.
- Optional print integrations or AI effects after MVP validation.

### Out of scope for MVP

Login, cloud upload, social feed, payments, AI image generation, cloud background removal, and template marketplace.

## 5. Primary journeys

### Capture and export

Home → Start → choose photo count → camera permission → countdown and capture → choose template → preview composition → final preview → save/share.

### Change template

Editor → select another template → re-render using original captured files → final preview. Changing a template must not trigger new captures.

### Error recovery

- Camera denied: explain why camera is needed and offer retry/settings guidance.
- Capture failure: retain the ability to retry without force-closing the app.
- Export failure: retain the rendered image and offer another save attempt.
- Missing temporary file: show a recoverable message and offer to restart capture.

## 6. UX and design requirements

See `UI_UX_SPEC.md` for per-screen sizes, spacing, colors, typography, states, and interactions. Core principles are photo-first, friendly Indonesian copy, simple defaults, accessible touch targets, and consistent components.

Reference projects are used to study design hierarchy and interaction conventions only. Do not copy distinctive compositions, assets, illustrations, or exact layouts. Create original tokens, components, copy, and interactions for JepretYuk.

## 7. Technical requirements

- Flutter/Dart for Android and iOS.
- Local image composition; no required backend.
- Camera and media/gallery access requested only when needed.
- Separate presentation, business logic, and platform services.
- Preserve source photos while generating separate final output.
- Use the same composition rules for preview and export.
- Avoid blocking UI during image rendering.
- Keep temporary-file cleanup separate from final exported files.

## 8. Acceptance criteria

- User can capture 1–4 photos on a supported device.
- Camera switch and lifecycle transitions do not leave the camera stuck.
- Captures preserve their order.
- Every selectable template has the correct number of photo slots.
- Changing template does not modify source photos or re-capture.
- Exported image opens in the device gallery and matches the preview layout.
- Share sheet receives the final image file.
- Failure states provide a clear next action.
- Main journey passes integration tests on physical Android and iOS devices.

## 9. Success metrics

Initial validation targets (not existing measured results):

- ≥90% of usability-test participants complete the main flow without help.
- No known critical/high-severity bugs at release candidate.
- No loss of captured source images when switching templates.
- Core journey works offline after installation and permissions are granted.

## 10. Risks

- Camera plugin behavior varies by device/OS: validate on physical devices.
- Preview/export mismatch: share a deterministic composition service.
- High memory usage: bound image dimensions and avoid retaining unnecessary decoded copies.
- Naming/trademark conflicts: check app stores and trademark databases before release.
- Generic/copied design: maintain original design tokens, components, and a design decision log.

## 11. Definition of done

All must-have features implemented; tests pass; no critical/high bugs remain; camera, gallery save, and sharing validated on target devices; permission and privacy copy reviewed; assets have suitable licenses; setup/build instructions are documented.
