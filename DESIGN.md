---
name: ShopLite
colors:
  primary: "#3D5AFE"
  on-primary: "#FFFFFF"
  accent: "#FF7A00"
  background: "#F7F8FA"
  surface: "#FFFFFF"
  on-surface: "#111827"
  on-surface-variant: "#6B7280"
  outline: "#E5E7EB"
  image-background: "#F1F3F6"
  success: "#16A34A"
  error: "#DC2626"
  dark-primary: "#8C9EFF"
  dark-accent: "#FFA040"
  dark-background: "#0F1115"
  dark-surface: "#1A1D23"
  dark-on-surface: "#F3F4F6"
  dark-on-surface-variant: "#9CA3AF"
  dark-outline: "#2A2E35"
  dark-success: "#4ADE80"
  dark-error: "#F87171"
typography:
  headline: { fontFamily: "Inter", fontSize: 24px, fontWeight: 700, lineHeight: 32px }
  title:    { fontFamily: "Inter", fontSize: 18px, fontWeight: 600, lineHeight: 26px }
  body:     { fontFamily: "Inter", fontSize: 16px, fontWeight: 400, lineHeight: 24px }
  label:    { fontFamily: "Inter", fontSize: 14px, fontWeight: 500, lineHeight: 20px }
  caption:  { fontFamily: "Inter", fontSize: 12px, fontWeight: 400, lineHeight: 16px }
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
  xxl: 32px
rounded:
  sm: 8px
  md: 12px
  lg: 16px
  xl: 24px
---

# ShopLite Design System

## Visual theme
A modern, clean shopping app for Android. Calm and trustworthy: generous white space,
soft shadows, product photos on light grey backgrounds. Based on Material 3.
Screen frame: 412 x 915 (Pixel 7).

## Color usage
- Primary: main buttons, active tab, links, selected chips.
- Accent: prices, discount and sale badges, cart badge. Never for large areas.
- Rating stars also use accent.
- Background: screen background. Surface: cards, sheets, app bar, bottom navigation.
- On-surface: main text. On-surface-variant: secondary text, placeholders, icons.
- Outline: input borders and dividers.
- Success: in stock, delivered, discount amounts. Error: validation errors, out of stock, log out.
- Stock status: "In Stock" in success, "Low Stock" in accent, "Out of Stock" in error with the Add to cart button disabled.

## Typography
Inter everywhere.
- Headline: screen titles.
- Title: section titles, product name on the detail screen, prices, totals.
- Body: paragraphs and input text.
- Label: buttons, chips, tabs, product names on cards.
- Caption: hints, dates, helper text, version text.

## Layout
- 8 px grid, with 4 px for fine adjustments.
- Screen padding: 16 px left and right.
- 24 px between sections, 12 px between list items.
- Product grid: 2 columns with a 12 px gap.

## Components
- Primary button: full width, 52 px tall, 12 px radius, primary fill, white label text.
  Disabled: outline fill with on-surface-variant text.
- Secondary button: 52 px tall, 12 px radius, 1 px outline border, primary label text.
- Text field: 52 px tall, 12 px radius, 1 px outline border, 16 px horizontal padding,
  leading icon in on-surface-variant. Focused: 2 px primary border.
  Error: error border with an error message in caption below the field.
- Error alert: error border, light error tint fill, error icon and message.
- Product card: surface fill, 16 px radius, soft shadow, square image on image-background,
  12 px inner padding; name (label, max 2 lines), rating (caption, accent star), price (title, accent).
- Category chip: 36 px tall, 8 px radius. Selected: primary fill, white text.
  Unselected: surface fill, outline border.
- Removable chip (recent searches): unselected chip style with a small close icon.
- Bottom navigation: surface fill, 3 items (Home, Cart with item badge, Profile),
  active item in primary with a filled icon, inactive items outlined in on-surface-variant.
- Badge: accent fill, white caption text, 8 px radius.
- Status chip: caption text on a 10% tint of its color. "Delivered" in success, "In progress" in primary.
- "Live" chip: success dot with "Live"; grey dot with "Reconnecting..." when the connection is down.
- Order timeline: done steps as success check circles, the current step in primary,
  upcoming steps as outline circles with on-surface-variant text.
- Quantity stepper: outline border, 8 px radius, minus and plus icons, value in label style.
- Bottom sheet: surface fill, 24 px top corner radius, drag handle and close button.
- Offline banner: full width, on-surface fill with white caption text and a wifi-off icon.
- Skeleton placeholders: image-background color (dark-outline in dark mode), same shapes and radii as the real content.

## Elevation
Cards use one soft shadow (0 2 8, black at 6%). No heavy shadows.
In dark mode, separate layers with surface colors instead of shadows.

## Icons and images
Outlined Material icons at 24 px. Product images sit on image-background, fully visible (not cropped).
Illustrations sit on a rounded tile in image-background color (drawn in code, not part of the image).

## States
Every list screen has a loading skeleton, an empty state (illustration + message + action)
and an error state (illustration + message + Retry button).

## Rules
- One primary button per screen.
- No gradients and no colors outside this palette.
- Never hard-code values in code; use these tokens.