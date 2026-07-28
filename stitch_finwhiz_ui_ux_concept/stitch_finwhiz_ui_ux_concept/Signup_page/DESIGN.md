---
name: FinWhiz Design System
colors:
  surface: '#f7f9fb'
  surface-dim: '#d8dadc'
  surface-bright: '#f7f9fb'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f4f6'
  surface-container: '#eceef0'
  surface-container-high: '#e6e8ea'
  surface-container-highest: '#e0e3e5'
  on-surface: '#191c1e'
  on-surface-variant: '#434655'
  inverse-surface: '#2d3133'
  inverse-on-surface: '#eff1f3'
  outline: '#737687'
  outline-variant: '#c3c5d8'
  surface-tint: '#0050e3'
  primary: '#004ede'
  on-primary: '#ffffff'
  primary-container: '#2d68ff'
  on-primary-container: '#fffcff'
  inverse-primary: '#b5c4ff'
  secondary: '#1d4ed8'
  on-secondary: '#ffffff'
  secondary-container: '#4069f2'
  on-secondary-container: '#fffbff'
  tertiary: '#a13b00'
  on-tertiary: '#ffffff'
  tertiary-container: '#ca4c00'
  on-tertiary-container: '#fffcff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dce1ff'
  primary-fixed-dim: '#b5c4ff'
  on-primary-fixed: '#00164e'
  on-primary-fixed-variant: '#003cae'
  secondary-fixed: '#dce1ff'
  secondary-fixed-dim: '#b7c4ff'
  on-secondary-fixed: '#001551'
  on-secondary-fixed-variant: '#0039b5'
  tertiary-fixed: '#ffdbcd'
  tertiary-fixed-dim: '#ffb597'
  on-tertiary-fixed: '#360f00'
  on-tertiary-fixed-variant: '#7e2c00'
  background: '#f7f9fb'
  on-background: '#191c1e'
  surface-variant: '#e0e3e5'
typography:
  headline-xl:
    fontFamily: Hanken Grotesk
    fontSize: 36px
    fontWeight: '800'
    lineHeight: 44px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Hanken Grotesk
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 36px
    letterSpacing: -0.01em
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
  label-sm:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
  container-max: 1200px
  gutter: 1.5rem
  margin-mobile: 1rem
---

## Brand & Style
The brand personality for this design system is built on "Systematic Clarity." It balances the high-trust requirements of the fintech industry with a modern, approachable vibrancy. The aesthetic is rooted in **Corporate / Modern** principles, prioritizing legibility, generous whitespace, and a high-energy primary blue that signals innovation and movement.

The target audience consists of financially conscious individuals and small business owners who value efficiency and professional reliability. The UI should evoke a sense of calm control, security, and digital-first intelligence.

## Colors
The palette is dominated by a vibrant "Electric Blue" primary, used for critical actions and brand identity. This is supported by a sophisticated neutral scale that uses cool grays to maintain a clean, "airy" feel.

- **Primary:** The core brand blue, used for primary buttons, logos, and active states.
- **Surface:** A very light neutral background (#F8FAFC) ensures content feels light and separated from the frame.
- **Typography:** Deep slate for headlines to ensure accessibility, and a softer medium-gray for secondary text and placeholders to establish hierarchy.

## Typography
The system employs a dual-font strategy. **Hanken Grotesk** is used for brand-level headlines to provide a sharp, contemporary edge. **Inter** is used for all functional body text and interface labels due to its exceptional legibility in data-dense financial environments.

Headlines use heavy weights (Bold/ExtraBold) to anchor the page, while body text maintains a standard weight for long-form readability. Vertical rhythm is strictly enforced with a 4px baseline grid.

## Layout & Spacing
This design system utilizes a **Fixed Grid** for desktop and a **Fluid Grid** for mobile devices. The layout is centered around a 12-column structure on desktop with significant vertical breathing room to reduce cognitive load during financial tasks.

- **Desktop:** 12 columns, 24px gutters, max-width of 1200px.
- **Mobile:** 4 columns, 16px gutters, 16px side margins.
- **Rhythm:** All spacing (padding/margins) should be increments of 8px (0.5rem) to maintain mathematical harmony.

## Elevation & Depth
The system uses **Tonal Layers** and **Low-Contrast Outlines** rather than aggressive shadows. This creates a flat, professional look that feels "baked into" the screen.

- **Level 0 (Background):** #F8FAFC.
- **Level 1 (Cards/Inputs):** Pure White (#FFFFFF) with a 1px solid border (#E2E8F0).
- **Interaction:** On hover, primary buttons utilize a subtle 4px blur shadow tinted with the primary blue color (opacity 15%) to indicate "lift" without appearing heavy.

## Shapes
The shape language is consistently **Rounded**. This softens the "serious" nature of finance and makes the application feel more modern and user-friendly.

- **Standard Elements:** 0.5rem (8px) radius for input fields, buttons, and small cards.
- **Large Containers:** 1rem (16px) for main content modules.
- **Icons:** Icons should utilize rounded caps and joins to match the component radius.

## Components
Consistent component styling is vital for the professional feel of the design system.

- **Buttons:** Primary buttons are full-width in mobile contexts, using the Primary Blue background and White bold text. Height should be a minimum of 48px to be touch-friendly.
- **Input Fields:** Use a 1px border (#E2E8F0) with a 12px horizontal padding. Icons (e.g., Email, Lock) are placed on the left, rendered in Text Secondary (#64748B). Active states switch the border color to Primary Blue.
- **Typography Links:** Text-based links use the Primary Blue color without an underline, appearing only on hover to maintain a clean interface.
- **Form Elements:** Vertical stacking is preferred with a 16px gap between input groups to maintain clarity.