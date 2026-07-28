## Context

The app has an existing Login page and an offline-fallback pattern (hardcoded admin bypass + placeholder data when the API is unreachable — see archived `specs/auth` history). That existing screen is themed with the legacy `app_theme.dart` palette (`#2962FF`, `Inter`). This change **replaces that palette** for Signup (and, where shared, Login) with the **Systematic Clarity** design system defined in `stitch_finwhiz_ui_ux_concept` — the Stitch-generated FinWhiz concept already used elsewhere in the app (see FinWhiz UI/UX Concept token extraction). Signup must feel like a natural extension of Login under the *new* theme, and it must be safe to build ahead of the real backend without creating rework later.

## Goals / Non-Goals

**Goals**
- Re-theme Signup (and the shared primitives Login adopts) to **Systematic Clarity** tokens — colors, typography, spacing, and shape language sourced from `stitch_finwhiz_ui_ux_concept`, not `app_theme.dart`.
- Decouple UI from network reality via an `AuthApi` interface so Signup can be fully built, demoed, and tested pre-backend.
- Keep Login and Signup animation behavior in sync via shared widgets rather than duplicated code.

**Non-Goals**
- Defining the real backend contract/implementation (`AuthApiImpl`) — only the interface shape is fixed here.
- Phone/SMS OTP, password reset, or multi-factor auth beyond email OTP.
- A full app-wide migration off `app_theme.dart` — this change only re-themes the Auth flow (Login + Signup). Other screens stay on the legacy palette until a separate change covers them.

## Design System: Systematic Clarity (from `stitch_finwhiz_ui_ux_concept`)

> ⚠️ Values below carry over the token structure already extracted for the FinWhiz UI/UX Concept project. Confirm exact hex/spacing against your Stitch token export before implementation — flagged `TBD` where the source concept doesn't give a reliably-readable exact value.

| Token | Value | Notes |
|---|---|---|
| Primary (accent) | `TBD` — Systematic Clarity primary shade | fills pill buttons, focused input borders |
| Primary — shade 50/100/500/700 | `TBD` | scale for hover/pressed/disabled states |
| Background | `TBD` (soft off-white / cream, warmer than `#F8F9FA`) | |
| Surface (cards/inputs) | `TBD` (white, low, single-direction drop shadow) | pill/rounded-rect, not the legacy sharp corners |
| Text Primary | `TBD` (near-black, softer than `#111827`) | |
| Text Secondary | `TBD` | |
| Success / Error / Warning | carry over `#10B981` / `#EF4444` / `#F59E0B` unless the Stitch export defines its own semantic colors | keep semantic colors consistent app-wide even while accent/neutral tokens change |

**Typography:** Systematic Clarity's display/heading font per the Stitch concept (confirm family — may still be `Inter` or a paired display face per your export); headings bold with looser letter-spacing than the legacy theme; body text normal weight; buttons keep semi-bold weight but adopt the pill shape and larger tap-target height seen in the concept.

