---
name: Systematic Clarity
colors:
  surface: '#faf8ff'
  surface-dim: '#d9d9e5'
  surface-bright: '#faf8ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f3f3fe'
  surface-container: '#ededf9'
  surface-container-high: '#e7e7f3'
  surface-container-highest: '#e1e2ed'
  on-surface: '#191b23'
  on-surface-variant: '#434655'
  inverse-surface: '#2e3039'
  inverse-on-surface: '#f0f0fb'
  outline: '#737686'
  outline-variant: '#c3c6d7'
  surface-tint: '#0053db'
  primary: '#004ac6'
  on-primary: '#ffffff'
  primary-container: '#2563eb'
  on-primary-container: '#eeefff'
  inverse-primary: '#b4c5ff'
  secondary: '#006b5f'
  on-secondary: '#ffffff'
  secondary-container: '#6df5e1'
  on-secondary-container: '#006f64'
  tertiary: '#943700'
  on-tertiary: '#ffffff'
  tertiary-container: '#bc4800'
  on-tertiary-container: '#ffede6'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dbe1ff'
  primary-fixed-dim: '#b4c5ff'
  on-primary-fixed: '#00174b'
  on-primary-fixed-variant: '#003ea8'
  secondary-fixed: '#71f8e4'
  secondary-fixed-dim: '#4fdbc8'
  on-secondary-fixed: '#00201c'
  on-secondary-fixed-variant: '#005048'
  tertiary-fixed: '#ffdbcd'
  tertiary-fixed-dim: '#ffb596'
  on-tertiary-fixed: '#360f00'
  on-tertiary-fixed-variant: '#7d2d00'
  background: '#faf8ff'
  on-background: '#191b23'
  surface-variant: '#e1e2ed'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  headline-md:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  title-lg:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '500'
    lineHeight: 28px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  2xl: 48px
  3xl: 64px
  gutter: 24px
  margin-mobile: 16px
  margin-desktop: 40px
---

## Brand & Style
The design system is rooted in the **Corporate / Modern** aesthetic, prioritizing precision, reliability, and functional elegance. It is engineered for professional environments where clarity of information and ease of navigation are paramount. 

The visual language is intentional and systematic, utilizing a balanced mix of generous whitespace and structured layouts to evoke a sense of calm authority. By adhering to a rigorous logic in color and typography, the design system ensures a trustworthy user experience that feels both contemporary and timeless. It avoids unnecessary ornamentation, focusing instead on high legibility and intuitive interaction patterns.

## Colors
The color palette is built on a foundation of professional neutrals and vibrant, functional accents using standard Tailwind CSS scales. 

- **Primary & Secondary:** The core of the visual identity uses Blue-600 for primary actions and Teal-500 for secondary highlights, providing a refreshing but disciplined contrast.
- **Surface & Background:** A clean separation is maintained between the page background (Slate-50) and content containers (White), creating subtle depth without relying on heavy shadows.
- **Typography:** Hierarchy is established through Slate-900 for high-contrast headings and Slate-500 for auxiliary information.
- **Feedback:** Semantic colors for success, danger, and warning follow industry standards to ensure immediate user recognition and safety.

## Typography
The design system utilizes **Inter** across all levels to maintain a systematic, utilitarian feel. Inter’s tall x-height and neutral character make it exceptionally readable in data-heavy environments.

Headlines use semi-bold and bold weights with slightly tightened letter-spacing to create a strong visual anchor. Body text is optimized for long-form reading with a 1.5x line-height ratio. For mobile devices, large headlines scale down to prevent awkward line breaks while maintaining their relative prominence.

## Layout & Spacing
The design system employs a **12-column fixed grid** for desktop layouts (max-width: 1280px) and a fluid 4-column grid for mobile devices. 

All spacing is derived from a 4px baseline, with most components utilizing 8px (sm) or 16px (md) increments for internal padding. This "8-point grid" philosophy ensures vertical rhythm and consistent alignment across all views. Gutters are fixed at 24px to provide enough breathing room between content columns, while page margins scale from 16px on mobile to 40px or more on larger displays to prevent content from touching the edges of the viewport.

## Elevation & Depth
Depth in the design system is communicated through **Tonal Layers** and subtle **Ambient Shadows**. 

Instead of heavy black shadows, the system uses low-opacity Slate-tinted shadows to maintain a clean, modern look. 
- **Level 0 (Flat):** Used for the Slate-50 background.
- **Level 1 (Surface):** White cards with a 1px Slate-200 border. No shadow.
- **Level 2 (Raised):** Used for interactive elements like hover states or dropdowns. Features a soft shadow: `0 4px 6px -1px rgba(15, 23, 42, 0.1)`.
- **Level 3 (Overlay):** Used for modals and dialogs. Features a deep, diffused shadow: `0 20px 25px -5px rgba(15, 23, 42, 0.1)`.

## Shapes
The design system adopts a **Rounded** shape language to soften the corporate aesthetic and make the interface feel more approachable. 

The base unit for component corners is **0.5rem (8px)**. This applies to standard buttons, input fields, and small cards. For larger containers and sections, the `rounded-lg` (16px) or `rounded-xl` (24px) tokens should be used to create a clear visual hierarchy of containment. Consistency in corner radii is critical to maintaining the professional, systematic feel of the UI.

## Components

- **Buttons:** Primary buttons use the Blue-600 background with white text. Secondary buttons use a Slate-200 border and Slate-900 text. Hover states should involve a slight darkening of the background color (e.g., Blue-700).
- **Input Fields:** Use a White surface with a 1px Slate-200 border. Focus states must use a 2px Blue-600 ring with an offset.
- **Cards:** Cards are White with a 1px Slate-200 border and 1rem (16px) corner radius. Use Slate-900 for titles and Slate-500 for body text within the card.
- **Chips/Badges:** Use a subtle background (e.g., Teal-50) with high-contrast text (Teal-700) and a full pill-shape radius for status indicators.
- **Lists:** Use Slate-200 dividers between items. Interactive list items should feature a Slate-50 background on hover.
- **Checkboxes/Radios:** Use Blue-600 for the selected state. Ensure the hit area is at least 44x44px for accessibility.
- **Modals:** Centered on screen with a Slate-900 overlay at 50% opacity. Headers should be clearly separated with a Slate-200 bottom border.