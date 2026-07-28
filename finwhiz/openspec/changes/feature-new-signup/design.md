## Context

FinWhiz requires an engaging, high-conversion onboarding flow that strictly adheres to the "Systematic Clarity" design system specified in `stitch_finwhiz_ui_ux_concept`. Currently, the authentication architecture needs a cohesive 4-step registration wizard that integrates clean typography (Hanken Grotesk for headlines, Inter for functional text and labels), exact color tokens (`#004ede` primary blue, `#f7f9fb` background surface, `#191c1e` text), and smooth micro-animations. Furthermore, the flow must seamlessly transition between the existing login screen and the new sign-up wizard while preparing clean data structures and state management for immediate backend API integration once services go live.

## Goals / Non-Goals

**Goals:**
- Implement a 4-form wizard in Flutter (`SignupPage` and associated step widgets):
  - **Form 1 (Identity)**: Name and Email inputs with instant validation and a "Sign up with Google" OAuth button.
  - **Form 2 (Verification)**: Trigger an interactive OTP popup modal upon email submission to verify email address.
  - **Form 3 (Security)**: Password and password confirmation inputs with visual security indicators and toggles.
  - **Form 4 (Profile Details)**: Onboarding preferences including Country, Language, Currency selection dropdowns/pickers, and an interactive multi-select grid for "How they want to use FinWhiz".
- Provide smooth micro-animations on every button (hover glow, scale-down on press) and seamless page/step transitions (`AnimatedSwitcher` with slide and fade effects).
- Integrate smoothly with the existing `LoginScreen`, allowing users to navigate back and forth effortlessly without visual jar.
- Architect state in `SignupProvider` so that registration, OTP verification, and OAuth actions are mock-ready today and API-ready for immediate plug-and-play when backend endpoints are deployed.

**Non-Goals:**
- Production deployment of backend authentication services (handling actual email delivery of OTP or server-side OAuth token verification is out of scope until backend API release).
- Implementation of password reset or biometric authentication in this specific change.

## Decisions

### 1. State Management: Provider (`SignupProvider`) with Step-Based Navigation
- **Rationale**: Utilizing `SignupProvider` (extending `ChangeNotifier`) isolates form state across all 4 steps without coupling business logic to UI widgets. This allows form inputs (Name, Email, OTP, Password, Profile preferences) to be retained if the user navigates back and forth between steps.
- **Alternatives Considered**: Using local widget state (e.g., `StatefulWidget` passing data via callbacks) was rejected because managing state across a multi-step flow with modal popups becomes cumbersome and prone to data loss on step transitions.

### 2. OTP Verification via Modal Dialog (`OtpPopup`)
- **Rationale**: Instead of dedicating an entire static screen that disrupts user momentum, triggering an interactive OTP popup modal when the user submits Form 1 (or transitions into Form 2) keeps the identity context visible while focusing user attention on verification.
- **Alternatives Considered**: A full-screen redirect was considered but rejected to maintain the lightweight, digital-first intelligence aesthetic of Systematic Clarity.

### 3. Micro-Animations & Design System Enforcement
- **Rationale**: To achieve a state-of-the-art, premium feel, all buttons implement custom scale and shadow micro-animations (e.g., `AnimatedContainer` and `AnimatedScale` on hover/press). Color tokens, typography extensions (`SystematicClarityTheme`), and 8px border radii are applied universally to match `stitch_finwhiz_ui_ux_concept/Signup_page/DESIGN.md`.

### 4. API-Ready Network Abstract layer
- **Rationale**: In `SignupProvider`, methods like `sendOtp()`, `verifyOtp()`, `signupWithGoogle()`, and `completeRegistration()` return async futures with simulated network latency and structured error handling. When the backend is ready, replacing the internal mock timers with HTTP client requests will require zero UI code changes.

## Risks / Trade-offs

- **[Risk] State Loss During Modal Dismissal** → **Mitigation**: The OTP modal dialog is decoupled from the underlying form data; closing the modal without verifying simply keeps the user on the identity step without wiping entered Name or Email values.
- **[Risk] UI Clutter on Small Mobile Screens in Form 4 (Profile Details)** → **Mitigation**: Form 4 utilizes a scrollable container with fluid layout grids and touch-friendly 48px minimum button heights for multi-select chips.
