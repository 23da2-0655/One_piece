# Design System: The Editorial Monolith

## 1. Overview & Creative North Star
**Creative North Star: "The Curated Precision"**

This design system is engineered to move beyond traditional e-commerce "grids" and into the realm of high-end digital editorial. For the young, fashion-forward demographic in Sri Lanka, the experience must feel like a premium boutique—exclusive, intentional, and whisper-quiet. 

We break the "template" look by utilizing **intentional asymmetry** and **tonal depth**. By avoiding standard dividers and rigid borders, we allow the products to breathe. The layout relies on "active white space," where the gaps between elements are as important as the elements themselves. This isn't just a shop; it’s a curated gallery of masculine style.

---

## 2. Colors & Surface Philosophy
The palette utilizes a high-contrast foundation of Black and White, punctuated by the prestige of Gold (`#D4AF37`) and the sophistication of tiered greys.

### The "No-Line" Rule
**Borders are prohibited for sectioning.** To define space, designers must use background color shifts. For example, a `surface-container-low` section sitting on a `surface` background creates a natural, soft boundary that feels architectural rather than mechanical.

### Surface Hierarchy & Nesting
Treat the UI as a series of physical layers. Use the surface-container tiers to define importance:
*   **Base Layer:** `surface` (#f9f9f9) for the primary canvas.
*   **Floating Elements:** Use `surface-container-lowest` (#ffffff) for product cards to make them "pop" against the light grey base.
*   **In-Page Grouping:** Use `surface-container` (#eeeeee) for secondary information blocks like "Size Guides" or "Shipping Info."

### The "Glass & Gold" Rule
To elevate the brand, use **Glassmorphism** for navigation bars and floating action menus. Use semi-transparent `surface` colors with a `backdrop-filter: blur(20px)`. Main CTAs should utilize a subtle gradient from `secondary` (#735c00) to `secondary_fixed_dim` (#e9c349) to provide a metallic, satin-like luster that flat hex codes cannot achieve.

---

## 3. Typography: The Editorial Voice
We utilize two distinct sans-serifs to create a "High-Low" fashion tension.

*   **Display & Headlines (Epilogue):** This is our "Statement" font. It is bold, modern, and architectural. Use `display-lg` for hero sections with tight letter-spacing (-0.02em) to mimic luxury magazine mastheads.
*   **Body & Labels (Manrope):** This is our "Functional" font. It is highly legible and clean. Use `body-md` for product descriptions and `label-sm` (all caps with +0.1em tracking) for category tags to maintain a "designer label" aesthetic.

---

## 4. Elevation & Depth
We eschew traditional "Drop Shadows" in favor of **Tonal Layering**.

*   **The Layering Principle:** Depth is achieved by stacking. A `surface-container-lowest` card placed on a `surface-container-low` section creates a sophisticated "lift" without visual clutter.
*   **Ambient Shadows:** For floating elements (Modals, Hover states), use a multi-layered shadow:
    *   `box-shadow: 0 4px 20px rgba(26, 28, 28, 0.04), 0 10px 40px rgba(26, 28, 28, 0.06);`
    *   The shadow is tinted with the `on_surface` color for a natural, atmospheric feel.
*   **Ghost Borders:** If a boundary is required for accessibility, use `outline-variant` at **15% opacity**. This creates a "suggestion" of a line that disappears into the background.

---

## 5. Components

### Buttons: The "Sartorial" Variant
*   **Primary:** Solid `on_primary_fixed` (#1b1b1b) with `on_primary` (#ffffff) text. Sharp `md` (0.375rem) corners. No border.
*   **Secondary (Gold):** A gradient-filled button using `secondary` tokens. This is reserved for "Buy Now" or "Exclusive Drops."
*   **Tertiary:** Ghost style. No background, `label-md` typography, with a `secondary` gold underline that expands on hover.

### Elegant Product Cards
*   **Structure:** No borders. `surface-container-lowest` background. 
*   **Image:** Aspect ratio 4:5 (Standard fashion portrait). 
*   **Details:** Left-aligned. Price in `title-md`. Use the `secondary` gold color sparingly for "New In" or "Limited" labels.
*   **Interaction:** On hover, the image should subtly scale (1.05x) and the surface color should transition to `surface-bright`.

### Clean Form Fields
*   **Input Style:** Underline only (2px `outline-variant`). When focused, the underline transitions to `secondary` (gold). 
*   **Typography:** Floating labels using `label-md`. 
*   **Error State:** Use `error` (#ba1a1a) text but keep the underline thin to avoid breaking the "minimal" aesthetic.

### Consistent Iconography
*   **Weight:** Use ultra-light or "thin" stroke weights (1.5px). 
*   **Style:** Open-ended paths. Avoid filled icons unless in an "active" state.
*   **Color:** Use `on_surface_variant` for inactive and `secondary` for interactive icons.

---

## 6. Do’s and Don’ts

### Do’s
*   **DO** use oversized typography (`display-lg`) for seasonal headings, allowing it to be cut off by the screen edge for a brutalist fashion feel.
*   **DO** use "staggered" grids where product cards in a row have varying top margins (e.g., Card 1: 0px, Card 2: 40px) to create a rhythmic, editorial flow.
*   **DO** use 100% black (#000000) specifically for high-contrast moments against the gold.

### Don’ts
*   **DON'T** use 1px solid black borders. It cheapens the "One Piece" brand.
*   **DON'T** use standard "Blue" for links. All interactions are either Gold, Black, or Grey.
*   **DON'T** crowd the interface. If an element isn't serving a purpose, remove it. High-end fashion is about what you leave out.
*   **DON'T** use rounded corners above `xl` (0.75rem). Stay within `sm` to `md` to maintain a masculine, sharp edge.

---

## 7. Signature Elements for "One Piece"
*   **The "Gold Thread" Divider:** Instead of a horizontal line, use a 40px wide, 2px tall horizontal bar in `secondary` (gold) to separate sections.
*   **The Progress Micro-interaction:** Use a gold-to-black gradient for scroll progress bars to keep the user engaged with the premium aesthetic.