**Shape language:** rounded-pill buttons and input fields (not the legacy theme's smaller corner radius), soft single-direction drop shadows on cards, generous vertical spacing between form sections, minimal line-style iconography (Google "G" icon, checkmark, back-arrow) rather than filled icons.

**Implementation approach:** add these as a new `ThemeExtension` (e.g., `SystematicClarityTheme`) alongside the existing `ThemeData` in `app_theme.dart`, rather than overwriting the legacy tokens in place. This lets Auth screens opt into the new theme without breaking any other screen still reading the old tokens, and gives a clean seam for a later full-app migration.

## Decisions

### 1. OTP verification is popup-based and blocking
- **Decision:** A modal (`AlertDialog` / bottom sheet) triggers on email-field blur; "Create Account" stays disabled until `EmailVerificationState == verified`.
- **Alternative considered:** Inline (non-modal) verification banner. Rejected — less discoverable, and inconsistent with the "stop and confirm" weight an OTP step should carry.
- **State machine:** `idle → sending → sent → verifying → verified | failed`, owned by `SignupProvider`, not the widget, so it survives popup dismiss/reopen.

### 2. Google Signup bypasses OTP entirely
- **Decision:** OAuth-verified email is treated as trusted; success routes straight to account creation.
- **Rationale:** Re-verifying an already-verified Google email is redundant friction and inconsistent with standard OAuth UX expectations.

### 3. Shared animation widgets instead of per-page animation code
- **Decision:** Extract `AnimatedButton` (scale 0.96x + opacity dip on tap-down, spring-back ~150ms `Curves.easeOut`) and `AnimatedInputField` (border color/elevation transition on focus) into `lib/shared/widgets/`, and retrofit the existing Login button onto `AnimatedButton`.
- **Rationale:** Prevents Login/Signup visual drift; any future animation tweak is made once.
- **Trade-off:** Requires a (small, low-risk) touch to the existing Login page to adopt the shared widget.

### 4. Theme source switched from `app_theme.dart` to Systematic Clarity (`stitch_finwhiz_ui_ux_concept`)
- **Decision:** Auth screens (Signup, and Login via the shared widgets) read from a new `SystematicClarityTheme` extension, not the legacy `app_theme.dart` tokens.
- **Rationale:** Requested alignment with the FinWhiz Stitch concept; keeps Auth visually consistent with other FinWhiz screens already built against Systematic Clarity, rather than the older offline-fallback-era palette.
- **Alternative considered:** Overwrite `app_theme.dart` tokens in place app-wide. Rejected for this change — too large a blast radius; other screens haven't been reviewed against the new palette yet.
- **Trade-off:** Login and Signup will temporarily look different from any *other* still-legacy-themed screen until a follow-up change migrates the rest of the app.

### 5. Backend-agnostic via `AuthApi` interface + stub
- **Decision:** `SignupProvider` depends only on an abstract `AuthApi` (methods: `sendOtp()`, `verifyOtp()`, `signupWithEmail()`, `signupWithGoogle()`). `AuthApiStub` simulates latency (`Future.delayed`) and returns canned success/failure (e.g., OTP `"123456"` always succeeds).
- **Rationale:** Matches the codebase's existing offline-first/fallback philosophy (see `auth_provider.dart` admin bypass, `finance_provider.dart` placeholder data) — Signup should degrade the same way rather than hard-failing when the backend isn't ready.
- **Migration path:** Bind `AuthApi` to `AuthApiImpl` instead of `AuthApiStub` at the provider-setup/DI site once the backend exists. No changes required in `signup_page.dart`, `otp_popup.dart`, or `google_signup_button.dart`.

## Risks / Trade-offs

- **Risk:** Stub behavior could mask real backend edge cases (rate limits, malformed responses) until `AuthApiImpl` lands. **Mitigation:** `AuthApi` interface will define explicit error types (`OtpExpired`, `OtpInvalid`, `NetworkUnavailable`) now, so `AuthApiImpl` is forced to map real errors onto the same states the UI already handles.
- **Risk:** Retrofitting `AnimatedButton` onto the existing Login button touches shipped code. **Mitigation:** Small, isolated, purely presentational change with no logic modification — low regression risk.
- **Risk:** Exact Systematic Clarity hex/spacing values in this doc are `TBD` placeholders inferred from the Stitch concept screenshot, not read programmatically from a token export. **Mitigation:** First implementation task is to pull the authoritative values from the FinWhiz Stitch token export (or re-export via `stitch:list_design_systems` / `stitch:get_project`) before any widget code is written — see `tasks.md` §0.

## Open Questions

- Should Google signup require a follow-up "complete your profile" step, or create the account immediately with Google-provided name/email?
- Password strength rules — reuse Login's validation, or new rules for signup?
- Should OTP verification hard-block submission, or allow "verify later" with a reminder?